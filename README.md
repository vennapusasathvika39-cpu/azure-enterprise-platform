# Azure Enterprise Platform

A hybrid IaaS + PaaS, three-tier order and telemetry processing demonstration on Microsoft Azure. Infrastructure is managed with Terraform and the frontend can be published through GitHub Pages.

## What this project demonstrates

- **Network layer:** segmented Azure virtual network and subnets, network security groups, private endpoints and private DNS.
- **Ingress layer:** Azure Application Gateway WAF v2 with HTTP-to-HTTPS redirection and path-based routing.
- **Web layer (IaaS):** Linux virtual machine running the web tier.
- **Application layer (PaaS):** Linux Azure App Service hosting a Python Flask API.
- **Data layer:** Azure Database for PostgreSQL Flexible Server and private Azure Blob Storage.
- **Identity and secrets:** managed identity, Azure RBAC and Key Vault references.
- **Automation:** reusable Terraform modules and GitHub Actions with Azure OIDC authentication.
- **Environments:** separate Dev and UAT Terraform roots with remote state.

## Telemetry scope

Telemetry records in the current demo are submitted/generated test data. The repository does not currently demonstrate a live Doppler radar or ESP32 sensor connection. Do not describe the dashboard values as measured physical sensor readings.

## Repository layout

```text
.github/workflows/       GitHub Actions workflows
application/             Flask API, schema and tests
environments/dev/        Dev Terraform root
environments/uat/        UAT Terraform root
frontend/                React + Vite dashboard
modules/                 Reusable Terraform modules
```

## Frontend

The frontend is a Vite application configured for the GitHub Pages project path.

```powershell
cd frontend
npm ci
npm run build
```

The GitHub Pages workflow builds the frontend and publishes `frontend/dist`. It currently configures the UAT App Service URL as the API endpoint. The Flask API must allow the published Pages origin through CORS.

## Backend tests

```powershell
cd application
python -m pip install -r requirements.txt
$env:STORAGE_ACCOUNT_NAME = "teststorageaccount"
python -m pytest tests -v
```

The test storage account name is only a non-secret placeholder for importing the Flask application during tests. Tests should mock database and storage operations.

## GitHub Actions configuration

Create GitHub Environments named `dev` and `uat`. Configure the Azure OIDC application/service principal trust for the repository and each environment as appropriate. Add the following environment secrets:

| Secret | Dev | UAT |
|---|---:|---:|
| `AZURE_CLIENT_ID` | Required | Required |
| `AZURE_TENANT_ID` | Required | Required |
| `AZURE_SUBSCRIPTION_ID` | Required | Required |
| `TF_VAR_APP_NAME` | Required | Required |
| `TF_VAR_SSH_PUBLIC_KEY` | Required | Required |
| `TF_VAR_POSTGRES_ADMIN_PASSWORD` | Required | Required |
| `TF_VAR_SSL_CERTIFICATE_PASSWORD` | Not used | Required |
| `AGW_PFX_BASE64` | Not used | Required |

Use the **same secret names** in each GitHub Environment, with the correct environment-specific values. `AGW_PFX_BASE64` must contain the base64-encoded contents of the UAT PFX certificate. Never commit the PFX, private keys, Terraform state, Terraform plan files, or `.tfvars` containing secrets.

The Terraform infrastructure workflow validates on pushes and pull requests. Run it manually to create a plan or apply the selected environment. Review the plan carefully before applying. The destroy workflow is separate and requires the explicit `YES_DESTROY` confirmation; configure environment protection/reviewers before enabling destructive operations.

## Important operational notes

- Azure resources can incur charges even when idle. In particular, Application Gateway WAF v2, App Service Plans, PostgreSQL and Bastion can be material cost drivers.
- GitHub Pages serves the frontend independently of Azure. If the UAT App Service is stopped, the static page may load but API-backed features will not work.
- The current Pages frontend calls the App Service endpoint directly. That traffic does **not** pass through Application Gateway WAF. To put API traffic behind the WAF, configure the frontend API base URL to use the gateway hostname and a browser-trusted TLS certificate before publishing that change.
- Do not run Terraform apply or destroy until you have reviewed the plan and verified the target subscription and environment.


### UAT Application Gateway certificate

Store the Base64-encoded PFX file in the UAT GitHub environment secret `AGW_PFX_BASE64` and its password in `TF_VAR_SSL_CERTIFICATE_PASSWORD`. Terraform receives the Base64 value as a sensitive variable; the PFX file does not need to be committed or present in the repository.
