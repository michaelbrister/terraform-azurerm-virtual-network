provider "azurerm" {
  features {}
}

module "virtual_network" {
  source              = "../.."
  workload            = "orders"
  environment         = "dev"
  location_short      = "eus"
  instance            = "01"
  resource_group_name = "rg-orders-dev-eus-01"
  location            = "eastus"
  address_space       = ["10.10.0.0/22"]
  tags                = { ManagedBy = "platform" }
}
