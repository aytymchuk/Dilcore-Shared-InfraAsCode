# Instance settings are singletons, so every instance has them already. Importing them
# makes the first plan show the difference from the live values. Any id works.
import {
  to = clerk_instance_oauth_application_settings.this
  id = "instance"
}

import {
  to = clerk_instance_organization_settings.this
  id = "instance"
}

import {
  for_each = toset(compact([var.api_doc_oauth_application_id]))
  to       = clerk_oauth_application.api_doc
  id       = each.value
}

import {
  for_each = toset(compact([var.jwt_template_id]))
  to       = clerk_jwt_template.default
  id       = each.value
}
