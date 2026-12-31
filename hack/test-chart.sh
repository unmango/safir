#!/usr/bin/env bash
set -euo pipefail

trap 'kind delete cluster --name safir-test' EXIT
kind create cluster --name safir-test
kind load docker-image safir:test --name safir-test

kubectl run postgres --image=postgres:18-alpine --env=POSTGRES_PASSWORD=safir --port=5432 --expose
helm install safir charts/safir --wait --timeout 3m \
  --set image.repository=safir,image.tag=test \
  --set database.url=postgres://postgres:safir@postgres:5432/postgres

get() { kubectl get --raw "/api/v1/namespaces/default/services/safir:http/proxy$1"; }

get / | grep '<title>Safir</title>'
# Postgres may still be starting.
for _ in {1..30}; do
  if get /api/health | grep '"postgres_reachable":true'; then exit 0; fi
  sleep 2
done
kubectl logs deployment/safir
exit 1
