const API = 'http://localhost:5000/api'; // Node.js
// const API = 'http://localhost:8080/api'; // Java Spring

async function request(url, options = {}) {
  const res = await fetch(url, {
    ...options,
    headers: {
      'Content-Type': 'application/json',
      ...options.headers,
      Authorization: `Bearer ${localStorage.getItem('token') || ''}`
    }
  });
  if (!res.ok) throw new Error(await res.text());
  return res.json();
}