terraform {
  required_version = ">= 1.8"

  required_providers {
    oci = {
      source  = "oracle/oci"
      version = "~> 7.0"
    }
  }
}

# Auth, tenancy and region all come from one profile in ~/.oci/config.
locals {
  oci_config   = file(pathexpand("~/.oci/config"))
  oci_profile  = regex("(?s)\\[${var.oci_profile}\\]\\s*\\n(.*?)(?:\\n\\[|$)", local.oci_config)[0]
  tenancy_ocid = regex("(?m)^tenancy\\s*=\\s*(\\S+)", local.oci_profile)[0]
  region       = regex("(?m)^region\\s*=\\s*(\\S+)", local.oci_profile)[0]
}

provider "oci" {
  config_file_profile = var.oci_profile
  region              = local.region
}
