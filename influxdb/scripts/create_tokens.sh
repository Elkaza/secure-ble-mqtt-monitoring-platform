#!/bin/bash

ID=$(influx bucket ls --name bucket0 --json | jq -r '.[0].id')

TOKEN=$(influx auth create \
--description "NodeRED" \
--org org0 \
--read-bucket $ID \
--write-bucket $ID \
--json | jq -r '.token')

openssl enc -pbkdf2 -base64 -pass pass:"$(cat /run/secrets/iotgw2_nodered_influx_key)" <<< "$TOKEN" > /nodered-apikey/influx.token.enc

TOKEN=$(influx auth create \
--description "Grafana" \
--org org0 \
--read-bucket $ID \
--json | jq -r '.token')

openssl enc -pbkdf2 -base64 -pass pass:"$(cat /run/secrets/iotgw2_grafana_influx_key)" <<< "$TOKEN" > /grafana-apikey/influx.token.enc

