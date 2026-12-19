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
        to     = [[ var "port" . ]]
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

    # Seerr runs as non-root UID/GID 1000 (node) and checks for /app/config/DOCKER
    # (baked into the image) to detect an unmounted volume. Pre-creating /app/config/db
    # keeps the named volume non-empty so Docker doesn't copy up config/DOCKER on first
    # mount, and rm -f removes it if an earlier deploy already copied it in.
    task "init-config" {
      driver = "docker"

      lifecycle {
        hook    = "prestart"
        sidecar = false
      }

      config {
        image   = "busybox:latest"
        command = "sh"
        args    = ["-c", "mkdir -p /app/config/db && rm -f /app/config/DOCKER && chown -R 1000:1000 /app/config"]
        mount {
          type   = "volume"
          target = "/app/config"
          source = "[[ var "config_volume" . ]]"
        }
      }

      resources {
        cpu    = 100
        memory = 64
      }
    }

    task "seerr" {
      driver = "docker"

      config {
        image        = "[[ var "image" . ]]"
        init         = true
        [[- if eq (var "network_mode" .) "host" ]]
        network_mode = "host"
        [[- end ]]
        ports        = ["http"]
        mount {
          type   = "volume"
          target = "/app/config"
          source = "[[ var "config_volume" . ]]"
        }
      }

      env {
        PORT      = "[[ var "port" . ]]"
        LOG_LEVEL = "[[ var "log_level" . ]]"
        TZ        = "[[ var "tz" . ]]"
      }

      resources {
        cpu    = [[ (var "resources" .).cpu ]]
        memory = [[ (var "resources" .).memory ]]
      }
    }
  }
}
