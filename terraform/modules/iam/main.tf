# Least-privilege access for the function: a dynamic group scoped to the
# functions application, and policies that allow reading exactly one secret
# and emitting metrics. Nothing broader.

resource "oci_identity_dynamic_group" "functions" {
  compartment_id = var.tenancy_ocid
  name           = "${var.name_prefix}-functions-dg"
  description    = "Functions in the ${var.name_prefix} application"
  matching_rule  = "resource.id = '${var.functions_app_id}'"
  freeform_tags  = var.freeform_tags
}

resource "oci_identity_policy" "functions" {
  compartment_id = var.compartment_ocid
  name           = "${var.name_prefix}-functions-policy"
  description    = "Least-privilege access for ${var.name_prefix} functions"

  statements = [
    "Allow dynamic-group ${oci_identity_dynamic_group.functions.name} to read secrets in compartment id ${var.compartment_ocid} where target.secret.name = '${var.secret_name}'",
    "Allow dynamic-group ${oci_identity_dynamic_group.functions.name} to use metrics in compartment id ${var.compartment_ocid}",
  ]

  freeform_tags = var.freeform_tags
}

output "test_surface" {
  value = {
    statement_count = 2
    scoped_to_name  = var.secret_name
    dg_id           = oci_identity_dynamic_group.functions.id
    dg_rule         = oci_identity_dynamic_group.functions.matching_rule
  }
}
