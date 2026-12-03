import json
import logging
import os
from datetime import datetime, timezone

import psycopg
from psycopg.rows import dict_row
from azure.identity import DefaultAzureCredential
from azure.keyvault.secrets import SecretClient
from azure.storage.blob import BlobServiceClient, ContentSettings

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
log = logging.getLogger("telemetry-archive-worker")


def main():
    credential = DefaultAzureCredential()
    key_vault = SecretClient(vault_url=os.environ["KEY_VAULT_URL"], credential=credential)
    db_password = key_vault.get_secret("DB-PASSWORD").value

    connection_args = {
        "host": os.environ["DB_HOST"],
        "port": 5432,
        "dbname": os.environ["DB_NAME"],
        "user": os.environ["DB_USER"],
        "password": db_password,
        "sslmode": "require",
        "connect_timeout": 20,
        "row_factory": dict_row,
    }

    # Idempotent schema migration and bounded batch read.
    with psycopg.connect(**connection_args) as conn:
        conn.execute("ALTER TABLE telemetry ADD COLUMN IF NOT EXISTS archived_at TIMESTAMPTZ")
        rows = conn.execute(
            """SELECT id, device_id, activity, sensor_value, recorded_at
               FROM telemetry
               WHERE archived_at IS NULL
               ORDER BY id
               LIMIT 500"""
        ).fetchall()

    if not rows:
        log.info("No pending telemetry records.")
        return

    records = []
    for row in rows:
        item = dict(row)
        if item.get("recorded_at") is not None:
            item["recorded_at"] = item["recorded_at"].isoformat()
        records.append(item)

    first_id, last_id = rows[0]["id"], rows[-1]["id"]
    now = datetime.now(timezone.utc)
    blob_name = f"telemetry/{now:%Y/%m/%d}/telemetry-{first_id}-{last_id}.json"
    account_url = f"https://{os.environ['STORAGE_ACCOUNT_NAME']}.blob.core.windows.net"
    blob_service = BlobServiceClient(account_url=account_url, credential=credential)
    container = blob_service.get_container_client(os.environ.get("CONTAINER_NAME", "telemetry-archive"))
    payload = json.dumps(records, separators=(",", ":"), default=str).encode("utf-8")

    # Deterministic blob name + overwrite makes a retry safe if upload succeeded
    # but the database acknowledgement did not.
    container.upload_blob(
        name=blob_name,
        data=payload,
        overwrite=True,
        content_settings=ContentSettings(content_type="application/json"),
    )

    ids = [row["id"] for row in rows]
    with psycopg.connect(**connection_args) as conn:
        conn.execute(
            "UPDATE telemetry SET archived_at = NOW() WHERE id = ANY(%s) AND archived_at IS NULL",
            (ids,),
        )

    log.info("Archived %s telemetry records to %s", len(records), blob_name)


if __name__ == "__main__":
    main()