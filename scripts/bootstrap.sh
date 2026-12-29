#!/usr/bin/env bash
set -euo pipefail

[[ "$(id -u)" -eq 0 ]] || { echo "Run this script as root."; exit 1; }

export DEBIAN_FRONTEND=noninteractive

apt-get update
apt-get install -y nginx curl unzip ca-certificates gnupg jq

# Azure CLI and Grafana official repositories
install -d -m 755 /etc/apt/keyrings

curl -fsSL https://packages.microsoft.com/keys/microsoft.asc \
    | gpg --dearmor --yes -o /etc/apt/keyrings/microsoft.gpg
curl -fsSL https://apt.grafana.com/gpg.key \
    | gpg --dearmor --yes -o /etc/apt/keyrings/grafana.gpg
chmod 644 /etc/apt/keyrings/microsoft.gpg /etc/apt/keyrings/grafana.gpg

echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/microsoft.gpg] https://packages.microsoft.com/repos/azure-cli/ jammy main" \
    > /etc/apt/sources.list.d/azure-cli.list
echo "deb [signed-by=/etc/apt/keyrings/grafana.gpg] https://apt.grafana.com stable main" \
    > /etc/apt/sources.list.d/grafana.list

apt-get update
apt-get install -y azure-cli grafana prometheus \
    prometheus-node-exporter prometheus-blackbox-exporter

# Nginx
mkdir -p /opt/founddesk/releases /opt/founddesk/scripts

cat > /etc/nginx/sites-available/founddesk <<'EOF'
server {
    listen 127.0.0.1:80;
    server_name _;
    root /opt/founddesk/current;
    index index.html;

    location / {
        try_files $uri $uri/ =404;
    }

    location = /health.json {
        access_log off;
    }
}
EOF

rm -f /etc/nginx/sites-enabled/default
ln -sfn /etc/nginx/sites-available/founddesk /etc/nginx/sites-enabled/founddesk
nginx -t

# Keep all monitoring services on loopback
echo 'ARGS="--web.listen-address=127.0.0.1:9090"' > /etc/default/prometheus
echo 'ARGS="--web.listen-address=127.0.0.1:9100"' > /etc/default/prometheus-node-exporter
echo 'ARGS="--config.file=/etc/prometheus/blackbox.yml --web.listen-address=127.0.0.1:9115"' \
    > /etc/default/prometheus-blackbox-exporter

cat > /etc/prometheus/blackbox.yml <<'EOF'
modules:
  http_2xx:
    prober: http
    timeout: 5s
    http:
      preferred_ip_protocol: ip4
EOF

cat > /etc/prometheus/alerts.yml <<'EOF'
groups:
  - name: founddesk
    rules:
      - alert: FoundDeskDown
        expr: probe_success{job="blackbox"} == 0
        for: 1m
      - alert: FoundDeskNoData
        expr: absent(probe_success{job="blackbox"})
        for: 1m
EOF

cat > /etc/prometheus/prometheus.yml <<'EOF'
global:
  scrape_interval: 15s
  evaluation_interval: 15s

rule_files:
  - /etc/prometheus/alerts.yml

scrape_configs:
  - job_name: node
    static_configs:
      - targets: ['127.0.0.1:9100']

  - job_name: blackbox
    metrics_path: /probe
    params:
      module: [http_2xx]
    static_configs:
      - targets: ['http://127.0.0.1/health.json']
    relabel_configs:
      - source_labels: [__address__]
        target_label: __param_target
      - source_labels: [__param_target]
        target_label: instance
      - target_label: __address__
        replacement: 127.0.0.1:9115
EOF

mkdir -p /etc/systemd/system/grafana-server.service.d
cat > /etc/systemd/system/grafana-server.service.d/local.conf <<'EOF'
[Service]
Environment=GF_SERVER_HTTP_ADDR=127.0.0.1
EOF

systemctl daemon-reload
for svc in nginx prometheus prometheus-node-exporter prometheus-blackbox-exporter grafana-server; do
    systemctl enable "$svc"
    systemctl restart "$svc"
done

echo "BOOTSTRAP_SUCCESS"