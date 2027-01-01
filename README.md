# Safir

A cloud-native media management suite that meets you where you're at.

Point Safir at the directories that hold your music, and it builds a library you can browse by artist, album and track.
It only reads your files: it never moves, renames or retags them.

- Reads tags from FLAC and MP3 files, and lists files without readable tags as unsorted, so nothing is hidden.
- Scans a source when you ask, and picks up new, changed and removed files.
- Joins an album split across sources.
- Serves everything the web UI does over an HTTP API, described at `/api/openapi.json`.

Safir doesn't play music, show cover art or scan on a schedule yet.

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
`CONTEXT.md` defines the project's terms, and `docs/adr/` records its decisions.

Safir was rewritten from scratch for 0.1.0.
The earlier code is at the `legacy` tag and on the `v2-*` branches.

## License

[GPL-3.0](COPYING)
