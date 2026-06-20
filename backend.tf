terraform {
  backend "azurerm" {
    # Left empty. Configured dynamically during 'terraform init' in CI/CD using -backend-config flags or environment variables.
  }
}
