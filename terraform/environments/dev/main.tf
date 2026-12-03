module "network" {
  source = "../../modules/network"

  compartment_ocid = var.compartment_ocid
  name_prefix      = var.name_prefix
  freeform_tags    = var.freeform_tags
}

module "vault" {
  source = "../../modules/vault"

  compartment_ocid = var.compartment_ocid
  name_prefix      = var.name_prefix
  freeform_tags    = var.freeform_tags
}

module "functions" {
  source = "../../modules/functions"

  compartment_ocid = var.compartment_ocid
  name_prefix      = var.name_prefix
  subnet_ids       = [module.network.functions_subnet_id]
  image            = var.function_image
  secret_ocid      = module.vault.secret_id
  freeform_tags    = var.freeform_tags
}

module "apigateway" {
  source = "../../modules/apigateway"

  compartment_ocid = var.compartment_ocid
  name_prefix      = var.name_prefix
  subnet_id        = module.network.gateway_subnet_id
  function_id      = module.functions.function_id
  freeform_tags    = var.freeform_tags
}

module "iam" {
  source = "../../modules/iam"

  compartment_ocid = var.compartment_ocid
  tenancy_ocid     = var.tenancy_ocid
  name_prefix      = var.name_prefix
  functions_app_id = module.functions.application_id
  secret_name      = "api-config"
  freeform_tags    = var.freeform_tags
}

module "observability" {
  source = "../../modules/observability"

  compartment_ocid = var.compartment_ocid
  name_prefix      = var.name_prefix
  alarm_email      = var.alarm_email
  freeform_tags    = var.freeform_tags
}
