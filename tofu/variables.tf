# Tenancy and region are read from ~/.oci/config (see versions.tf).
# Create it with `oci setup config`, or in the Console:
# Profile > API keys > Add API key, then paste the shown config snippet.
# Use your home region: Always Free resources are free only there.
variable "oci_profile" {
  description = "Profile in ~/.oci/config to use."
  type        = string
  default     = "DEFAULT"
}

variable "ssh_public_key_file" {
  description = "Public key for the 'ubuntu' user."
  type        = string
  default     = "~/.ssh/cloud_lab.pub"
}

variable "cloudflared_token" {
  description = "Cloudflare Tunnel token; the host's cloudflared carries SSH and all apps. Empty = don't install it."
  type        = string
  default     = ""
  sensitive   = true
}

variable "budget_alert_email" {
  description = "Email for an alert as soon as anything costs money. Empty = no budget."
  type        = string
  default     = ""
}

variable "name" {
  description = "Resource name prefix (cloudlab-vcn, cloudlab-vm, ...); also the compartment name, VCN DNS label and VM hostname."
  type        = string
  default     = "cloudlab"

  validation {
    condition     = can(regex("^[a-z][a-z0-9]{0,14}$", var.name))
    error_message = "Use lowercase letters and digits only, starting with a letter, max 15 characters (OCI DNS label rules)."
  }
}

# Always Free A1 (since mid-2026): 1,500 OCPU-hours + 9,000 GB-hours a month,
# i.e. 2 OCPU / 12 GB running all month. On a Pay As You Go account anything
# above that is billed, so these are capped.
variable "ocpus" {
  type    = number
  default = 2

  validation {
    condition     = var.ocpus <= 2
    error_message = "More than 2 OCPUs is outside Always Free and will be billed."
  }
}

variable "memory_gb" {
  type    = number
  default = 12

  validation {
    condition     = var.memory_gb <= 12
    error_message = "More than 12 GB is outside Always Free and will be billed."
  }
}

# 200 GB block storage total (boot + block volumes) is Always Free.
variable "boot_volume_gb" {
  type    = number
  default = 100

  validation {
    condition     = var.boot_volume_gb >= 50 && var.boot_volume_gb <= 200
    error_message = "Boot volume must be 50-200 GB (200 GB total is Always Free)."
  }
}

# Encrypts the state in R2. Keep it in your password manager: without it the state is unreadable.
variable "state_passphrase" {
  type      = string
  sensitive = true

  validation {
    condition     = length(var.state_passphrase) >= 16
    error_message = "Use at least 16 characters."
  }
}
