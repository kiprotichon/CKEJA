async function loadProperties(filters = {}) {
    const params = new URLSearchParams(filters);
    const data = await request(`${API}/properties?${params}`);
    const container = document.getElementById('properties');
    container.innerHTML = data.map(p => `
      <div class="card" onclick="viewProperty(${p.id})">
        ${p.image ? `<img src="${p.image}" alt="${p.title}">` : ''}
        <div class="card-body">
          <div class="card-title">${p.title}</div>
          <div class="card-price">$${Number(p.price).toLocaleString()}</div>
          <div>${p.city} • ${p.bedrooms} bed • ${p.bathrooms} bath • ${p.area} m²</div>
        </div>
      </div>
    `).join('');
  }
  
  function viewProperty(id) {
    window.location.href = `property.html?id=${id}`;
  }
  
  async function loadProperty() {
    const id = new URLSearchParams(window.location.search).get('id');
    const p = await request(`${API}/properties/${id}`);
    document.getElementById('property-detail').innerHTML = `
      ${p.image ? `<img src="${p.image}" style="width:100%;max-height:400px;object-fit:cover;border-radius:8px;">` : ''}
      <h1>${p.title}</h1>
      <p style="font-size:1.5rem;color:#16a34a;font-weight:bold;">$${Number(p.price).toLocaleString()}</p>
      <p>${p.address}, ${p.city}</p>
      <p><strong>${p.bedrooms} bed</strong> • <strong>${p.bathrooms} bath</strong> • <strong>${p.area} m²</strong></p>
      <p>${p.description || 'No description.'}</p>
    `;
  }
  
  async function addProperty(e) {
    e.preventDefault();
    const form = e.target;
    const data = new FormData(form);
    await request(`${API}/properties`, { method: 'POST', body: data });
    window.location.href = 'index.html';
  }
  
  function setupFilters() {
    const form = document.getElementById('filter-form');
    form.addEventListener('submit', e => {
      e.preventDefault();
      const filters = {
        city: form.city.value,
        minPrice: form.minPrice.value,
        maxPrice: form.maxPrice.value,
        bedrooms: form.bedrooms.value
      };
      loadProperties(filters);
    });
  }