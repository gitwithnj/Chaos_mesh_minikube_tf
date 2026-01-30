#!/bin/bash

# Fix Chaos Mesh NetworkChaos "unable to flush ip sets for pod" error
# Cleans stuck state and restarts components so network chaos can be re-applied

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

NAMESPACE="${1:-dockerimagesloaded}"
CHAOS_NAME="${2:-resume-app-network-delay}"

echo -e "${CYAN}========================================${NC}"
echo -e "${CYAN}  Fix NetworkChaos ipset Error${NC}"
echo -e "${CYAN}========================================${NC}"
echo ""
echo -e "Namespace: ${NAMESPACE}"
echo -e "NetworkChaos: ${CHAOS_NAME}"
echo ""

# 1. Delete the failing NetworkChaos (stops further attempts)
echo -e "${YELLOW}[1/4] Deleting NetworkChaos ${CHAOS_NAME}...${NC}"
kubectl delete networkchaos "$CHAOS_NAME" -n "$NAMESPACE" --ignore-not-found --wait=false
echo -e "${GREEN}  Done${NC}"
echo ""

# 2. Clean up any stuck PodNetworkChaos for resume-app pods
echo -e "${YELLOW}[2/4] Cleaning PodNetworkChaos in ${NAMESPACE}...${NC}"
for pnc in $(kubectl get podnetworkchaos -n "$NAMESPACE" -o name 2>/dev/null); do
  kubectl delete "$pnc" -n "$NAMESPACE" --ignore-not-found --wait=false
done
echo -e "${GREEN}  Done${NC}"
echo ""

# 3. Restart target pods so they get a clean network namespace
echo -e "${YELLOW}[3/4] Restarting resume-app deployment...${NC}"
kubectl rollout restart deployment resume-app -n "$NAMESPACE"
kubectl rollout status deployment resume-app -n "$NAMESPACE" --timeout=120s
echo -e "${GREEN}  Done${NC}"
echo ""

# 4. Restart chaos-daemon so it doesn't hold stale ipset state
echo -e "${YELLOW}[4/4] Restarting Chaos Mesh chaos-daemon...${NC}"
kubectl rollout restart daemonset chaos-daemon -n chaos-mesh
kubectl rollout status daemonset chaos-daemon -n chaos-mesh --timeout=120s
echo -e "${GREEN}  Done${NC}"
echo ""

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  Fix complete${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo -e "Wait ~30s, then re-apply network delay:"
echo -e "  ${CYAN}kubectl apply -f chaos-workflows/network-delay-workflow.yaml${NC}"
echo ""
