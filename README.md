# Hybrid IaaS + PaaS Three-Tier Order & Telemetry Processing Platform on Azure

## 1. Project Overview

This project demonstrates the design and deployment of a hybrid cloud application on Microsoft Azure using Infrastructure as a Service (IaaS) and Platform as a Service (PaaS).

The platform provides an order management application with a REST API, PostgreSQL database integration, simulated telemetry data, and automated deployment workflows.

Infrastructure is provisioned using Terraform, with separate Development (Dev) and User Acceptance Testing (UAT) environments.

### Live Application Links

| Resource | Link |
| ------------------ | ---------------------------------------------------------------------------------------------------- |
| Live Frontend | [Open Application](https://vennapusasathvika39-cpu.github.io/azure-enterprise-platform/) |
| Backend API Health | [Check API Status](https://order-api-uat-20261127xyz.azurewebsites.net/) |
| Orders REST API | [View Orders JSON](https://order-api-uat-20261127xyz.azurewebsites.net/api/orders) |
| GitHub Repository | [View Source Code](https://github.com/vennapusasathvika39-cpu/azure-enterprise-platform) |
| GitHub Actions | [View CI/CD Workflows](https://github.com/vennapusasathvika39-cpu/azure-enterprise-platform/actions) |

**Note:** The backend is a REST API. It returns JSON responses rather than displaying a graphical website.

## 2. Key Features

- React-based frontend for order management.
- Flask REST API using Python and Gunicorn.
- PostgreSQL Flexible Server for persistent data storage.
- Simulated telemetry data processing.
- Azure Blob Storage integration.
- Azure Key Vault and Managed Identity integration.
- Terraform-based infrastructure provisioning.
- Separate Development and UAT environments.
- GitHub Actions CI/CD workflows.
- Azure Application Gateway and Web Application Firewall infrastructure.

## 3. Architecture Overview

### Application Request Flow
```
                 USER / BROWSER
                       |
                       | HTTPS :443
                       |
                GITHUB PAGES
                React Frontend
                       |
                       | HTTPS :443
                       |
               AZURE APP SERVICE
                  Flask API
                Gunicorn :8000
                       |
                       | PostgreSQL :5432
                       |
             POSTGRESQL FLEXIBLE SERVER
                 Private Database
```

The frontend is hosted on GitHub Pages. It communicates with the Flask backend through HTTPS.

The backend connects to PostgreSQL using port 5432. Gunicorn listens on port 8000 inside the App Service application environment.

**Important:** The current frontend connects directly to the Azure App Service API. This request path does not pass through Application Gateway or its WAF.

## 4. Technology Stack

| Category | Technology |
| ---------------------- | --------------------------------------- |
| Cloud Platform | Microsoft Azure |
| Infrastructure as Code | Terraform |
| Frontend | React, JavaScript, Vite |
| Frontend Hosting | GitHub Pages |
| Backend | Python, Flask |
| Application Server | Gunicorn |
| Database | PostgreSQL Flexible Server |
| Storage | Azure Blob Storage |
| Security | Azure Key Vault, Managed Identity, NSGs |
| Network | Azure Virtual Network, Subnets |
| CI/CD | GitHub Actions |
| Authentication | GitHub Actions OIDC |
| Version Control | Git and GitHub |

## 5. Application Port Configuration

| Component | Port | Protocol | Usage |
| ----------------- | ---- | -------- | ----------------------------- |
| React + Vite | 5173 | HTTP | Local frontend development |
| GitHub Pages | 443 | HTTPS | Deployed frontend access |
| Gunicorn | 8000 | HTTP | Backend application listener |
| Azure App Service | 443 | HTTPS | Secure API access |
| PostgreSQL | 5432 | TCP | Database communication |
| HTTP | 80 | HTTP | Only where configured |
| SSH | 22 | TCP | VM administration, if enabled |

**Important:** These ports do not all represent publicly exposed ports. Port 5173 is for local development. Port 8000 is the application listener. Users access the deployed API over HTTPS on port 443. PostgreSQL is intended to be accessed privately.

## 6. Repository Structure
```
azure-enterprise-platform/
│
├── .github/
│   └── workflows/
│       ├── deploy.yml
│       ├── deploy-uat.yml
│       ├── deploy-frontend.yml
│       ├── terraform-infrastructure.yml
│       └── terraform-destroy.yml
│
├── application/
│   ├── app.py
│   ├── requirements.txt
│   ├── schema.sql
│   ├── init_db.py
│   └── tests/
│
├── frontend/
│   ├── src/
│   ├── public/
│   └── package.json
│
├── modules/
│   ├── app-paas/
│   ├── data-paas/
│   ├── key-vault/
│   ├── network/
│   └── web-iaas/
│
├── environments/
│   ├── dev/
│   └── uat/
│
├── README.md
└── .gitignore
```

The structure above describes the main project areas. Refer to the repository for the complete file structure.

## 7. Local Setup and Execution

### Prerequisites

- Python 3
- Node.js and npm
- Git
- Terraform
- Azure CLI (for Azure-related operations)

### Run the Frontend
```
cd frontend
npm install
npm run dev
```

Local Frontend:

[http://localhost:5173/](http://localhost:5173/)

Local Orders Page:

[http://localhost:5173/orders](http://localhost:5173/orders)

### Run the Backend
```
cd application
pip install -r requirements.txt
gunicorn --bind=0.0.0.0:8000 app:app
```

Local Backend API:

[http://localhost:8000/](http://localhost:8000/)

Configure the required environment variables and database connectivity before starting the backend.

## 8. Infrastructure Provisioning

Terraform is used to provision Azure infrastructure through reusable modules.

The project separates infrastructure into Dev and UAT environments.

Infrastructure areas include:

- Virtual Network and subnet segmentation.
- Network Security Groups.
- Linux Virtual Machine infrastructure.
- Azure App Service.
- PostgreSQL Flexible Server.
- Azure Key Vault.
- Azure Blob Storage.
- Application Gateway and WAF.

### Terraform Commands
```
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan
```

Review the Terraform plan before applying infrastructure changes.

## 9. CI/CD Pipeline

GitHub Actions is used to automate application validation and deployment.

The workflows support:

- Python backend testing.
- Frontend build and GitHub Pages deployment.
- Manual Dev API deployment.
- Manual UAT API deployment.
- Terraform validation and infrastructure workflows.

Azure authentication uses GitHub Actions OIDC rather than storing an Azure client secret in the repository.

[View GitHub Actions Workflow History](https://github.com/vennapusasathvika39-cpu/azure-enterprise-platform/actions)

## 10. Testing and Validation

The following checks have been completed:

- Terraform formatting validation.
- Terraform configuration validation for Dev and UAT.
- Python backend unit tests.
- Frontend dependency installation.
- Frontend production build.
- Backend API connectivity verification.
- PostgreSQL connectivity verification.
- CORS verification between GitHub Pages and Azure App Service.
- Order creation and retrieval through the deployed application.

## 11. Security Considerations

- Azure Key Vault is used for secret management.
- Managed Identity is used for supported Azure service authentication.
- PostgreSQL public network access is disabled in the configured UAT environment.
- Network Security Groups control permitted network traffic.
- GitHub Actions uses OIDC for Azure authentication.
- Secrets, credentials, private keys and Terraform state files must not be committed to GitHub.

## 12. Current Project Scope and Limitations

- Telemetry data is simulated for demonstration purposes; live Doppler radar sensor integration is not implemented.
- The current frontend is hosted on GitHub Pages.
- The current frontend connects directly to the Azure App Service API over HTTPS.
- Application Gateway and WAF infrastructure are included in the project, but the current direct API request path does not pass through them.
- Azure services may be stopped or deallocated when not required to control cloud costs.

## 13. Author's Contributions

- Designed the hybrid IaaS and PaaS cloud architecture.
- Created reusable Terraform modules.
- Configured Dev and UAT infrastructure.
- Developed the Flask REST API.
- Integrated PostgreSQL database connectivity.
- Developed the React frontend.
- Configured GitHub Actions workflows.
- Configured Azure authentication and application security integrations.
- Tested the deployed frontend-to-backend-to-database workflow.
