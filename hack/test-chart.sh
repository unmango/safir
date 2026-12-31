#!/usr/bin/env bash
set -euo pipefail

trap 'kind delete cluster --name safir-test' EXIT
kind create cluster --name safir-test
kind load docker-image safir:test --name safir-test

# Kubernetes creates this shortly after the cluster is up, and pods need it.
kubectl wait --for=create serviceaccount/default --timeout=1m
kubectl run postgres --image=postgres:18-alpine --env=POSTGRES_PASSWORD=safir --port=5432 --expose
# Only group 2000 can read this, so the test also covers podSecurityContext.
docker exec safir-test-control-plane install -d -g 2000 -m 750 /srv/music

helm install safir charts/safir --wait --timeout 3m \
  --set image.repository=safir,image.tag=test \
  --set database.url=postgres://postgres:safir@postgres:5432/postgres \
  --set "media[0].name=music,media[0].volume.hostPath.path=/srv/music" \
  --set "podSecurityContext.supplementalGroups={2000}"

proxy=/api/v1/namespaces/default/services/safir:http/proxy
get() { kubectl get --raw "$proxy$1"; }

get / | grep '<title>Safir</title>'
# Postgres may still be starting.
for _ in {1..30}; do
  if get /api/health | grep '"postgres_reachable":true'; then ready=1; break; fi
  sleep 2
done
if [[ -z ${ready:-} ]]; then kubectl logs deployment/safir; exit 1; fi

# Safir rejects a source it can't read.
echo '{"name":"Music","path":"/media/music"}' |
  kubectl create --raw "$proxy/api/sources" -f - | grep '"path":"/media/music"'
