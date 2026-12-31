SHELL := bash

PGDATA := .make/postgres
export DATABASE_URL ?= postgres://safir:safir@127.0.0.1:5433/postgres

.PHONY: build server web check test test-chart run db db-stop

build: server web

server:
	blood build -o bin/safir

web: server web/node_modules
	@mkdir -p .make
	bin/safir openapi > .make/openapi.json
	yarn --cwd web openapi-ts -i ../.make/openapi.json -o src/api
	yarn --cwd web build

web/node_modules: web/package.json web/yarn.lock
	yarn --cwd web install --frozen-lockfile
	@touch $@

check:
	blood check
	blood lint

test: db
	blood test

test-chart: export KUBECONFIG := $(CURDIR)/.make/kubeconfig
test-chart:
	nix run .#image.copyTo -- docker-daemon:safir:test
	mkdir -p .make
	hack/test-chart.sh

run: build db
	bin/safir

db: $(PGDATA)
	pg_ctl -D $(PGDATA) status >/dev/null || pg_ctl -D $(PGDATA) -l $(PGDATA)/log -o "-p 5433 -k ''" -w start

db-stop:
	pg_ctl -D $(PGDATA) stop

$(PGDATA):
	initdb -D $@ -U safir -A scram-sha-256 --pwfile=<(echo safir) >/dev/null
