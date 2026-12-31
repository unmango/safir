# Safir keeps its own event store on Postgres, with keys instead of streams

Blood has no event sourcing library, so Safir writes a small one on Postgres through `pg`.
One append-only table holds every stored event, with a global position, a type name, JSON data and a list of keys.
Views update in the same transaction as the append.
Background work reads the table in order and keeps its own position.

Events carry keys, such as `source:<id>` and `file:<id>`, instead of living in one stream per aggregate.
An append can name a key query and the last position it read, and it fails if a newer event matches.
This is the Dynamic Consistency Boundary pattern.
It suits media, where one event often concerns a file, a track and an album at once, and it lets us wait to choose aggregates until we know the domain.
"One scan per source at a time" is such a condition.

## Considered options

KurrentDB over `grpc` is purpose-built, but it needs a second database for views and leans on Blood's unaudited TLS.
Embedded `bsqlite` gives one binary, but it puts the data on a pre-alpha rewrite of SQLite.
Postgres is boring on purpose: it is the part that has to survive a change of language (ADR 0002).
