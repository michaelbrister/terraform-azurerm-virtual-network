provider "azurerm" {
  features {}
}

module "virtual_network" {
  source              = "../.."
  workload            = "orders"
  environment         = "dev"
  resource_group_name = "rg-orders-dev-eus-01"
  location            = "eastus"
  address_space       = ["10.10.0.0/22"]
}
