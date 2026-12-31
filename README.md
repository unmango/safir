# Safir

A cloud-native media management suite that meets you where you're at.

Safir is being rebooted.
`CONTEXT.md` holds the language, and `docs/adr/` holds the decisions behind v0.1.0.
The pre-reboot code is in this repository's history, at commit `46793c5` and on the `v2-*` branches.

## v0.1.0

Add a source, scan it, and browse the music it holds by artist, album and track.
Safir only reads from a source.

## Development

Run `nix develop`, then `make run`, and open http://localhost:8080.
`AGENTS.md` lists the other commands.
