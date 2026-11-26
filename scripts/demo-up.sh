#!/usr/bin/env bash
# 시연 준비: 클러스터 상태 확인, ArgoCD/Grafana/Prometheus 포트포워딩, 잠자기 방지.
# 사용법: ./scripts/demo-up.sh        (켜기)
#         ./scripts/demo-up.sh stop   (포트포워딩 끄기)
set -u
LOG_DIR="${TMPDIR:-/tmp}/cloud-board-demo"
mkdir -p "$LOG_DIR"

stop_forwards() {
  pkill -f "kubectl -n argocd port-forward svc/argocd-server" 2>/dev/null
  pkill -f "kubectl -n monitoring port-forward svc/monitoring-" 2>/dev/null
  pkill -f "caffeinate -dims -t 7200" 2>/dev/null
}

if [ "${1:-}" = "stop" ]; then
  stop_forwards
  echo "포트포워딩을 껐습니다."
  exit 0
fi

if ! docker info >/dev/null 2>&1; then
  echo "Docker Desktop 이 꺼져 있습니다. 켜고 1~2분 뒤 다시 실행하세요."
  exit 1
fi
if ! kubectl --request-timeout=10s get nodes >/dev/null 2>&1; then
  echo "클러스터에 연결할 수 없습니다. Docker Desktop 이 완전히 뜬 뒤 다시 실행하세요."
  exit 1
fi

stop_forwards
nohup caffeinate -dims -t 7200 >/dev/null 2>&1 &
nohup kubectl -n argocd port-forward svc/argocd-server 8443:443 >"$LOG_DIR/argocd.log" 2>&1 &
nohup kubectl -n monitoring port-forward svc/monitoring-grafana 3000:80 >"$LOG_DIR/grafana.log" 2>&1 &
nohup kubectl -n monitoring port-forward svc/monitoring-kube-prometheus-prometheus 9090:9090 >"$LOG_DIR/prometheus.log" 2>&1 &
sleep 3

echo "== 게시판 Pod"
kubectl -n board get pods
echo
echo "== ArgoCD"
kubectl -n argocd get applications
echo
echo "게시판      http://localhost:8080"
echo "ArgoCD      https://localhost:8443   admin / $(kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d)"
echo "Grafana     http://localhost:3000    admin / monitoring/values.yaml 의 adminPassword"
echo "Prometheus  http://localhost:9090/targets"
echo
echo "2시간 동안 잠자기를 막습니다. 끝나면 ./scripts/demo-up.sh stop"
