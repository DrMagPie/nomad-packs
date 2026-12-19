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
        PUID                                = "[[ var "puid" . ]]"
        PGID                                = "[[ var "pgid" . ]]"
        TZ                                  = "[[ var "tz" . ]]"
        PEERPORT                            = "[[ var "peer_port" . ]]"
        TRANSMISSION_DOWNLOAD_DIR           = "/data/torrents/complete"
        TRANSMISSION_INCOMPLETE_DIR         = "/data/torrents/incomplete"
        TRANSMISSION_INCOMPLETE_DIR_ENABLED = "true"
        [[- if ne (var "user" .) "" ]]
        USER                                = "[[ var "user" . ]]"
        [[- end ]]
        [[- if ne (var "pass" .) "" ]]
        PASS                                = "[[ var "pass" . ]]"
        [[- end ]]
      }

      resources {
        cpu    = [[ (var "resources" .).cpu ]]
        memory = [[ (var "resources" .).memory ]]
      }
    }
  }
}
