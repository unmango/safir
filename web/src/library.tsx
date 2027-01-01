import { type ReactNode, useEffect, useState } from 'react';
import {
  getApiLibraryAlbums,
  getApiLibraryArtists,
  getApiLibraryTracks,
  getApiLibraryTracksById,
  getApiLibraryUnsorted,
  type Track,
} from './api';

const link = (page: string, params: Record<string, string>) => `#/${page}?${new URLSearchParams(params)}`;

type Answer<T> = { data?: T; response?: Response };

function Loaded<T>({ request, children }: { request: () => Promise<Answer<T>>; children: (data: T) => ReactNode }) {
  const [answer, setAnswer] = useState<Answer<T>>();
  useEffect(() => {
    request().then(setAnswer);
    // The page remounts when its address changes.
  }, []);
  if (!answer) return <p>Loading.</p>;
  if (answer.data !== undefined) return children(answer.data);
  return <p role="alert">{answer.response?.status === 404 ? 'Not in the library.' : 'Safir could not load this page.'}</p>;
}

function Links({ items, empty }: { items: { name: string; href: string }[]; empty: string }) {
  if (items.length === 0) return <p>{empty}</p>;
  return (
    <ul>
      {items.map(({ name, href }) => (
        <li key={name}>
          <a href={href}>{name}</a>
        </li>
      ))}
    </ul>
  );
}

export function Artists() {
  return (
    <main>
      <h1>Artists</h1>
      <Loaded request={() => getApiLibraryArtists()}>
        {(artists) => (
          <Links
            items={artists.map(({ name }) => ({ name, href: link('albums', { artist: name }) }))}
            empty="No artists yet. Add a source and scan it."
          />
        )}
      </Loaded>
    </main>
  );
}

export function Albums({ artist }: { artist: string }) {
  return (
    <main>
      <h1>{artist}</h1>
      <Loaded request={() => getApiLibraryAlbums({ query: { artist } })}>
        {(albums) => (
          <Links
            items={albums.map(({ title }) => ({ name: title, href: link('tracks', { artist, album: title }) }))}
            empty="No albums."
          />
        )}
      </Loaded>
    </main>
  );
}

export function AlbumTracks({ artist, album }: { artist: string; album: string }) {
  return (
    <main>
      <h1>{album}</h1>
      <p>
        <a href={link('albums', { artist })}>{artist}</a>
      </p>
      <Loaded request={() => getApiLibraryTracks({ query: { artist, album } })}>
        {(tracks) =>
          tracks.length === 0 ? (
            <p>No tracks.</p>
          ) : (
            <table>
              <thead>
                <tr>
                  <th>Disc</th>
                  <th>Track</th>
                  <th>Title</th>
                  <th>Artist</th>
                </tr>
              </thead>
              <tbody>
                {tracks.map((track) => (
                  <tr key={track.id}>
                    <td>{track.disc_number}</td>
                    <td>{track.track_number}</td>
                    <td>
                      <a href={link('track', { id: track.id })}>{track.title?.trim() || track.path}</a>
                    </td>
                    <td>{track.artist}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          )
        }
      </Loaded>
    </main>
  );
}

// Files scanned before Safir kept every tag have only the named ones.
function tagRows({ all, ...named }: Track['tags']) {
  return Object.entries(all ?? named).flatMap(([name, values]) => (values ? [{ name, values: [values].flat() }] : []));
}

export function TrackDetails({ id }: { id: string }) {
  return (
    <main>
      <Loaded request={() => getApiLibraryTracksById({ path: { id } })}>
        {({ library_artist: artist, library_album: album, tags, ...file }) => (
          <>
            <h1>{tags.title?.trim() || file.path}</h1>
            <p>
              <a href={link('albums', { artist })}>{artist}</a>, <a href={link('tracks', { artist, album })}>{album}</a>
            </p>
            <h2>Tags</h2>
            <dl>
              {tagRows(tags).map(({ name, values }) => (
                <div key={name}>
                  <dt>{name}</dt>
                  {values.map((value, i) => (
                    <dd key={i}>{value}</dd>
                  ))}
                </div>
              ))}
            </dl>
            <h2>File</h2>
            <dl>
              <dt>Source</dt>
              <dd>
                {file.source_name}: <code>{file.source_path}</code>
              </dd>
              <dt>Path</dt>
              <dd>
                <code>{file.path}</code>
              </dd>
              <dt>Size</dt>
              <dd>{file.size.toLocaleString()} bytes</dd>
              <dt>Modified</dt>
              <dd>{new Date(file.modified).toLocaleString()}</dd>
            </dl>
          </>
        )}
      </Loaded>
    </main>
  );
}

export function UnsortedFiles() {
  return (
    <main>
      <h1>Unsorted files</h1>
      <Loaded request={() => getApiLibraryUnsorted()}>
        {(files) =>
          files.length === 0 ? (
            <p>No unsorted files.</p>
          ) : (
            <ul>
              {files.map((file) => (
                <li key={file.id}>
                  {file.source_name}: <code>{file.path}</code> ({file.size.toLocaleString()} bytes, modified{' '}
                  {new Date(file.modified).toLocaleString()})
                </li>
              ))}
            </ul>
          )
        }
      </Loaded>
    </main>
  );
}
