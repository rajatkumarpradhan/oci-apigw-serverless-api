# oci-apigw-serverless-api

Serverless API platform on OCI: an **API Gateway** deployment fronting **OCI Functions**, with secrets in **OCI Vault** (KMS-encrypted), least-privilege **IAM** (dynamic group + policies), private networking, and gateway metrics alarms. Plus a dependency-free Python validator that checks an API deployment spec against security guardrails before it is applied.

## Deployment status (read this first)

Nothing in this repo has been applied to a live OCI tenancy. What has actually run, in CI and locally:

- `terraform fmt`, `init -backend=false`, `validate` and `terraform test` (7 offline architecture tests against the OCI provider's mock mode, Terraform 1.17.2, no cloud credentials)
- Python unit tests (matrix 3.10-3.12) plus a demo run of the spec validator against a bundled simulated spec, clearly labeled as simulated

What has NOT run: no `terraform apply`, no real gateway or functions deployed, no real secrets stored. The sample spec under `fn/` is **simulated**, hand-written to exercise the validator; it is not an exported OCI object. The function image reference is a placeholder.

## What it does

- **network**: small VCN with a single private subnet for the functions app and a public subnet for the gateway endpoint (private option available)
- **functions**: OCI Functions application and one function (placeholder image; set your own)
- **apigateway**: PUBLIC API Gateway with a deployment whose routes point at the function backend, plus rate limiting
- **vault**: KMS vault, AES key and one BASE64 secret the function reads at runtime
- **iam**: dynamic group for functions + least-privilege policy statements (read secret, use metrics)
- **observability**: ONS topic + alarms on gateway 5xx rate and latency
- **validator** (`fn/router/spec_validator.py`): grades an API spec JSON (HTTPS-only backends, rate limit present, no wildcard CORS with credentials, path syntax, method set) offline

## Layout

    terraform/
      modules/{network,functions,apigateway,vault,iam,observability}
      environments/dev/  composition root + architecture.tftest.hcl (7 offline tests)
    fn/router/           spec validator (Python, dependency-free)
    tests/               Python unit tests (validator logic + Terraform hygiene)
    .github/workflows/   CI: Python matrix + terraform fmt/init/validate/test

## Local usage (no cloud needed)

    python -m unittest discover -s tests -v
    python fn/router/spec_validator.py < fn/sample_api_spec.json

Terraform (requires OCI credentials only for a real apply):

    cd terraform/environments/dev
    cp terraform.tfvars.example terraform.tfvars   # fill in your values
    terraform init && terraform plan
