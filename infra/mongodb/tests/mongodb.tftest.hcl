mock_provider "mongodbatlas" {}
mock_provider "azurerm" {}
mock_provider "random" {}
mock_provider "null" {}

variables {
  env_name                 = "QA"
  region                   = "westeurope"
  componentName            = "mongodb"
  org_id                   = "000000000000000000000000"
  mongodbatlas_public_key  = "test"
  mongodbatlas_private_key = "test"
}

run "names_and_region_follow_the_convention" {
  command = plan

  assert {
    condition     = mongodbatlas_project.atlas_project.name == "qa-mongodb" && mongodbatlas_advanced_cluster.atlas_cluster.name == "qa-mongodb-westeurope"
    error_message = "Unexpected project or cluster name."
  }

  assert {
    condition     = mongodbatlas_advanced_cluster.atlas_cluster.replication_specs[0].region_configs[0].region_name == "EUROPE_WEST"
    error_message = "westeurope must map to EUROPE_WEST."
  }
}

run "rejects_an_unknown_cluster_tier" {
  command = plan

  variables {
    instance_size = "M1"
  }

  expect_failures = [var.instance_size]
}
