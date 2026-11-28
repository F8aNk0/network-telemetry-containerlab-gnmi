#!/bin/bash
set -e

C1="clab-telemetry-testbed-srl-srl-c1"
C2="clab-telemetry-testbed-srl-srl-c2"

echo "Checking client containers..."

for C in "$C1" "$C2"; do
    if [ "$(sudo docker inspect -f '{{.State.Running}}' "$C")" != "true" ]; then
        echo "ERROR: $C is not running"
        exit 1
    fi
done

echo "Configuring Client 1..."
sudo docker exec "$C1" ip addr replace 10.0.1.2/24 dev eth1
sudo docker exec "$C1" ip route replace 10.0.2.0/24 via 10.0.1.1 dev eth1

echo "Configuring Client 2..."
sudo docker exec "$C2" ip addr replace 10.0.2.2/24 dev eth1
sudo docker exec "$C2" ip route replace 10.0.1.0/24 via 10.0.2.1 dev eth1

echo "Client configuration completed successfully!"
