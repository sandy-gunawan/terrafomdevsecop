terraform {
  backend "azurerm" {
    resource_group_name  = "contoso-tfstate-rg"
    storage_account_name = "demobsistate"
    container_name       = "tfstate"
    key                  = "dev.ecom.terraform.tfstate"
    #use_azuread_auth     = true
  }
}
