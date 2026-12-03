let allRestaurants = [];

function escapeHtml(value) {
  if (value === null || value === undefined) return "";
  return String(value)
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;");
}

async function initApp() {
  try {
    const response = await fetch("restaurants-data.json");
    if (!response.ok) throw new Error("Erreur HTTP " + response.status);
    allRestaurants = await response.json();

    document.getElementById("total-count").textContent = allRestaurants.length;

    const boroughs = [...new Set(allRestaurants.map(r => r.borough).filter(Boolean))].sort();
    const cuisines = [...new Set(allRestaurants.map(r => r.cuisine).filter(Boolean))].sort();

    document.getElementById("borough-count").textContent = boroughs.length;
    document.getElementById("cuisine-count").textContent = cuisines.length;

    const boroughSelect = document.getElementById("borough-filter");
    boroughs.forEach(b => {
      const opt = document.createElement("option");
      opt.value = b;
      opt.textContent = b;
      boroughSelect.appendChild(opt);
    });

    const cuisineSelect = document.getElementById("cuisine-filter");
    cuisines.forEach(c => {
      const opt = document.createElement("option");
      opt.value = c;
      opt.textContent = c;
      cuisineSelect.appendChild(opt);
    });

    renderTable();
  } catch (err) {
    document.getElementById("table-body").innerHTML =
      `<tr><td colspan="5">Impossible de charger les données : ${escapeHtml(err.message)}</td></tr>`;
  }
}

function renderTable() {
  const search = document.getElementById("search-input").value.trim().toLowerCase();
  const borough = document.getElementById("borough-filter").value;
  const cuisine = document.getElementById("cuisine-filter").value;

  const filtered = allRestaurants.filter(r => {
    const matchName = !search || (r.name && r.name.toLowerCase().includes(search));
    const matchBorough = !borough || r.borough === borough;
    const matchCuisine = !cuisine || r.cuisine === cuisine;
    return matchName && matchBorough && matchCuisine;
  });

  document.getElementById("filtered-count").textContent = filtered.length;

  const slice = filtered.slice(0, 100);
  const tbody = document.getElementById("table-body");

  if (slice.length === 0) {
    tbody.innerHTML = `<tr><td colspan="5">Aucun restaurant ne correspond aux critères.</td></tr>`;
    return;
  }

  tbody.innerHTML = slice.map(r => {
    const addr = r.address
      ? `${escapeHtml(r.address.building || "")} ${escapeHtml(r.address.street || "")}, ${escapeHtml(r.address.zipcode || "")}`.trim()
      : "N/A";
    return `
      <tr>
        <td><strong>${escapeHtml(r.name || "Sans nom")}</strong></td>
        <td><span class="tag">${escapeHtml(r.borough || "N/A")}</span></td>
        <td>${escapeHtml(r.cuisine || "N/A")}</td>
        <td>${addr}</td>
        <td>${escapeHtml(r.restaurant_id || "")}</td>
      </tr>
    `;
  }).join("");

  document.getElementById("limit-note").textContent =
    filtered.length > 100
      ? `Affichage des 100 premiers résultats sur ${filtered.length} correspondants.`
      : `Affichage de ${filtered.length} résultat(s).`;
}

document.getElementById("search-input").addEventListener("input", renderTable);
document.getElementById("borough-filter").addEventListener("change", renderTable);
document.getElementById("cuisine-filter").addEventListener("change", renderTable);

initApp();