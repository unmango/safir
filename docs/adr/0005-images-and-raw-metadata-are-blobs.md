# Images and raw metadata are blobs beside the event store

A file event names the pictures a file carries and the metadata blocks Safir keeps as they are.
Their bytes live in the `blobs` table, keyed by SHA-256, and the event holds the hash.

Inside the event they would be base64 in JSON, repeated for every track of an album and read on every rebuild.
By hash, an album's tracks share one copy.

A blob is neither a stored event nor a view.
Safir can't rebuild one, so it never changes or deletes them, and a backup needs `blobs` as much as `stored_events`.
Safir saves a blob before it appends the event that names it, so an interrupted scan can leave an unused blob but never a missing one.

Keeping the raw blocks means a later Safir can read more from them without the file.

## Reading an unchanged file again

Each file event holds the revision of the tag reader that read the file.
Every format has its own revision, so a change to the MP3 reader doesn't read every FLAC file again.
The file extension chooses the format, because the tag reader has to decide before it reads the file.

A scan reads an unchanged file again if an older revision read it, and records `FileRead`.
It records the new revision even if it finds nothing, so it reads the file only once.
It leaves a file from a newer revision alone, such as after a rollback.
A failed read stores no revision, so the next scan tries again.

Safir 0.1.0 stored no revision.
A file without one counts as revision 1 if Safir stored embedded data for it.
Otherwise the next scan reads it.

If `FileRead` holds no tags or no embedded data, the views keep what they had.

## Considered options

An object store or a directory would keep images out of Postgres, but it adds a second place to run and back up.
