import { type FormEvent, StrictMode, useEffect, useState } from 'react';
import { createRoot } from 'react-dom/client';
import { deleteApiSourcesById, getApiHealth, getApiSources, postApiSources, postApiSourcesByIdScans, type Source } from './api';
import { Albums, AlbumTracks, Artists, TrackDetails, UnsortedFiles } from './library';

function Health() {
  const [status, setStatus] = useState('checking');

  useEffect(() => {
    getApiHealth().then(({ data }) =>
      setStatus(
        data ? (data.postgres_reachable ? 'reachable' : 'unreachable') : 'unknown, because the server did not answer',
      ),
    );
  }, []);

  return <footer>Postgres: {status}</footer>;
}

function scanSummary({ scan_status, scan_failure, last_completed }: Source) {
  const last = last_completed && `last completed ${new Date(last_completed).toLocaleString()}`;
  const status = {
    never: 'never scanned',
    running: 'scanning',
    completed: 'scanned',
    failed: `scan failed: ${scan_failure}`,
  }[scan_status];
  return [status, last].filter(Boolean).join(', ');
}

function Sources() {
  const [sources, setSources] = useState<Source[]>();
  const [problem, setProblem] = useState<string>();
  const [adding, setAdding] = useState(false);

  async function refresh() {
    const { data } = await getApiSources();
    if (data) setSources(data);
    else setProblem('Safir could not list the sources.');
  }

  useEffect(() => {
    refresh();
  }, []);

  const scanning = sources?.some(({ scan_status }) => scan_status === 'running');
  useEffect(() => {
    if (!scanning) return;
    const timer = setInterval(refresh, 1000);
    return () => clearInterval(timer);
  }, [scanning]);

  async function scan({ id, name }: Source) {
    const { data, response } = await postApiSourcesByIdScans({ path: { id } });
    setProblem(data || response?.status === 409 ? undefined : `Safir could not scan ${name}.`);
    await refresh();
  }

  async function remove({ id, name }: Source) {
    if (!confirm(`Remove ${name}? Its files leave Safir, but stay on disk.`)) return;
    const { response } = await deleteApiSourcesById({ path: { id } });
    setProblem(response?.ok || response?.status === 404 ? undefined : `Safir could not remove ${name}.`);
    await refresh();
  }

  async function add(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const target = event.currentTarget;
    const form = new FormData(target);
    const body = { name: String(form.get('name')), path: String(form.get('path')) };
    setAdding(true);
    const { data, response } = await postApiSources({ body });
    setAdding(false);
    if (data) {
      setSources((sources = []) => [...sources, data]);
      setProblem(undefined);
      target.reset();
    } else if (response?.status === 422) {
      setProblem(`Safir can't read ${body.path}. Give the absolute path of a directory on the server.`);
    } else {
      setProblem('Safir could not add the source.');
    }
  }

  return (
    <main>
      <h1>Sources</h1>
      {sources?.length === 0 && <p>No sources yet.</p>}
      <ul>
        {sources?.map((source) => (
          <li key={source.id}>
            {source.name}: <code>{source.path}</code> ({scanSummary(source)}){' '}
            <button disabled={source.scan_status === 'running'} onClick={() => scan(source)}>
              Scan
            </button>{' '}
            <button onClick={() => remove(source)}>Remove</button>
          </li>
        ))}
      </ul>
      <form onSubmit={add}>
        <fieldset disabled={!sources || adding}>
          <label>
            Name <input name="name" required />
          </label>{' '}
          <label>
            Path <input name="path" required />
          </label>{' '}
          <button>Add source</button>
        </fieldset>
      </form>
      {problem && <p role="alert">{problem}</p>}
    </main>
  );
}

// The server answers 404 for any path that isn't a file, so pages live in the hash.
function useHash() {
  const [hash, setHash] = useState(location.hash);
  useEffect(() => {
    const update = () => setHash(location.hash);
    addEventListener('hashchange', update);
    return () => removeEventListener('hashchange', update);
  }, []);
  return hash;
}

function Page({ hash }: { hash: string }) {
  const [page, query] = hash.slice(2).split('?');
  const params = new URLSearchParams(query);
  const artist = params.get('artist') ?? '';
  switch (page) {
    case 'sources':
      return <Sources />;
    case 'unsorted':
      return <UnsortedFiles />;
    case 'albums':
      return <Albums artist={artist} />;
    case 'tracks':
      return <AlbumTracks artist={artist} album={params.get('album') ?? ''} />;
    case 'track':
      return <TrackDetails id={params.get('id') ?? ''} />;
    default:
      return <Artists />;
  }
}

function App() {
  const hash = useHash();
  return (
    <>
      <nav>
        <a href="#/artists">Artists</a> <a href="#/unsorted">Unsorted files</a> <a href="#/sources">Sources</a>
      </nav>
      <Page key={hash} hash={hash} />
      <Health />
    </>
  );
}

createRoot(document.getElementById('root')!).render(
  <StrictMode>
    <App />
  </StrictMode>,
);
