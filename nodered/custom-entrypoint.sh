#!/bin/bash
set -e

while [ ! -f /influxdb-apikey/influx.token.enc ]; do
  sleep 1
done
export INFLUX_TOKEN=$(openssl enc -pbkdf2 -d -base64 -pass pass:"$(cat /run/secrets/iotgw2_nodered_influx_key)" < /influxdb-apikey/influx.token.enc)

exec ./entrypoint.sh "$@"
