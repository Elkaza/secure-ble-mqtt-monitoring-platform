# Secure BLE MQTT Monitoring Platform

End-to-end IoT telemetry pipeline running on a Raspberry Pi 5 with BLE sensor acquisition, MQTT messaging, Node-RED processing, InfluxDB storage, and Grafana dashboards.

## Overview

This project demonstrates a complete monitoring stack for BLE-based sensor data:

BLE sensor -> Python BLE client -> Mosquitto MQTT -> Node-RED -> InfluxDB -> Grafana

The stack is containerized with Podman Compose and designed to run locally on a Raspberry Pi 5.

## Highlights

- BLE sensor data collection and forwarding into MQTT
- Node-RED flow for processing and forwarding telemetry
- InfluxDB time-series storage
- Grafana dashboards for visualization
- TLS-secured MQTT communication using CA and client certificates
- Podman secrets for passwords, API keys, and certificates
- Node-RED credential secret loaded from environment instead of hardcoded config

## Tech Stack

- Raspberry Pi 5
- Podman / Podman Compose
- Python
- Mosquitto MQTT
- Node-RED
- InfluxDB 2
- Grafana
- TLS / x.509 certificates

## Repository Structure

- `ble/` : BLE acquisition container
- `mosquitto/` : MQTT broker container and config
- `nodered/` : Node-RED runtime and flow configuration
- `influxdb/` : InfluxDB setup and token creation scripts
- `grafana/` : Grafana container startup logic
- `grafana-provisioning/` : Grafana datasource provisioning
- `grafana-dashboards/` : Dashboard JSON files
- `client/` : MQTT subscriber/test client
- `podman-compose.yml` : multi-container deployment definition
- `.env.example` : safe example environment variables
- `create_secrets.sh` : helper script to create required Podman secrets

## Security Notes

This public repository does not include real passwords, API tokens, TLS private keys, or certificate files.

Sensitive items are handled through:

- `.env` for local-only environment values
- Podman secrets for admin passwords, token encryption keys, and client/server certificates
- runtime-mounted secrets under `/run/secrets`

## Local Setup

1. Copy `.env.example` to `.env` and adjust values if needed.
2. Create the required Podman secrets:
   - `chmod +x create_secrets.sh`
   - `./create_secrets.sh`
3. Start the stack:
   - `podman-compose up -d --build`

## Notes

- The default `create_secrets.sh` expects your certificate files to exist locally on the deployment host.
- You can override those locations with `CERT_DIR` and `NODERED_CERT_DIR` when running the script.
- This repository is intended to be GitHub-safe and deployment-ready, but actual secrets must be created on the target host.