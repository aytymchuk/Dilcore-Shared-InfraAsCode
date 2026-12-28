# Read the environment-specific configuration files
locals {
  env_lower = lower(var.env_name)

  # Configuration files directory (resolves to ./component/environments/env)
  config_dir = "${path.module}/${var.componentName}/environments/${local.env_lower}"

  # Distinguish between regular settings and flags
  all_json_files = fileset(local.config_dir, "*.json")
  flags_file     = "flags.json"
  has_flags      = contains(local.all_json_files, local.flags_file)
  settings_files = [for f in local.all_json_files : f if f != local.flags_file]

  # Process Regular Settings
  settings_configs = {
    for file in local.settings_files :
    file => jsondecode(file("${local.config_dir}/${file}"))
  }

  # Validate for duplicate top-level keys before merging
  # 1. Get lists of keys from each file
  keys_per_file = [for k, v in local.settings_configs : keys(v)]

  # 2. Flatten into a single list of all keys
  all_keys_flat = flatten(local.keys_per_file)

  # 3. Check for duplicates
  # If the count of distinct keys is less than total keys, we have duplicates
  # This "check" variable will be true if safe, false if duplicates exist
  is_safe_merge = length(distinct(local.all_keys_flat)) == length(local.all_keys_flat)

  # 4. Create a descriptive error message if unsafe
  # We find which keys appear more than once
  duplicate_keys = [
    for key in distinct(local.all_keys_flat) :
    key if length([for k in local.all_keys_flat : k if k == key]) > 1
  ]

  # Force a failure if duplicates are found.
  # Terraform does not have a "fail" function in locals, but we can rely on a conditional expression 
  # or a specific validation resource. However, since this is within locals, we can't easily stop execution 
  # EXCEPT by causing an evaluation error if the condition is not met.
  # A common trick is to reference a non-existent key or use the file() function on a missing file if invalid.
  # BUT explicit validation is better handled in `null_resource` or `terraform_data` with a lifecycle precondition 
  # in newer TF versions, OR just let the merge happen but warn?
  # The user REQUESTED a "hard failure". 

  # STRATEGY: We will proceed with the merge ONLY if is_safe_merge is true.
  # If false, we will attempt to execute an invalid function call or error.
  # Since Terraform 1.2+ we can use 'precondition' in a resource. 
  # But to fail during 'plan' phase purely from locals is harder.
  # Make the merge result depend on the check.

  merged_settings = local.is_safe_merge ? merge(values(local.settings_configs)...) : file("ERROR: Duplicate top-level keys found in configuration files: ${jsonencode(local.duplicate_keys)}")

  # Regular settings: each top-level object is one key holding its JSON document.
  # Hosts load the "Shared" key and then the key named after the host application.
  regular_configs = {
    for k, v in local.merged_settings :
    k => v == null ? "" : (can(tostring(v)) ? tostring(v) : jsonencode(v))
  }

  # Process Feature Flags
  flags_config = local.has_flags ? jsondecode(file("${local.config_dir}/${local.flags_file}")) : {}

  # Flattening Flags (supports both wrapped and direct structure, 3 levels deep usually enough for flags)
  # Using "_" instead of ":" because Feature Flag names in Azure do not support colons.
  f1_f = [for k1, v1 in local.flags_config : { key = k1, val = v1 } if !can(tomap(v1)) && !can(toobject(v1))]
  f2_f = flatten([for k1, v1 in local.flags_config : [for k2, v2 in v1 : { key = "${k1}_${k2}", val = v2 } if !can(tomap(v2)) && !can(toobject(v2))] if can(tomap(v1)) || can(toobject(v1))])
  f3_f = flatten([for k1, v1 in local.flags_config : [for k2, v2 in v1 : [for k3, v3 in v2 : { key = "${k1}_${k2}_${k3}", val = v3 } if !can(tomap(v3)) && !can(toobject(v3))] if can(tomap(v2)) || can(toobject(v2))] if can(tomap(v1)) || can(toobject(v1))])

  feature_flags_list = concat(local.f1_f, local.f2_f, local.f3_f)
  feature_flags = {
    for i in local.feature_flags_list :
    i.key => i.val == null ? "" : (can(tostring(i.val)) ? tostring(i.val) : jsonencode(i.val))
  }
}

# Deploy regular configuration keys
resource "azurerm_app_configuration_key" "config" {
  for_each = local.regular_configs

  configuration_store_id = var.app_config_id
  key                    = each.key
  label                  = var.env_name
  value                  = each.value
  content_type           = "application/json"
}

# Deploy feature flags
resource "azurerm_app_configuration_feature" "feature" {
  for_each = local.feature_flags

  configuration_store_id = var.app_config_id
  name                   = each.key
  label                  = var.env_name
  enabled                = lower(each.value) == "true"
  description            = "Feature flag managed by Terraform for ${var.componentName}"
}
