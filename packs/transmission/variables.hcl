variable "job_name" {
  description = "The name of the Nomad job."
  type        = string
  default     = "transmission"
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
  description = "The Transmission container image. Pin a tag in production."
  type        = string
  default     = "lscr.io/linuxserver/transmission:latest"
}

variable "port" {
  description = "Host/overlay port for the Transmission web UI (maps to container port 9091 in bridge mode)."
  type        = number
  default     = 9091
}

variable "peer_port" {
  description = "BitTorrent peer port (TCP + UDP). Forward this on your router/firewall for good connectivity."
  type        = number
  default     = 51413
}

variable "network_mode" {
  description = "Nomad network mode: \"host\" (recommended for BitTorrent — enables UPnP/NAT-PMP, LPD, and direct TCP/UDP peer port 51413 reachability on LAN) or \"bridge\" (isolated netns + *.service.consul DNS)."
  type        = string
  default     = "host"
}

variable "dns_servers" {
  description = "Cluster DNS servers injected in bridge mode to resolve *.service.consul (default: nomploy hub WireGuard IP)."
  type        = list(string)
  default     = ["10.10.0.1"]
}

variable "config_volume" {
  description = "Named volume mounted at /config (settings, resume data)."
  type        = string
  default     = "transmission_config"
}

variable "data_volume" {
  description = "Named volume mounted at /data (downloads live under /data/torrents). Share \"media_data\" with sonarr/radarr/jellyfin for instant hardlink imports."
  type        = string
  default     = "media_data"
}

variable "data_host_path" {
  description = "Optional absolute host directory to bind-mount at /data instead of data_volume (e.g. \"/srv/data\" or \"/mnt/media\"). Leave empty to use data_volume."
  type        = string
  default     = ""
}

variable "watch_volume" {
  description = "Named volume mounted at /watch — drop .torrent files here to auto-add them."
  type        = string
  default     = "transmission_watch"
}

variable "user" {
  description = "Optional Web UI / RPC username (USER). Leave empty to disable built-in auth."
  type        = string
  default     = ""
}

variable "pass" {
  description = "Optional Web UI / RPC password (PASS). Leave empty to disable built-in auth."
  type        = string
  default     = ""
}

variable "puid" {
  description = "User ID that owns the files (PUID)."
  type        = number
  default     = 1000
}

variable "pgid" {
  description = "Group ID that owns the files (PGID)."
  type        = number
  default     = 1000
}

variable "tz" {
  description = "Container timezone (TZ), e.g. Europe/Bratislava."
  type        = string
  default     = "UTC"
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
    cpu    = 300
    memory = 256
  }
}
