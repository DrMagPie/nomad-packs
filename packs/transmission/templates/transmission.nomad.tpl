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
        to     = 9091
      }
      port "peer" {
        static = [[ var "peer_port" . ]]
        to     = [[ var "peer_port" . ]]
      }
      [[- else ]]
      port "http" {
        static = [[ var "port" . ]]
      }
      port "peer" {
        static = [[ var "peer_port" . ]]
      }
      [[- end ]]
    }

    service {
      name     = "[[ var "job_name" . ]]"
      provider = "consul"
      port     = "http"
    }

    restart {
      attempts = 3
      interval = "5m"
      delay    = "15s"
      mode     = "delay"
    }

    # LinuxServer's transmission image ignores TRANSMISSION_DOWNLOAD_DIR env vars and
    # ships defaults pointing to /downloads/complete with uTP/LPD disabled. Seed
    # /config/settings.json on first boot only (never overwriting existing user edits)
    # and ensure /data/torrents/{complete,incomplete} exist with matching ownership.
    task "init-settings" {
      driver = "docker"

      lifecycle {
        hook    = "prestart"
        sidecar = false
      }

      template {
        destination = "local/settings.json"
        data        = <<EOH
{
  "download-dir": "/data/torrents/complete",
  "incomplete-dir": "/data/torrents/incomplete",
  "incomplete-dir-enabled": true,
  "utp-enabled": true,
  "lpd-enabled": true,
  "dht-enabled": true,
  "pex-enabled": true,
  "port-forwarding-enabled": true,
  "peer-port": [[ var "peer_port" . ]],
  "rpc-port": [[ var "port" . ]]
}
EOH
      }

      config {
        image   = "busybox:latest"
        command = "sh"
        args = [
          "-c",
          "mkdir -p /data/torrents/complete /data/torrents/incomplete && chown -R [[ var "puid" . ]]:[[ var "pgid" . ]] /data/torrents && if [ ! -f /config/settings.json ]; then cp /local/settings.json /config/settings.json && chown [[ var "puid" . ]]:[[ var "pgid" . ]] /config/settings.json; fi"
        ]
        mount {
          type   = "volume"
          target = "/config"
          source = "[[ var "config_volume" . ]]"
        }
        [[- if ne (var "data_host_path" .) "" ]]
        mount {
          type   = "bind"
          target = "/data"
          source = "[[ var "data_host_path" . ]]"
        }
        [[- else ]]
        mount {
          type   = "volume"
          target = "/data"
          source = "[[ var "data_volume" . ]]"
        }
        [[- end ]]
      }

      resources {
        cpu    = 100
        memory = 64
      }
    }

    task "transmission" {
      driver = "docker"

      config {
        image        = "[[ var "image" . ]]"
        [[- if eq (var "network_mode" .) "host" ]]
        network_mode = "host"
        [[- end ]]
        ports        = ["http", "peer"]
        mount {
          type   = "volume"
          target = "/config"
          source = "[[ var "config_volume" . ]]"
        }
        [[- if ne (var "data_host_path" .) "" ]]
        mount {
          type   = "bind"
          target = "/data"
          source = "[[ var "data_host_path" . ]]"
        }
        [[- else ]]
        mount {
          type   = "volume"
          target = "/data"
          source = "[[ var "data_volume" . ]]"
        }
        [[- end ]]
        mount {
          type   = "volume"
          target = "/watch"
          source = "[[ var "watch_volume" . ]]"
        }
      }

      env {
        PUID     = "[[ var "puid" . ]]"
        PGID     = "[[ var "pgid" . ]]"
        TZ       = "[[ var "tz" . ]]"
        PEERPORT = "[[ var "peer_port" . ]]"
        [[- if ne (var "user" .) "" ]]
        USER     = "[[ var "user" . ]]"
        [[- end ]]
        [[- if ne (var "pass" .) "" ]]
        PASS     = "[[ var "pass" . ]]"
        [[- end ]]
      }

      resources {
        cpu    = [[ (var "resources" .).cpu ]]
        memory = [[ (var "resources" .).memory ]]
      }
    }
  }
}
