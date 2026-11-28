#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

TOPOLOGY="telemetry-testbed-public.yaml"
LAB="telemetry-testbed-srl-srl"

echo "=== Deploying Network Telemetry Lab ==="
sudo containerlab deploy -t "$TOPOLOGY"

echo "=== Inspecting Containers ==="
sudo containerlab inspect -t "$TOPOLOGY"

echo "=== Testing Connectivity ==="
sudo docker exec "clab-${LAB}-c1" \
  ping -c 4 -W 2 10.0.2.2

echo "=== Testing gNMI ==="

if ! command -v gnmic >/dev/null 2>&1; then
  echo "WARNING: gnmic is not installed."
  exit 0
fi

R1_IP=$(sudo docker inspect \
  -f '{{with index .NetworkSettings.Networks "clab"}}{{.IPAddress}}{{end}}' \
  "clab-${LAB}-r1")

if [[ -z "$R1_IP" ]]; then
  echo "ERROR: R1 management IP not found."
  exit 1
fi

if [[ -z "${GNMI_PASSWORD:-}" ]]; then
  read -r -s -p "Enter Nokia gNMI password: " GNMI_PASSWORD
  echo
fi

gnmic -a "${R1_IP}:57400" \
  --skip-verify \
  -u admin \
  -p "$GNMI_PASSWORD" \
  --encoding json_ietf \
  get --type state \
  --path '/interface[name=ethernet-1/1]/oper-state'

echo "=== PROJECT TEST COMPLETED ==="
