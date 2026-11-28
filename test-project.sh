#!/bin/bash
set -e

echo "==================================="
echo " Containerlab Project Final Test"
echo "==================================="

echo
echo "[1] Checking network topology..."
sudo containerlab inspect -t telemetry-testbed-public.yaml

echo
echo "[2] Configuring clients..."
./configure-clients.sh

echo
echo "[3] Testing Client 1 to Router 1..."
sudo docker exec clab-telemetry-testbed-srl-srl-c1 \
  ping -c 4 -W 2 10.0.1.1

echo
echo "[4] Testing Client 2 to Router 2..."
sudo docker exec clab-telemetry-testbed-srl-srl-c2 \
  ping -c 4 -W 2 10.0.2.1

echo
echo "[5] Testing End-to-End Connectivity..."
sudo docker exec clab-telemetry-testbed-srl-srl-c1 \
  ping -c 4 -W 2 10.0.2.2

echo
echo "[6] Checking R1 interface..."
sudo docker exec clab-telemetry-testbed-srl-srl-r1 \
  sr_cli -d "show interface ethernet-1/1"

echo
echo "==================================="
echo " ALL NETWORK TESTS COMPLETED!"
echo "==================================="
