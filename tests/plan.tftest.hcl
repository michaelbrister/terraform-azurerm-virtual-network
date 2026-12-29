mock_provider "azurerm" {}

variables {
  workload            = "Orders"
  environment         = "dev"
  location_short      = "eus"
  instance            = "01"
  resource_group_name = "rg-orders-dev-eus-01"
  location            = "eastus"
  address_space       = ["10.10.0.0/22"]
  tags                = { ManagedBy = "platform" }
}

run "resolved_name" {
  command = plan
  assert {
    condition     = output.name == "vnet-orders-dev-eus-01"
    error_message = "Failed resolved name check."
  }
}

run "virtual_network_settings" {
  command = plan
  assert {
    condition     = one(azurerm_virtual_network.this.address_space) == "10.10.0.0/22"
    error_message = "Failed virtual network settings check."
  }
}
