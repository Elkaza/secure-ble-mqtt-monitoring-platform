#!/bin/bash

echo "IoT-GW debug client"

echo "Subscribing to sensors ..."
stdbuf -o0 mosquitto_sub --cafile /run/secrets/iotgw2_ca_crt --cert /run/secrets/iotgw2_client_crt --key /run/secrets/iotgw2_client_key -h mosquitto -p 8883 --tls-version tlsv1.3  -t "/sensors/#" -v
