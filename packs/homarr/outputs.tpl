Homarr deployed as job "[[ var "job_name" . ]]" (network_mode=[[ var "network_mode" . ]], port [[ var "port" . ]]).

[[- if eq (var "network_mode" .) "bridge" ]]
Internal:  http://[[ var "job_name" . ]].service.consul:[[ var "port" . ]]
Discovery: Consul service "[[ var "job_name" . ]]" (attach a domain in nomploy for Traefik ingress)
[[- else ]]
Open:      http://<node-ip>:[[ var "port" . ]]
Discovery: Nomad service "[[ var "job_name" . ]]" (provider=nomad)
[[- end ]]
Data:      Docker volume "[[ var "data_volume" . ]]" (/appdata: DB, boards, config) — back it up

Create the admin account on first visit, then build your board with widgets and app integrations. Keep
SECRET_ENCRYPTION_KEY stable — it encrypts stored credentials, and changing it makes them unreadable. Serves
plain HTTP — front it with a reverse proxy for TLS.
