# Validación de `environment`: acepta `pdn` (nuevo) y conserva todos los valores que aceptaba v1.0.1
# (dev, qa, uat, prod, sandbox, poc). Rechaza valores fuera de la lista, incluidos los bordes
# (mayúsculas, espacios, prefijos/sufijos de un valor válido y cadena vacía).
# Requiere Terraform >= 1.7 (mock_provider).

mock_provider "aws" {
  alias = "project"
}

variables {
  client  = "acme"
  project = "demo"

  vpc_endpoints = {
    s3 = {
      vpc_id            = "vpc-0123456789abcdef0"
      service_name      = "com.amazonaws.us-east-1.s3"
      vpc_endpoint_type = "Gateway"
      route_table_ids   = ["rtb-0123456789abcdef0"]
    }
  }
}

# --- Valores que v1.0.1 ya aceptaba: retrocompatibilidad ---

run "acepta_dev" {
  command   = plan
  providers = { aws.project = aws.project }
  variables { environment = "dev" }

  assert {
    condition     = aws_vpc_endpoint.this["s3"].tags["Name"] == "acme-demo-dev-vpce-s3"
    error_message = "El nombre físico con environment=dev cambió."
  }
}

run "acepta_qa" {
  command   = plan
  providers = { aws.project = aws.project }
  variables { environment = "qa" }

  assert {
    condition     = aws_vpc_endpoint.this["s3"].tags["Name"] == "acme-demo-qa-vpce-s3"
    error_message = "El nombre físico con environment=qa cambió."
  }
}

run "acepta_uat" {
  command   = plan
  providers = { aws.project = aws.project }
  variables { environment = "uat" }

  assert {
    condition     = aws_vpc_endpoint.this["s3"].tags["Name"] == "acme-demo-uat-vpce-s3"
    error_message = "El nombre físico con environment=uat cambió."
  }
}

run "acepta_prod" {
  command   = plan
  providers = { aws.project = aws.project }
  variables { environment = "prod" }

  assert {
    condition     = aws_vpc_endpoint.this["s3"].tags["Name"] == "acme-demo-prod-vpce-s3"
    error_message = "El nombre físico con environment=prod cambió."
  }
}

run "acepta_sandbox" {
  command   = plan
  providers = { aws.project = aws.project }
  variables { environment = "sandbox" }

  assert {
    condition     = aws_vpc_endpoint.this["s3"].tags["Name"] == "acme-demo-sandbox-vpce-s3"
    error_message = "El nombre físico con environment=sandbox cambió."
  }
}

run "acepta_poc" {
  command   = plan
  providers = { aws.project = aws.project }
  variables { environment = "poc" }

  assert {
    condition     = aws_vpc_endpoint.this["s3"].tags["Name"] == "acme-demo-poc-vpce-s3"
    error_message = "El nombre físico con environment=poc cambió."
  }
}

# --- Nuevo: pdn ---

run "acepta_pdn" {
  command   = plan
  providers = { aws.project = aws.project }
  variables { environment = "pdn" }

  assert {
    condition     = aws_vpc_endpoint.this["s3"].tags["Name"] == "acme-demo-pdn-vpce-s3"
    error_message = "environment=pdn debe producir el nombre acme-demo-pdn-vpce-s3."
  }

  assert {
    condition     = aws_vpc_endpoint.this["s3"].tags["Environment"] == "pdn"
    error_message = "El tag Environment debe ser pdn."
  }
}

# --- Rechazos: la validación sigue siendo una lista cerrada ---

run "rechaza_valor_desconocido" {
  command   = plan
  providers = { aws.project = aws.project }
  variables { environment = "staging" }
  expect_failures = [var.environment]
}

run "rechaza_mayusculas" {
  command   = plan
  providers = { aws.project = aws.project }
  variables { environment = "PDN" }
  expect_failures = [var.environment]
}

run "rechaza_sufijo_de_valor_valido" {
  command   = plan
  providers = { aws.project = aws.project }
  variables { environment = "pdn2" }
  expect_failures = [var.environment]
}

run "rechaza_espacio" {
  command   = plan
  providers = { aws.project = aws.project }
  variables { environment = "pdn " }
  expect_failures = [var.environment]
}

run "rechaza_cadena_vacia" {
  command   = plan
  providers = { aws.project = aws.project }
  variables { environment = "" }
  expect_failures = [var.environment]
}
