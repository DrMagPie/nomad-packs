variable "job_name" {
  description = "The name of the Nomad job."
  type        = string
  default     = "jellyfin"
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
  description = "The official Jellyfin container image. Pin a tag in production."
  type        = string
  default     = "jellyfin/jellyfin:latest"
}

variable "port" {
  description = "Host/overlay port for the Jellyfin web UI (maps to container port 8096 in bridge mode)."
  type        = number
  default     = 8096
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

variable "config_volume" {
  description = "Named volume for Jellyfin config, metadata, and its database (/config)."
  type        = string
  default     = "jellyfin_config"
}

variable "cache_volume" {
  description = "Named volume for transcoding/cache data (/cache)."
  type        = string
  default     = "jellyfin_cache"
}

variable "data_volume" {
  description = "Named volume mounted read-only at /data — shared \"media_data\" volume with sonarr/radarr/transmission."
  type        = string
  default     = "media_data"
}

variable "data_host_path" {
  description = "Optional absolute host directory to bind-mount read-only at /data instead of data_volume (e.g. \"/srv/data\" or \"/mnt/media\"). Leave empty to use data_volume."
  type        = string
  default     = ""
}

variable "enable_vaapi" {
  description = "Pass host /dev/dri into the container for Intel QuickSync / VA-API hardware transcoding."
  type        = bool
  default     = false
}

variable "published_server_url" {
  description = "Optional public URL clients should use (JELLYFIN_PublishedServerUrl). Empty = auto."
  type        = string
  default     = ""
}

variable "constraints" {
  description = "Placement constraints. Pin to the node holding the volumes. On a nomploy cluster: attribute = \"$${meta.nomploy_control_plane}\", operator = \"=\", value = \"true\"."
  type = list(object({
    attribute = string
    operator  = string
    value     = string
  }))
  default = []
}

variable "resources" {
  description = "The task resources (raise cpu for software transcoding)."
  type = object({
    cpu    = number
    memory = number
  })
  default = {
    cpu    = 2000
    memory = 1024
  }
}
