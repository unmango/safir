# Stored events record observations; the library is a view

v0.1.0 never writes to a source, so the files are the truth.
Stored events record only what Safir did and saw: a source added or removed, a scan started, completed or failed, and a file seen, changed, read again or gone.
A file event carries the file's tags and names what else it embeds (ADR 0005).

The library of artists, albums and tracks is a view over those events (ADR 0001).
No stored event names an artist or an album as a thing of its own.
Changing how Safir groups albums is then a code change and a rebuild, with no stored events to migrate.

Only a completed scan reports a file gone, so an unmounted disk never empties the library.

Library events arrive when a person can edit or override what the tags say.
Until then they would only repeat the observations.
