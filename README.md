# Network Telemetry Testbed Using Containerlab and gNMI

## Project Overview

This project demonstrates a virtual network telemetry testbed
built using Containerlab, Docker, and Nokia SR Linux.

The testbed contains two routers and two Linux clients.
It demonstrates end-to-end IP connectivity, static routing,
and network monitoring using gNMI telemetry.

## Network Topology

C1 --- R1 --- R2 --- C2

- C1: Linux Client 1
- R1: Nokia SR Linux Router 1
- R2: Nokia SR Linux Router 2
- C2: Linux Client 2

## IP Addressing

| Device | Interface | IPv4 Address |
|---|---|---|
| C1 | eth1 | 10.0.1.2/24 |
| R1 | ethernet-1/1 | 10.0.1.1/24 |
| R1 | ethernet-1/2 | 192.168.254.1/24 |
| R2 | ethernet-1/2 | 192.168.254.2/24 |
| R2 | ethernet-1/1 | 10.0.2.1/24 |
| C2 | eth1 | 10.0.2.2/24 |

Static routes provide connectivity between the client networks.

## Technologies

- Ubuntu Server
- Docker
- Containerlab
- Nokia SR Linux
- gNMI and gNMIc
- Python
- Pandas-compatible CSV data
- Matplotlib

## Repository Structure

- telemetry-testbed-public.yaml: Containerlab topology
- srl1-fixed.cfg: Router 1 startup configuration
- srl2-fixed.cfg: Router 2 startup configuration
- start-project-public.sh: Deployment and connectivity test
- test-project.sh: Additional network tests
- configure-clients.sh: Client network configuration
- docker/Dockerfile: Custom Linux client image definition
- telemetry-results/: Telemetry data, conversion, and plots

## Requirements

Install Docker, Containerlab, and gNMIc on a Linux host.

The topology requires these container images:

- ghcr.io/nokia/srlinux
- giros-dit/clab-telemetry-testbed-ubuntu:latest

The Linux client image can also be built from the Dockerfile
included in this repository.

## Deployment

Make the scripts executable:

    chmod +x start-project-public.sh
    chmod +x test-project.sh
    chmod +x configure-clients.sh

Deploy the topology:

    sudo containerlab deploy -t telemetry-testbed-public.yaml

Inspect the containers:

    sudo containerlab inspect -t telemetry-testbed-public.yaml

Test end-to-end connectivity:

    sudo docker exec clab-telemetry-testbed-srl-srl-c1 \
      ping -c 4 10.0.2.2

The start-project-public.sh script can be used to run deployment,
connectivity checks, and a gNMI Get request.

## Network Telemetry

The project uses gNMI over gRPC to retrieve operational data
from Nokia SR Linux.

The management gNMI service uses TCP port 57400 in the
tested environment.

The telemetry experiments included:

1. Retrieving router interface operational state.
2. Retrieving router hostname information.
3. Subscribing to interface statistics using gNMI STREAM mode.
4. Generating ICMP traffic between the Linux clients.
5. Observing interface counter changes.
6. Converting collected JSON data into CSV.
7. Plotting the collected statistics using Python.

## Experimental Results

The tested topology successfully established connectivity
between C1 and C2, with zero packet loss in the recorded
four-packet connectivity test.

In one collected telemetry sample series:

- Incoming packets increased from 315 to 416.
- Outgoing packets increased from 348 to 450.
- The subscription sample interval was 5 seconds.

These counter increases demonstrate measurable traffic activity
during the experiment.

The recorded output is available in:

- telemetry-results/r1-telemetry.json
- telemetry-results/r1-telemetry.csv
- telemetry-results/r1-telemetry-graph.png

## Telemetry Visualization

![R1 Telemetry Graph](telemetry-results/r1-telemetry-graph.png)

## Security Notes

Device credentials and generated private configurations are
not included in this public repository.

The gNMI test script prompts for the device password.

The --skip-verify option is intended only for this isolated
educational lab using a self-signed TLS certificate.
Production networks should validate server certificates.

## Validation Status

The original working testbed was validated with saved Nokia
JSON configurations, successful client connectivity, and
live gNMI telemetry collection.

The public topology uses simplified Nokia startup
configuration files. A fresh deployment using these
public configuration files has not yet been independently
validated.

## Project Scope

This implementation uses Nokia SR Linux and gNMI telemetry.

It is not a Cisco IOS XE NETCONF/YANG-Push implementation.

## Attribution

This educational project is adapted from:

https://github.com/giros-dit/containerlab-telemetry-testbed

The original project's license is retained in LICENSE.
