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
        to     = 7575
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

    task "homarr" {
      driver = "docker"

      config {
        image        = "[[ var "image" . ]]"
        [[- if eq (var "network_mode" .) "host" ]]
        network_mode = "host"
        [[- end ]]
        ports        = ["http"]

        mount {
          type   = "volume"
          source = "[[ var "data_volume" . ]]"
          target = "/appdata"
        }
      }

      env {
        [[- if eq (var "network_mode" .) "bridge" ]]
        PORT                  = "7575"
        [[- else ]]
        PORT                  = "[[ var "port" . ]]"
        [[- end ]]
        SECRET_ENCRYPTION_KEY = "[[ var "secret_encryption_key" . ]]"
      }

      resources {
        cpu    = [[ (var "resources" .).cpu ]]
        memory = [[ (var "resources" .).memory ]]
      }
    }
  }
}
