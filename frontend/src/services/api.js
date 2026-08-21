async function request(path, options = {}) {
  const response = await fetch(path, {
    credentials: 'include',
    headers: { 'Content-Type': 'application/json', ...(options.headers || {}) },
    ...options
  });

  if (response.status === 204) return null;
  const body = await response.json().catch(() => ({}));
  if (!response.ok) throw new Error(body.error || `HTTP ${response.status}`);
  return body;
}

export const api = {
  session: () => request('/api/v1/session'),
  login: (username, password) => request('/api/v1/session', {
    method: 'POST', body: JSON.stringify({ username, password })
  }),
  logout: () => request('/api/v1/session', { method: 'DELETE' }),
  summary: () => request('/api/v1/reports/summary'),
  consolidate: () => request('/api/v1/consolidation/run', { method: 'POST' })
};
