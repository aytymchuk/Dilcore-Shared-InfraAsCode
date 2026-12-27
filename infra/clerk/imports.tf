# Instance settings are singletons that every instance already has, so they cannot be
# created. Importing them makes the plan show the difference from the live values, and
# gives the instance id check in main.tf its value at plan time. Any id works.
import {
  to = clerk_instance_oauth_application_settings.this
  id = "instance"
}

import {
  to = clerk_instance_organization_settings.this
  id = "instance"
}
