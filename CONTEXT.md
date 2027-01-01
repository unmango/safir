# Safir

A media management suite. v0.1.0 observes music files in sources and builds a browsable library from them.

## Language

**Source**:
A place that holds files, which Safir reaches through the source port. v0.1.0 has one kind: a directory the Safir process can read. Safir never writes to a source.
_Avoid_: agent, mount, folder, library

**File**:
One file in a source, identified by its source and its path within that source. Size and modified time tell Safir when a file changed. A moved file is a gone file and a newly seen file.
_Avoid_: media, item, asset

**Scan**:
One walk of a whole source, started on demand. A scan starts, then completes or fails. Removing its source stops a scan, which then stores no further event. Only a completed scan can report a file gone, and a source runs one scan at a time.
_Avoid_: sync, import, index, refresh

**Observation**:
A fact a scan saw in a source: a file seen, changed, read again or gone. Every stored event about a file is an observation.
_Avoid_: change, update, mutation

**Tag**:
A text field embedded in a music file. Safir stores every tag it reads, and names seven for the library: artist, album artist, album, title, track number, disc number, year. v0.1.0 reads tags from FLAC and MP3 files. Safir records other files without tags.
_Avoid_: metadata (when you mean embedded fields), label

**Embedded**:
What a music file holds besides its tags: audio details such as sample rate and length, pictures such as cover art, and blocks. A block is metadata kept as the file has it.
_Avoid_: properties, artwork (when you mean every picture)

**Blob**:
The bytes of a picture or a block, named by their SHA-256. A stored event names a blob instead of holding it. See ADR 0005.
_Avoid_: attachment, asset

**Revision**:
A number the tag reader raises when it can read more from a file format. Each format has its own. A file event holds the revision that read the file, and a scan reads an unchanged file again if an older revision read it. See ADR 0005.
_Avoid_: version (when you mean the reader's)

**Library**:
The view of every file's tags as artists, albums and tracks. Safir rebuilds it from stored events, so it holds nothing of its own.
_Avoid_: catalog, collection, database

**Album**:
The tracks that share an album artist and an album title. A file without an album artist uses its artist. A file missing either lands under "Unknown".
_Avoid_: release, record

**Track**:
A file with tags, as the library shows it.
_Avoid_: song

**Unsorted file**:
A file with no tags Safir can read. The library lists these separately, so no file is hidden.
_Avoid_: orphan, unknown file

**Stored event**:
A fact Safir has appended to its event store. A stored event's type and fields never change. See ADR 0001.
_Avoid_: message, record

**Key**:
A string on a stored event that names what the event is about, such as `source:<id>` or `file:<id>`. An append can be conditional on no newer event carrying a key, or no newer event of one type carrying it. Other event stores call this a tag; Safir keeps "tag" for music files. See ADR 0003.
_Avoid_: tag, stream, aggregate id

**View**:
Data built from stored events for reading. Every view is disposable and can be rebuilt.
_Avoid_: projection, read model

**Port**:
An interface Safir's core needs from the outside. A port exists only once it has a real adapter. v0.1.0 has two: the source port and the tag reader.

**Adapter**:
One implementation of a port, such as the directory source or the in-memory source used in tests.
