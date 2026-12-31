# Stored events are contracts; views are disposable

Safir's stored events will become its public event streams, and a library's history has to stay readable by every later release.
So a stored event is a contract for good.
A release may add event types, or add fields that are optional or have a default.
It never renames, retypes, repurposes or deletes a stored event type or field.
A change that needs a new shape adds a new versioned event type, and the views handle both.

Views are disposable.
Safir can drop any view and rebuild it from stored events.

A test enforces this.
A fixture holds events exactly as Safir stored them, and it only ever gains entries.
The test appends them raw to an empty store, rebuilds the views and checks the result.
It fails if the current code would store an event under a different type name or with different fields.

This follows ADR 0001 in unmango/wishlists.
