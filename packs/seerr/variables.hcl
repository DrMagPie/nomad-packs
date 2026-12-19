variable "job_name" {
  description = "The name of the Nomad job."
  type        = string
  default     = "seerr"
}

variable "namespace" {
  description = "The Nomad namespace to deploy into."
  type        = string
  default     = "default"
}

variable "datacenters" {
  description = "The datacenters to deploy to."
  type        = list(string)
  default     = ["*"]
}

variable "image" {
  description = "The official Seerr container image. Pin a tag in production."
  type        = string
  default     = "ghcr.io/seerr-team/seerr:latest"
}

variable "port" {
  description = "Host/overlay port for the Seerr web UI (PORT)."
  type        = number
  default     = 5055
}

variable "network_mode" {
  description = "Nomad network mode: \"bridge\" (isolated netns + *.service.consul DNS, recommended) or \"host\" (direct 0.0.0.0 host ports)."
  type        = string
  default     = "bridge"
}

variable "dns_servers" {
  description = "Cluster DNS servers injected in bridge mode to resolve *.service.consul (default: nomploy hub WireGuard IP)."
  type        = list(string)
  default     = ["10.10.0.1"]
}

variable "log_level" {
  description = "Log verbosity (LOG_LEVEL): debug, info, warn, error."
  type        = string
  default     = "info"
}

variable "tz" {
  description = "Container timezone (TZ), e.g. Europe/Bratislava."
  type        = string
  default     = "UTC"
}

variable "config_volume" {
  description = "Named volume for Seerr config and its SQLite database (/app/config). Set to \"jellyseerr_config\" to migrate an existing Jellyseerr volume automatically."
  type        = string
  default     = "seerr_config"
}

variable "constraints" {
  description = "Placement constraints. Pin to the node holding the volume. On a nomploy cluster: attribute = \"$${meta.nomploy_control_plane}\", operator = \"=\", value = \"true\"."
  type = list(object({
    attribute = string
    operator  = string
    value     = string
  }))
  default = []
}

variable "resources" {
  description = "The task resources."
  type = object({
    cpu    = number
    memory = number
  })
  default = {
    cpu    = 500
    memory = 512
  }
}
