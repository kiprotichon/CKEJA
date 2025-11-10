function isLoggedIn() {
    return !!localStorage.getItem('token');
  }
  
  function logout() {
    localStorage.removeItem('token');
    window.location.href = 'login.html';
  }
  
  async function register(e) {
    e.preventDefault();
    const form = e.target;
    const data = {
      name: form.name.value,
      email: form.email.value,
      password: form.password.value
    };
    try {
      const res = await request(`${API}/auth/register`, { method: 'POST', body: JSON.stringify(data) });
      localStorage.setItem('token', res.token);
      window.location.href = 'index.html';
    } catch (err) { alert(err.message); }
  }
  
  async function login(e) {
    e.preventDefault();
    const form = e.target;
    const data = { email: form.email.value, password: form.password.value };
    try {
      const res = await request(`${API}/auth/login`, { method: 'POST', body: JSON.stringify(data) });
      localStorage.setItem('token', res.token);
      window.location.href = 'index.html';
    } catch (err) { alert(err.message); }
  }