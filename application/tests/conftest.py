"""Test-only environment defaults; never used by deployed Azure services."""
import os

os.environ.setdefault("STORAGE_ACCOUNT_NAME", "teststorageaccount")
os.environ.setdefault("DB_PASSWORD", "test-only-not-a-real-password")
