const loginView = document.getElementById("loginView");
const dashboardView = document.getElementById("dashboardView");
const loginForm = document.getElementById("loginForm");
const loginMessage = document.getElementById("loginMessage");
const dashboardMessage = document.getElementById("dashboardMessage");
const filesContainer = document.getElementById("filesContainer");

const API_BASE = "/api";

function getToken() {
  return localStorage.getItem("portal_token");
}

function setMessage(element, text, success = false) {
  element.textContent = text;
  element.classList.toggle("success", success);
}

async function apiRequest(path, options = {}) {
  const token = getToken();
  const headers = {
    "Content-Type": "application/json",
    ...(options.headers || {})
  };

  if (token) {
    headers.Authorization = `Bearer ${token}`;
  }

  const response = await fetch(`${API_BASE}${path}`, {
    ...options,
    headers
  });

  const data = await response.json().catch(() => ({}));

  if (!response.ok) {
    throw new Error(data.message || "Request failed");
  }

  return data;
}

async function loadDashboard() {
  try {
    const [profileData, filesData] = await Promise.all([
      apiRequest("/profile"),
      apiRequest("/files")
    ]);

    document.getElementById("welcomeText").textContent =
      `Welcome, ${profileData.user.name}`;
    document.getElementById("userName").textContent = profileData.user.name;
    document.getElementById("userEmail").textContent = profileData.user.email;
    document.getElementById("userRole").textContent = profileData.user.role;

    renderFiles(filesData.files);
    loginView.classList.add("hidden");
    dashboardView.classList.remove("hidden");
    setMessage(dashboardMessage, "Data loaded from MongoDB.", true);
  } catch (error) {
    localStorage.removeItem("portal_token");
    loginView.classList.remove("hidden");
    dashboardView.classList.add("hidden");
    setMessage(loginMessage, error.message);
  }
}

function renderFiles(files) {
  if (!files.length) {
    filesContainer.innerHTML = "<p>No files found in the database.</p>";
    return;
  }

  filesContainer.innerHTML = files.map(file => `
    <article class="file-row">
      <div>
        <h4>${escapeHtml(file.file_name)}</h4>
        <div class="file-meta">
          <span>Size: ${escapeHtml(file.file_size)}</span>
          <span>Uploaded: ${escapeHtml(file.uploaded_at)}</span>
          <span>Status: ${escapeHtml(file.status)}</span>
        </div>
      </div>
      <span class="file-type">${escapeHtml(file.file_type)}</span>
    </article>
  `).join("");
}

function escapeHtml(value) {
  return String(value)
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;")
    .replaceAll("'", "&#039;");
}

loginForm.addEventListener("submit", async event => {
  event.preventDefault();
  setMessage(loginMessage, "Signing in...");

  const email = document.getElementById("email").value.trim();
  const password = document.getElementById("password").value;

  try {
    const data = await apiRequest("/login", {
      method: "POST",
      body: JSON.stringify({ email, password })
    });

    localStorage.setItem("portal_token", data.token);
    setMessage(loginMessage, "Login successful.", true);
    await loadDashboard();
  } catch (error) {
    setMessage(loginMessage, error.message);
  }
});

document.getElementById("logoutButton").addEventListener("click", () => {
  localStorage.removeItem("portal_token");
  dashboardView.classList.add("hidden");
  loginView.classList.remove("hidden");
  setMessage(loginMessage, "You have been logged out.", true);
});

document.getElementById("refreshButton").addEventListener("click", loadDashboard);

if (getToken()) {
  loadDashboard();
}


const signupForm = document.getElementById("signupForm");
const signupMessage = document.getElementById("signupMessage");

document.getElementById("showSignup").onclick = () => {
  loginForm.classList.add("hidden");
  signupForm.classList.remove("hidden");
};

document.getElementById("showLogin").onclick = () => {
  signupForm.classList.add("hidden");
  loginForm.classList.remove("hidden");
};

signupForm?.addEventListener("submit", async (event) => {
  event.preventDefault();

  try {
    const response = await fetch("/api/signup", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        name: document.getElementById("signupName").value,
        email: document.getElementById("signupEmail").value,
        password: document.getElementById("signupPassword").value
      })
    });

    const data = await response.json();

    if (!response.ok) {
      throw new Error(data.message || "Signup failed");
    }

    signupMessage.textContent = "Account created successfully. Please sign in.";
    signupMessage.classList.add("success");

    signupForm.classList.add("hidden");
    loginForm.classList.remove("hidden");
  } catch (err) {
    signupMessage.textContent = err.message;
  }
});


const gcpServices = [
  { name: "Compute Engine", category: "Compute", icon: "🖥️", description: "Create and manage virtual machines on Google Cloud." },
  { name: "Google Kubernetes Engine", category: "Containers", icon: "☸️", description: "Run containerized applications using managed Kubernetes." },
  { name: "Cloud Run", category: "Serverless", icon: "🚀", description: "Deploy containers without managing servers." },
  { name: "App Engine", category: "Serverless", icon: "⚙️", description: "Build and host scalable web applications." },
  { name: "Cloud Functions", category: "Serverless", icon: "λ", description: "Run event-driven functions in a managed environment." },
  { name: "Cloud Storage", category: "Storage", icon: "🪣", description: "Store objects, backups, media, and static website files." },
  { name: "Persistent Disk", category: "Storage", icon: "💽", description: "Block storage for Compute Engine virtual machines." },
  { name: "Filestore", category: "Storage", icon: "📁", description: "Managed NFS file storage for applications." },
  { name: "Cloud SQL", category: "Database", icon: "🗄️", description: "Managed MySQL, PostgreSQL, and SQL Server databases." },
  { name: "Firestore", category: "Database", icon: "🔥", description: "Scalable NoSQL document database for applications." },
  { name: "Bigtable", category: "Database", icon: "📊", description: "Wide-column database for high-throughput workloads." },
  { name: "Spanner", category: "Database", icon: "🌐", description: "Globally distributed relational database." },
  { name: "VPC Network", category: "Networking", icon: "🔗", description: "Create isolated cloud networks, subnets, routes, and firewall rules." },
  { name: "Cloud Load Balancing", category: "Networking", icon: "⚖️", description: "Distribute traffic across applications and regions." },
  { name: "Cloud DNS", category: "Networking", icon: "🌍", description: "Managed authoritative DNS service." },
  { name: "Cloud NAT", category: "Networking", icon: "↗️", description: "Provide internet access to private virtual machines." },
  { name: "Cloud CDN", category: "Networking", icon: "⚡", description: "Cache application content close to users." },
  { name: "IAM", category: "Security", icon: "🔐", description: "Control identities, roles, permissions, and resource access." },
  { name: "Secret Manager", category: "Security", icon: "🗝️", description: "Securely store API keys, passwords, and certificates." },
  { name: "Cloud KMS", category: "Security", icon: "🔒", description: "Create and manage encryption keys." },
  { name: "Cloud Armor", category: "Security", icon: "🛡️", description: "Protect applications from web attacks and DDoS." },
  { name: "Artifact Registry", category: "DevOps", icon: "📦", description: "Store Docker images and software packages." },
  { name: "Cloud Build", category: "DevOps", icon: "🏗️", description: "Build, test, and deploy applications using CI/CD pipelines." },
  { name: "Cloud Deploy", category: "DevOps", icon: "🚚", description: "Automate application delivery to GKE and Cloud Run." },
  { name: "Cloud Monitoring", category: "Operations", icon: "📈", description: "Monitor infrastructure, dashboards, metrics, and uptime." },
  { name: "Cloud Logging", category: "Operations", icon: "🧾", description: "Collect, search, and analyze application and system logs." },
  { name: "Cloud Trace", category: "Operations", icon: "🔍", description: "Analyze application latency and request traces." },
  { name: "Pub/Sub", category: "Messaging", icon: "📨", description: "Asynchronous messaging for event-driven applications." },
  { name: "Dataflow", category: "Analytics", icon: "🌊", description: "Process batch and streaming data pipelines." },
  { name: "BigQuery", category: "Analytics", icon: "🔎", description: "Serverless data warehouse for large-scale analytics." },
  { name: "Dataproc", category: "Analytics", icon: "🐘", description: "Managed Spark and Hadoop clusters." },
  { name: "Vertex AI", category: "AI/ML", icon: "🤖", description: "Build, train, and deploy machine learning models." }
];

function renderServices(searchTerm = "") {
  const container = document.getElementById("servicesContainer");
  if (!container) return;

  const term = searchTerm.trim().toLowerCase();
  const filtered = gcpServices.filter(service =>
    service.name.toLowerCase().includes(term) ||
    service.category.toLowerCase().includes(term) ||
    service.description.toLowerCase().includes(term)
  );

  if (!filtered.length) {
    container.innerHTML = '<div class="empty-state">No GCP service found.</div>';
    return;
  }

  container.innerHTML = filtered.map(service => `
    <article class="service-card">
      <div class="service-top">
        <div class="service-icon">${service.icon}</div>
        <span class="service-category">${escapeHtml(service.category)}</span>
      </div>
      <h4>${escapeHtml(service.name)}</h4>
      <p>${escapeHtml(service.description)}</p>
    </article>
  `).join("");
}

document.addEventListener("DOMContentLoaded", () => {
  renderServices();
  const searchInput = document.getElementById("serviceSearch");
  searchInput?.addEventListener("input", event => {
    renderServices(event.target.value);
  });
});
