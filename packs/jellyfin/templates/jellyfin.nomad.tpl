job "[[ var "job_name" . ]]" {
  namespace   = "[[ var "namespace" . ]]"
  datacenters = [[ var "datacenters" . | toStringList ]]
  type        = "service"

  [[- range $c := var "constraints" . ]]
  constraint {
    attribute = "[[ $c.attribute ]]"
    operator  = "[[ $c.operator ]]"
    value     = "[[ $c.value ]]"
  }
  [[- end ]]

  group "[[ var "job_name" . ]]" {
    count = 1

    network {
      mode = "[[ var "network_mode" . ]]"
      [[- if eq (var "network_mode" .) "bridge" ]]
      dns {
        servers  = [[ var "dns_servers" . | toStringList ]]
        searches = ["service.consul"]
      }
      port "http" {
        static = [[ var "port" . ]]
        to     = 8096
      }
      [[- else ]]
      port "http" {
        static = [[ var "port" . ]]
      }
      [[- end ]]
    }

    service {
      name     = "[[ var "job_name" . ]]"
      [[- if eq (var "network_mode" .) "bridge" ]]
      provider = "consul"
      [[- else ]]
      provider = "nomad"
      [[- end ]]
      port     = "http"
    }

    restart {
      attempts = 3
      interval = "5m"
      delay    = "15s"
      mode     = "delay"
    }

    task "jellyfin" {
      driver = "docker"

      config {
        image        = "[[ var "image" . ]]"
        [[- if eq (var "network_mode" .) "host" ]]
        network_mode = "host"
        [[- end ]]
        ports        = ["http"]
        [[- if var "enable_vaapi" . ]]
        devices = [
          {
            host_path      = "/dev/dri"
            container_path = "/dev/dri"
          }
        ]
        [[- end ]]
        mount {
          type   = "volume"
          target = "/config"
          source = "[[ var "config_volume" . ]]"
        }
        mount {
          type   = "volume"
          target = "/cache"
          source = "[[ var "cache_volume" . ]]"
        }
        [[- if ne (var "data_host_path" .) "" ]]
        mount {
          type     = "bind"
          target   = "/data"
          source   = "[[ var "data_host_path" . ]]"
          readonly = true
        }
        [[- else ]]
        mount {
          type     = "volume"
          target   = "/data"
          source   = "[[ var "data_volume" . ]]"
          readonly = true
        }
        [[- end ]]
      }

      [[- if ne (var "published_server_url" .) "" ]]
      env {
        JELLYFIN_PublishedServerUrl = "[[ var "published_server_url" . ]]"
      }
      [[- end ]]

      resources {
        cpu    = [[ (var "resources" .).cpu ]]
        memory = [[ (var "resources" .).memory ]]
      }
    }
  }
}
