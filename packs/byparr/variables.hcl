variable "job_name" {
  description = "The name of the Nomad job."
  type        = string
  default     = "byparr"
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
  description = "The Byparr container image. Pin a tag in production."
  type        = string
  default     = "ghcr.io/thephaseless/byparr:latest"
}

variable "port" {
  description = "Host/overlay port for the Byparr HTTP API (PORT)."
  type        = number
  default     = 8191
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

variable "constraints" {
  description = "Placement constraints. On a nomploy cluster: attribute = \"$${meta.nomploy_control_plane}\", operator = \"=\", value = \"true\"."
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
    cpu    = 1000
    memory = 1024
  }
}
