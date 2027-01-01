# AGENTS.md

This file provides guidance to coding agents when working with code in this repository.

## Commands

Run these inside `nix develop` (Linux only), which provides Blood, Clang, Node, Yarn and Postgres.

```sh
make build    # Build the server into bin/safir and the web UI into web/dist
make run      # Build, start Postgres and serve http://localhost:8080
make test     # Start Postgres and run the tests against it
make check    # Type-check and lint the server
make test-chart  # Install the image and the chart on a throwaway kind cluster (needs Docker)
make db-stop  # Stop Postgres
```

`make run` and `make test` start a Postgres in `.make/postgres` on port 5433.
`DATABASE_URL` points the server and the tests at another one.
`yarn --cwd web dev` serves the web UI with hot reload and proxies `/api` to a running server.
`make web` generates the web UI's API client in `web/src/api` from `bin/safir openapi`, so run it once before `yarn dev` and again after an API change.
A new response or body type also needs a line in the `schemas` map in `src/openapi.blood`.
A new error needs a line in `failures` in the same file.

`src/stored_events.json` holds events exactly as Safir stored them.
Only ever add entries to it, one or more for each new stored event type.

`nix build` builds the server and the web UI, and `nix build .#image` builds the container image with nix2container.
After changing `web/yarn.lock` or `package.lock`, update the matching hash in `nix/package.nix`.

Blood and its AWS-LC archive come from the `blood` flake input, https://gitea.thecluster.io/nix/blood.
To upgrade, run `nix flake update blood`, set `toolchain` in `package.blood` to the same version, then run `blood pkg update` and update the `bloodDeps` hash in `nix/package.nix`.

release-please opens a release pull request from the Conventional Commits on `main`.
Merging it tags `v<version>` and publishes the image and the chart to ghcr.io.

## Designing the web UI

Read `docs/design.md` before you design or change a page in `web/`.

## Writing Blood

Blood is pre-1.0 and changes between releases, so learn it from the pinned toolchain, not from memory.
Before writing or editing `.blood` files, read the agent skill that ships with it:

```sh
cat "$(dirname "$(realpath "$(command -v blood)")")/../lib/blood/share/skill/SKILL.md"
```

Run `blood guide` for syntax and laws, `blood guide std` for standard library signatures, and `blood guide list` for all topics.
`blood guide style`, `naming` and `traps` cover idioms and common mistakes.
`blood show NAME` prints a symbol's source.
Run `make check` and `make test` after edits.

## Agent skills

### Issue tracker

Issues are tracked in this repo's GitHub Issues, via the `gh` CLI.
See `docs/agents/issue-tracker.md`.

### Triage labels

The five default triage labels, each named after its role: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`.
See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: one `CONTEXT.md` and `docs/adr/` at the repo root.
See `docs/agents/domain.md`.
