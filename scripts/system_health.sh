#!/usr/bin/env bash

set -u

PASS=0
FAIL=0
WARN=0

APP_HEALTH_URL="${APP_HEALTH_URL:-http://192.168.12.30:8080/health}"
K8S_NAMESPACE="${K8S_NAMESPACE:-careguide}"

check_pass() {
    echo "[PASS] $1"
    ((PASS+=1))
}

check_fail() {
    echo "[FAIL] $1"
    ((FAIL+=1))
}

check_warn() {
    echo "[WARN] $1"
    ((WARN+=1))
}

echo "======================================"
echo "       CARE GUIDE SYSTEM HEALTH"
echo "======================================"
echo "Hostname : $(hostname)"
echo "Date     : $(date '+%Y-%m-%d %H:%M:%S %Z')"
echo "Uptime   : $(uptime -p 2>/dev/null || uptime)"
echo

echo "----- SYSTEM RESOURCES -----"

CPU_CORES=$(nproc)
LOAD_AVG=$(awk '{print $1}' /proc/loadavg)

echo "CPU Cores : $CPU_CORES"
echo "Load Avg  : $LOAD_AVG"

if awk -v avgload="$LOAD_AVG" -v cores="$CPU_CORES" \
    'BEGIN {exit !(avgload <= cores * 2)}'; then
    check_pass "CPU load within acceptable limit"
else
    check_warn "High CPU load detected"
fi

MEMORY_USAGE=$(free | awk '/Mem:/ {printf "%.0f", $3/$2*100}')
echo "Memory    : ${MEMORY_USAGE}% used"

if [ "$MEMORY_USAGE" -lt 90 ]; then
    check_pass "Memory usage below 90%"
else
    check_fail "Memory usage is at or above 90%"
fi

DISK_USAGE=$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')
echo "Root Disk : ${DISK_USAGE}% used"

if [ "$DISK_USAGE" -lt 80 ]; then
    check_pass "Root disk usage below 80%"
else
    check_fail "Root disk usage is at or above 80%"
fi

echo
echo "----- DOCKER -----"

if command -v docker >/dev/null 2>&1; then
    if docker info >/dev/null 2>&1; then
        check_pass "Docker daemon is running"
    else
        check_fail "Docker daemon is unavailable"
    fi
else
    check_warn "Docker is not installed"
fi

echo
echo "----- KUBERNETES -----"

if command -v kubectl >/dev/null 2>&1 &&
   kubectl cluster-info >/dev/null 2>&1; then

    NODE_STATUS=$(kubectl get nodes \
        --no-headers 2>/dev/null | awk '{print $2}')

    if echo "$NODE_STATUS" | grep -q "Ready"; then
        check_pass "Kubernetes node is Ready"
    else
        check_fail "Kubernetes node is not Ready"
    fi

    READY_REPLICAS=$(kubectl get deployment careguide-api \
        -n "$K8S_NAMESPACE" \
        -o jsonpath='{.status.readyReplicas}' 2>/dev/null)

    DESIRED_REPLICAS=$(kubectl get deployment careguide-api \
        -n "$K8S_NAMESPACE" \
        -o jsonpath='{.spec.replicas}' 2>/dev/null)

    READY_REPLICAS=${READY_REPLICAS:-0}
    DESIRED_REPLICAS=${DESIRED_REPLICAS:-0}

    echo "API Pods  : ${READY_REPLICAS}/${DESIRED_REPLICAS}"

    if [ "$DESIRED_REPLICAS" -gt 0 ] &&
       [ "$READY_REPLICAS" -eq "$DESIRED_REPLICAS" ]; then
        check_pass "CareGuide Kubernetes deployment is healthy"
    else
        check_fail "CareGuide deployment replicas are not ready"
    fi

    HPA_TARGET=$(kubectl get hpa careguide-api \
        -n "$K8S_NAMESPACE" \
        -o jsonpath='{.status.currentMetrics[0].resource.current.averageUtilization}' \
        2>/dev/null)

    if [ -n "$HPA_TARGET" ]; then
        check_pass "HPA metrics available: ${HPA_TARGET}% CPU"
    else
        check_warn "HPA metrics are currently unavailable"
    fi

else
    check_warn "Kubernetes cluster is unavailable or kubectl is not installed"
fi

echo
echo "----- CARE GUIDE API -----"

if command -v curl >/dev/null 2>&1; then
    if API_RESPONSE=$(curl -fsS --max-time 5 "$APP_HEALTH_URL" 2>/dev/null); then
        echo "API Response: $API_RESPONSE"
        check_pass "CareGuide API health endpoint is responding"
    else
        check_fail "CareGuide API health endpoint is unavailable: $APP_HEALTH_URL"
    fi
else
    check_warn "curl is not installed; API health check skipped"
fi

echo
echo "======================================"
echo "             SUMMARY"
echo "======================================"
echo "PASS : $PASS"
echo "WARN : $WARN"
echo "FAIL : $FAIL"
echo "======================================"

if [ "$FAIL" -gt 0 ]; then
    echo "RESULT: UNHEALTHY"
    exit 1
else
    echo "RESULT: HEALTHY"
    exit 0
fi
