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

run "caf_name" {
  command = plan
  assert {
    condition     = local.name == "vnet-orders-dev-eus-01"
    error_message = "Failed caf name check."
  }
}

run "optional_components" {
  command = plan
  variables {
    location_short = null
    instance       = null
  }
  assert {
    condition     = local.name == "vnet-orders-dev"
    error_message = "Failed optional components check."
  }
}

run "reject_invalid_workload" {
  command = plan
  variables { workload = "bad--name" }
  expect_failures = [var.workload]
}

run "tag_precedence" {
  command = plan
  assert {
    condition     = local.tags.ManagedBy == "platform" && local.tags.Environment == "dev" && local.tags.Workload == "Orders"
    error_message = "Failed tag precedence check."
  }
}

run "reject_wrong_prefix" {
  command = plan
  variables { name_override = "wrong-orders-dev" }
  expect_failures = [var.name_override]
}

run "reject_oversized_name" {
  command = plan
  variables { workload = format("%0130d", 1) }
  expect_failures = [var.name_override]
}
