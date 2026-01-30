#!/bin/bash

# Fix Chaos Mesh webhook TLS certificate "not yet valid" / clock skew
# Restarts the controller-manager so it regenerates webhook certs with current time

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${CYAN}Restarting Chaos Mesh controller-manager to rotate webhook certificates...${NC}"
kubectl rollout restart deployment chaos-controller-manager -n chaos-mesh

echo -e "${YELLOW}Waiting for rollout (up to 120s)...${NC}"
kubectl rollout status deployment chaos-controller-manager -n chaos-mesh --timeout=120s

echo -e "${YELLOW}Waiting 30s for webhook certificates to be ready...${NC}"
sleep 30

echo -e "${GREEN}Done. You can now apply chaos workflows (e.g. terraform apply or import-chaos-workflows.sh)${NC}"
