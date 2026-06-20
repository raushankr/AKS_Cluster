# Modular Azure Infrastructure Provisioning via Terraform & GitHub Actions

This repository contains a highly optimized, production-grade, and validated modular Terraform configuration for provisioning core Azure cloud infrastructure.

## 🏗️ Architecture Overview

The project uses a clean modular architecture to separate concerns, enforce best practices, and allow independent, reusable cloud resource configurations:

1. **Resource Groups (`modules/resource_group`)**: Supports declaring multiple decoupled resource groups via standard maps.
2. **Azure Storage (`modules/storage`)**: Configures Storage Accounts with custom containers and dynamic, conditional network filtering rules.
3. **Azure Container Registry (`modules/acr`)**: Deploys secure registries with dynamic georeplication mapping (supports Premium/Standard SKU switching natively).
4. **Azure Kubernetes Service (`modules/aks`)**: Provisions AKS clusters containing default and dynamic additional node pools with customized autoscaling constraints, integrated dynamically with ACR using role assignment logic (`AcrPull`).
5. **Azure SQL Database (`modules/mssql`)**: Configures MSSQL Servers, databases, and custom firewall configuration sets with automated parent-child dependency tracking.

---

## 🛠️ Advanced Terraform Patterns Used

* **Nested Maps & Collection Flattening**: Dynamic extraction and conversion of deep configurations (e.g. nested node pools inside AKS, databases inside SQL servers) using advanced `for` expressions combined with `merge(...)` inside local declarations.
* **Optional Attributes (`optional()`)**: Allows you to customize specific resources without specifying redundant variables in `terraform.tfvars`. Unspecified parameters fall back automatically to standard defaults.
* **Dynamic Blocks (`dynamic`)**: Configures variable collection blocks conditionally, such as network profile rules, georeplications, and firewall exceptions.
* **Dynamic Backend Initialization**: State storage is fully decoupled from configuration, utilizing an empty `backend "azurerm" {}` block. This allows the backend to be initialized dynamically in different environments via CLI/CI-CD commands.

---

## 🚀 GitHub Actions CI/CD Pipeline

The project includes an automated, two-stage **GitHub Actions Workflow** (`.github/workflows/terraform.yml`) that triggers on:
* **Pull Requests to `main`**: Performs validation, style checks, and compiles an automated execution plan (`terraform plan`), posting the output back directly to the PR comments for seamless peer review.
* **Pushes/Merges to `main`**: Automatically deploys configuration changes safely (`terraform apply`).

### 🔑 Setting up GitHub Secrets

To run the pipeline successfully, configure the following secrets under **Settings > Secrets and variables > Actions** in your GitHub repository:

#### 1. Azure Authentication Secrets (Recommended: OpenID Connect OIDC)
For secure passwordless authentication (best practice), set up a Federated Credential in Azure AD for your GitHub repository and define these secrets:
* `AZURE_CLIENT_ID`: The App Registration (Client) ID.
* `AZURE_TENANT_ID`: The Tenant ID of your Microsoft Entra ID.
* `AZURE_SUBSCRIPTION_ID`: The Azure Subscription ID where resources will be deployed.

> *Note: If you prefer traditional Client Secrets instead of OIDC, set `ARM_USE_OIDC: "false"` in the workflow file and populate the `AZURE_CLIENT_SECRET` secret in GitHub.*

#### 2. Terraform State Backend Secrets
You need an existing Azure Storage Account to securely save the `terraform.tfstate` file:
* `AZURE_BACKEND_RG`: The Resource Group name of your backend Storage Account.
* `AZURE_BACKEND_STORAGE_ACCOUNT`: The globally unique name of your backend Storage Account.
* `AZURE_BACKEND_CONTAINER`: The blob container name (e.g. `tfstate`).

---

## 💻 Local Execution Guide

To run this project locally on your machine:

1. **Log in to Azure CLI**:
   ```bash
   az login
   ```

2. **Initialize Backend**:
   Pass your backend configuration details during initialization:
   ```bash
   terraform init \
     -backend-config="resource_group_name=<YOUR_BACKEND_RG>" \
     -backend-config="storage_account_name=<YOUR_STORAGE_ACCOUNT>" \
     -backend-config="container_name=<YOUR_CONTAINER_NAME>" \
     -backend-config="key=terraform.tfstate"
   ```

3. **Validate Code Syntax**:
   ```bash
   terraform validate
   ```

4. **Review Provisioning Plans**:
   ```bash
   terraform plan
   ```

5. **Deploy Infrastructure**:
   ```bash
   terraform apply
   ```
