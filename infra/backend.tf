terraform {
  backend "azurerm" {
    storage_account_name = "stfounddeskabi16"
    container_name       = "tfstate-team16"
    key                  = "founddesk-team16.tfstate"

    use_azuread_auth = true
    use_oidc         = true
  }
}