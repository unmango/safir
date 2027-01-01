# Safir

A cloud-native media management suite that meets you where you're at.

Safir is being rebooted.
`CONTEXT.md` holds the language, and `docs/adr/` holds the decisions behind v0.1.0.
The pre-reboot code is in this repository's history, at commit `46793c5` and on the `v2-*` branches.

## v0.1.0

Add a source, scan it, and browse the music it holds by artist, album and track.
Safir only reads from a source.

## Install

Safir needs a Kubernetes cluster with amd64 nodes, and a Postgres database it can reach.

```sh
helm install safir oci://ghcr.io/unmango/safir/safir \
  --set database.url='postgres://user:password@host:5432/safir'
kubectl port-forward service/safir 8080
```

Then open http://localhost:8080.
Safir has no accounts, so put your own access control in front of it before you expose it.

To keep the connection string out of Helm's values, set `database.existingSecret` to a Secret that holds it under the key `url`.
`database.existingSecretKey` picks another key.

Back up the whole database: the cover art in it can't be rebuilt from stored events.

To give Safir music to scan, list volumes under `media` in a values file:

```yaml
media:
  - name: music
    volume:
      nfs: { server: nas.local, path: /export/music }
# Only if the files aren't world-readable: a group that can read them.
podSecurityContext:
  supplementalGroups: [1000]
```

`volume` takes any Kubernetes volume source, such as `persistentVolumeClaim` or `hostPath`.
The chart mounts each one read-only at `/media/<name>`, so add `/media/music` as a source in Safir.
A scan fails if Safir can't read every folder in the source.

If Postgres offers TLS with a certificate no public authority signed, add `?sslmode=disable` to the connection string.

## Development

Run `nix develop`, then `make run`, and open http://localhost:8080.
`AGENTS.md` lists the other commands.
