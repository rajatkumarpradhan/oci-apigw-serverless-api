# API Gateway with one deployment. All routes invoke the same function
# backend; rate limiting is mandatory (never deployed without it).

resource "oci_apigateway_gateway" "this" {
  compartment_id = var.compartment_ocid
  display_name   = "${var.name_prefix}-gw"
  endpoint_type  = var.endpoint_type
  subnet_id      = var.subnet_id
  freeform_tags  = var.freeform_tags
}

resource "oci_apigateway_deployment" "api" {
  compartment_id = var.compartment_ocid
  gateway_id     = oci_apigateway_gateway.this.id
  display_name   = "${var.name_prefix}-deployment"
  path_prefix    = "/api"

  specification {
    request_policies {
      rate_limiting {
        rate_in_requests_per_second = var.rate_limit_per_second
        rate_key                    = "CLIENT_IP"
      }
    }

    routes {
      path    = "/hello"
      methods = ["GET"]

      backend {
        type        = "ORACLE_FUNCTIONS_BACKEND"
        function_id = var.function_id
      }
    }

    routes {
      path    = "/items/{id}"
      methods = ["GET", "POST"]

      backend {
        type        = "ORACLE_FUNCTIONS_BACKEND"
        function_id = var.function_id
      }
    }
  }

  freeform_tags = var.freeform_tags
}

output "test_surface" {
  value = {
    endpoint_type = var.endpoint_type
    rate_limit    = var.rate_limit_per_second
    route_count   = 2
    backend_type  = "ORACLE_FUNCTIONS_BACKEND"
    gateway_id    = oci_apigateway_gateway.this.id
    deployment_id = oci_apigateway_deployment.api.id
    deployment_gw = oci_apigateway_deployment.api.gateway_id
  }
}
