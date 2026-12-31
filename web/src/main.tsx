import { StrictMode, useEffect, useState } from 'react';
import { createRoot } from 'react-dom/client';

function App() {
  const [status, setStatus] = useState('checking');

  useEffect(() => {
    fetch('/api/health')
      .then((response) => response.json())
      .then((health: { postgres_reachable: boolean }) =>
        setStatus(health.postgres_reachable ? 'reachable' : 'unreachable'),
      )
      .catch(() => setStatus('unknown, because the server did not answer'));
  }, []);

  return (
    <main>
      <h1>Safir</h1>
      <p>Postgres: {status}</p>
    </main>
  );
}

createRoot(document.getElementById('root')!).render(
  <StrictMode>
    <App />
  </StrictMode>,
);
