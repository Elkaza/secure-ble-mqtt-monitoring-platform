#!/usr/bin/env bash
set -euo pipefail

PROJECT_PREFIX="${PROJECT_PREFIX:-iotgw2}"
ENV_FILE="${ENV_FILE:-.env}"
CERT_DIR="${CERT_DIR:-$HOME/4/hw2/myca/certs}"
NODERED_CERT_DIR="${NODERED_CERT_DIR:-$HOME/4/hw2/nodered}"

if ! command -v podman >/dev/null 2>&1; then
  echo "podman is required" >&2
  exit 1
fi

if ! command -v pwgen >/dev/null 2>&1; then
  echo "pwgen is required" >&2
  exit 1
fi

if [[ -f "$ENV_FILE" ]]; then
  # shellcheck disable=SC1090
  source "$ENV_FILE"
fi

create_or_replace_secret() {
  local name="$1"
  if podman secret inspect "$name" >/dev/null 2>&1; then
    podman secret rm "$name" >/dev/null
  fi
  podman secret create "$name" - >/dev/null
}

require_file() {
  local path="$1"
  if [[ ! -f "$path" ]]; then
    echo "Missing required file: $path" >&2
    exit 1
  fi
}

if [[ -n "${INFLUXDB_PASSWORD:-}" ]]; then
  printf '%s' "$INFLUXDB_PASSWORD" | create_or_replace_secret "${PROJECT_PREFIX}_influxdb_admin_password"
else
  pwgen -cnys 20 1 | create_or_replace_secret "${PROJECT_PREFIX}_influxdb_admin_password"
fi

if [[ -n "${GRAFANA_PASSWORD:-}" ]]; then
  printf '%s' "$GRAFANA_PASSWORD" | create_or_replace_secret "${PROJECT_PREFIX}_grafana_admin_password"
else
  pwgen -cnys 20 1 | create_or_replace_secret "${PROJECT_PREFIX}_grafana_admin_password"
fi

pwgen -cnys 20 1 | create_or_replace_secret "${PROJECT_PREFIX}_nodered_influx_key"
pwgen -cnys 20 1 | create_or_replace_secret "${PROJECT_PREFIX}_grafana_influx_key"

require_file "$CERT_DIR/ca.crt"
require_file "$CERT_DIR/ble.key"
require_file "$CERT_DIR/ble.crt"
require_file "$CERT_DIR/mosquitto.key"
require_file "$CERT_DIR/mosquitto.crt"
require_file "$CERT_DIR/client.key"
require_file "$CERT_DIR/client.crt"
require_file "$NODERED_CERT_DIR/nodered.key"
require_file "$NODERED_CERT_DIR/nodered.crt"

cat "$CERT_DIR/ca.crt" | create_or_replace_secret "${PROJECT_PREFIX}_ca_crt"
cat "$CERT_DIR/ble.key" | create_or_replace_secret "${PROJECT_PREFIX}_ble_client_key"
cat "$CERT_DIR/ble.crt" | create_or_replace_secret "${PROJECT_PREFIX}_ble_client_crt"
cat "$CERT_DIR/mosquitto.key" | create_or_replace_secret "${PROJECT_PREFIX}_mosquitto_key"
cat "$CERT_DIR/mosquitto.crt" | create_or_replace_secret "${PROJECT_PREFIX}_mosquitto_crt"
cat "$NODERED_CERT_DIR/nodered.key" | create_or_replace_secret "${PROJECT_PREFIX}_nodered_client_key"
cat "$NODERED_CERT_DIR/nodered.crt" | create_or_replace_secret "${PROJECT_PREFIX}_nodered_client_crt"
cat "$CERT_DIR/client.key" | create_or_replace_secret "${PROJECT_PREFIX}_client_key"
cat "$CERT_DIR/client.crt" | create_or_replace_secret "${PROJECT_PREFIX}_client_crt"

echo "Podman secrets created for ${PROJECT_PREFIX}."