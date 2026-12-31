# Safir is written in Blood, and v0.1.0 is the test

Safir's server is written in [Blood](https://blood-lang.org/).
Blood ships what v0.1.0 needs in its own repository: `http` with a derived router and OpenAPI document, `pg`, `sql` migrations and `walk`.
Its effect system gives ports and adapters for free: a function `needs` a service, and a test `provide`s another one.

Blood is early pre-alpha.
It promises no backward compatibility before 1.0, its ownership checker has known gaps, and upstream takes no outside pull requests.
So we limit what we stake on it:

- Stored events are JSON in Postgres (ADR 0003), so they outlive the language.
- The repository pins the compiler version, and an upgrade is its own pull request.
- Postgres authentication uses the AWS-LC backends, because Blood's own cryptography is unaudited.
- The web UI is React and Vite against the OpenAPI document, so only one part of Safir rides on Blood.

v0.1.0 is the test, with no separate spike.
The first ticket cuts a thin slice through the event store, a view, the HTTP API, the UI and the stored-events test, so the risk shows up early.
Blood is a hindrance when a compiler or package bug blocks a ticket and has no workaround within a day.
Then we rewrite the server in another language on the same Postgres schema.

## Considered options

Copying the unmango/wishlists stack (C#, Marten) was the low-risk choice, and the maintainer turned it down in favor of a newer stack.
F# with EventStoreDB was the last rewrite's stack, and that rewrite stalled on storage plumbing.
