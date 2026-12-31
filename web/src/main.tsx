import { type FormEvent, StrictMode, useEffect, useState } from 'react';
import { createRoot } from 'react-dom/client';
import { getApiHealth, getApiSources, postApiSources, type Source } from './api';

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

function Sources() {
  const [sources, setSources] = useState<Source[]>();
  const [problem, setProblem] = useState<string>();
  const [adding, setAdding] = useState(false);

  useEffect(() => {
    getApiSources().then(({ data }) => (data ? setSources(data) : setProblem('Safir could not list the sources.')));
  }, []);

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
        {sources?.map(({ id, name, path }) => (
          <li key={id}>
            {name}: <code>{path}</code>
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

createRoot(document.getElementById('root')!).render(
  <StrictMode>
    <Sources />
    <Health />
  </StrictMode>,
);
