# Sample Python Web App

A minimal, browser-ready web application built with **Python** and **Flask**. This project demonstrates how to serve HTML pages from a local development server that you can open in any modern web browser.

It is intended as a starting point for learning web development with Python, prototyping small apps, or extending into a larger project.

## CI/CD Pipeline

Onboarded at `projects/imported-project/` in the enterprise Jenkins pipeline.

| Setting | Value |
|---------|-------|
| **Enabled stages** | `build`, `unit_tests`, `code_quality`, `deploy_dev` |
| **Build service** | `web` |
| **Unit tests** | Dockerfile `RUN` (build gate) + Unit Tests stage (`docker run` pytest) |
| **Code quality** | Semgrep (`p/default`) — report: `semgrep-report.json` in workspace |
| **SonarQube** | Disabled (`sonarqube.enabled: false`) |
| **Jenkins job** | http://localhost:8080/job/imported-project/ |
| **Dev URL** | http://localhost:5000 |

Disable tests for projects without a suite — set `project.tests.enabled: false` in `config/pipeline.config.yml` (see [projects/README.md](../README.md)).

```bash
# From repo root
./pipeline.sh jenkins build imported-project
```

---

## Table of Contents

- [Features](#features)
- [Tech Stack](#tech-stack)
- [Prerequisites](#prerequisites)
- [Setup (Local)](#setup-local)
- [Running Locally](#running-locally)
- [Running with Docker / Podman](#running-with-docker--podman)
- [Project Structure](#project-structure)
- [Routes & Pages](#routes--pages)
- [How It Works](#how-it-works)
- [Customization Guide](#customization-guide)
- [Testing](#testing)
- [Troubleshooting](#troubleshooting)
- [Next Steps](#next-steps)

---

## Features

- **Two pages** — a home page and an about page with shared navigation
- **Template inheritance** — reusable layout via Jinja2 base template
- **Static assets** — CSS served from a dedicated `static/` directory
- **Responsive layout** — mobile-friendly design with a dark theme
- **Debug mode** — auto-reloads when you edit source files during local development
- **Docker support** — run in a container with `docker-compose.yml` (compatible with Podman)
- **Zero configuration** — runs out of the box with a single command

---

## Tech Stack

| Layer        | Technology                          |
|--------------|-------------------------------------|
| Language     | Python 3.8+                         |
| Web framework| [Flask](https://flask.palletsprojects.com/) 3.x |
| Templating   | Jinja2 (bundled with Flask)         |
| Styling      | Plain CSS (no build step required)  |
| Styling      | Plain CSS (no build step required)  |
| Server (local) | Flask built-in development server |
| Server (container) | Gunicorn WSGI server            |
| Containers   | Docker / Podman + Compose           |

---

## Prerequisites

Choose **one** of the following ways to run the app.

### Option A — Local Python setup

- **Python 3.8 or newer** — check with:

  ```bash
  python3 --version
  ```

- **pip** — Python's package manager (usually included with Python)

### Option B — Container setup (Docker or Podman)

- **[Podman](https://podman.io/)** 4.x or newer (recommended for this project), **or** [Docker](https://www.docker.com/) Desktop
- **Podman Compose** or **Docker Compose** — `podman compose` is built into Podman 4.1+

  ```bash
  podman --version
  podman compose version
  ```

### All setups

- A modern web browser (Chrome, Firefox, Safari, Edge, etc.)

---

## Setup (Local)

Follow these steps if you want to run the app directly on your machine with Python.

### 1. Clone or navigate to the project

```bash
cd /path/to/test-project
```

### 2. Create a virtual environment (recommended)

Using a virtual environment keeps project dependencies isolated from your system Python:

```bash
python3 -m venv venv
```

Activate it:

**macOS / Linux:**
```bash
source venv/bin/activate
```

**Windows (Command Prompt):**
```cmd
venv\Scripts\activate.bat
```

**Windows (PowerShell):**
```powershell
venv\Scripts\Activate.ps1
```

You should see `(venv)` at the start of your terminal prompt when the environment is active.

### 3. Install dependencies

```bash
pip install -r requirements.txt
```

This installs Flask, Gunicorn, and their dependencies (Werkzeug, Jinja2, Click, etc.).

---

## Running Locally

With your virtual environment activated, start the development server:

```bash
python app.py
```

You should see output similar to:

```
 * Serving Flask app 'app'
 * Debug mode: on
 * Running on http://127.0.0.1:5000
Press CTRL+C to quit
```

Open your browser and visit:

**http://localhost:5000**

To stop the server, press `Ctrl+C` in the terminal.

### Alternative: Flask CLI

You can also run the app using Flask's command-line interface:

```bash
export FLASK_APP=app.py    # macOS/Linux
set FLASK_APP=app.py       # Windows
flask run --debug --port 5000
```

### Environment variables (local)

| Variable      | Default     | Description                          |
|---------------|-------------|--------------------------------------|
| `FLASK_DEBUG` | `true`      | Enable auto-reload and debug mode    |
| `FLASK_HOST`  | `127.0.0.1` | Host to bind the dev server to       |
| `FLASK_PORT`  | `5000`      | Port for the dev server              |

Example — expose the dev server on all interfaces:

```bash
FLASK_HOST=0.0.0.0 python app.py
```

---

## Running with Docker / Podman

The project includes a `Dockerfile` and `docker-compose.yml` so you can run the app in a container without installing Python dependencies on your host machine.

The container runs the app with **Gunicorn** (production-style WSGI server) on port **5000**.

### Prerequisites

- Podman or Docker installed and running
- On macOS with Podman, ensure the Podman machine is started:

  ```bash
  podman machine start
  ```

### Quick start with Podman (recommended)

From the project root:

```bash
# Build the image and start the container in the background
podman compose up --build -d

# Check that the container is running
podman compose ps

# View logs
podman compose logs -f
```

Open **http://localhost:5000** in your browser.

Stop and remove the container:

```bash
podman compose down
```

### Quick start with Docker

The same `docker-compose.yml` works with Docker:

```bash
docker compose up --build -d
docker compose ps
docker compose logs -f
```

Open **http://localhost:5000**, then stop with:

```bash
docker compose down
```

### What gets built

The `Dockerfile`:

1. Uses `python:3.12-slim` as the base image
2. Installs dependencies from `requirements.txt`
3. Copies `app.py`, `static/`, and `templates/`
4. Starts Gunicorn: `gunicorn --bind 0.0.0.0:5000 --workers 2 app:app`

The `docker-compose.yml` maps host port `5000` to the container:

```yaml
services:
  web:
    build: .
    ports:
      - "5000:5000"
    restart: unless-stopped
```

### Useful Podman commands

| Command | Description |
|---------|-------------|
| `podman compose up --build` | Build and start (foreground) |
| `podman compose up --build -d` | Build and start (background) |
| `podman compose ps` | List running services |
| `podman compose logs -f web` | Stream container logs |
| `podman compose down` | Stop and remove containers |
| `podman compose down --rmi local` | Also remove the built image |

### Rebuild after code changes

Containers do not auto-reload. After editing code, rebuild and restart:

```bash
podman compose up --build -d
```

---

## Project Structure

```
test-project/
├── app.py                  # Main Flask application — defines routes
├── requirements.txt        # Python package dependencies
├── Dockerfile              # Container image definition
├── docker-compose.yml      # Compose service (Docker / Podman compatible)
├── .dockerignore           # Files excluded from the image build
├── README.md               # This file
├── venv/                   # Virtual environment (created locally, not committed)
├── static/
│   └── style.css           # Global stylesheet (colors, layout, components)
└── templates/
    ├── base.html           # Shared layout (nav, footer, CSS link)
    ├── index.html          # Home page content
    └── about.html          # About page content
```

### File Descriptions

| File | Purpose |
|------|---------|
| `app.py` | Creates the Flask app, registers URL routes, and starts the dev server |
| `requirements.txt` | Lists the minimum Python packages needed to run the project |
| `Dockerfile` | Builds a container image with Gunicorn serving the Flask app |
| `docker-compose.yml` | Defines the `web` service, port mapping, and build context |
| `.dockerignore` | Excludes `venv/`, caches, and other unneeded files from the image |
| `templates/base.html` | Master HTML layout with navigation and footer blocks |
| `templates/index.html` | Home page — hero section and feature cards |
| `templates/about.html` | About page — project overview and file listing |
| `static/style.css` | All visual styling: dark theme, cards, buttons, typography |

---

## Routes & Pages

| URL | Route Handler | Template | Description |
|-----|---------------|----------|-------------|
| `/` | `home()` | `index.html` | Landing page with welcome message and feature cards |
| `/about` | `about()` | `about.html` | Project documentation and structure overview |
| `/static/style.css` | *(auto-served)* | — | CSS stylesheet loaded by all pages |

Any other URL returns a **404 Not Found** page.

---

## How It Works

### Request flow

```
Browser request  →  Flask (app.py)  →  Jinja2 template  →  HTML response
                         ↓
                   static/style.css  →  CSS response
```

1. The browser sends an HTTP request to a URL (e.g. `http://localhost:5000/`).
2. Flask matches the URL to a route defined in `app.py`.
3. The route handler calls `render_template()`, which renders a Jinja2 HTML template.
4. Child templates (`index.html`, `about.html`) extend `base.html` and fill in content blocks.
5. Flask returns the rendered HTML to the browser.
6. The browser fetches `style.css` from `/static/` and applies the styles.

### Template inheritance

`base.html` defines the shared shell:

```html
{% block title %}Sample App{% endblock %}
{% block content %}{% endblock %}
```

Child templates extend it and override those blocks:

```html
{% extends "base.html" %}
{% block title %}Home — Sample App{% endblock %}
{% block content %}
  <!-- page-specific HTML here -->
{% endblock %}
```

This keeps navigation, footer, and CSS links defined in one place.

### Static files

Files in the `static/` folder are served automatically by Flask at `/static/<filename>`. Templates reference them with:

```html
<link rel="stylesheet" href="{{ url_for('static', filename='style.css') }}">
```

---

## Customization Guide

### Add a new page

**1. Create a route in `app.py`:**

```python
@app.route("/contact")
def contact():
    return render_template("contact.html")
```

**2. Create `templates/contact.html`:**

```html
{% extends "base.html" %}

{% block title %}Contact — Sample App{% endblock %}

{% block content %}
<section class="page">
  <h1>Contact</h1>
  <p>Get in touch with us.</p>
</section>
{% endblock %}
```

**3. Add a nav link in `templates/base.html`:**

```html
<a href="/contact">Contact</a>
```

The server will auto-reload in debug mode — refresh your browser to see the new page.

### Change the port

Edit the last line of `app.py`:

```python
app.run(debug=True, port=8080)
```

Then visit `http://localhost:8080`.

### Update styles

Edit `static/style.css`. Key CSS variables and classes:

| Class | Used for |
|-------|----------|
| `.hero` | Main heading section on the home page |
| `.cards` / `.card` | Three-column feature card grid |
| `.btn` | Primary call-to-action buttons |
| `.page` | Standard content page layout (used on About) |

### Add a dependency

```bash
pip install <package-name>
pip freeze > requirements.txt
```

---

## Testing

### Manual testing

With the server running (locally or via Podman/Docker), verify each page in your browser:

- **http://localhost:5000/** — home page loads with three cards
- **http://localhost:5000/about** — about page loads with project structure list
- Navigation links work in both directions

### Test with Podman

Start the containerized app, then run smoke tests:

```bash
# Start the app in a container
podman compose up --build -d

# Wait a few seconds for Gunicorn to start, then test endpoints
curl -s -o /dev/null -w "GET /         -> %{http_code}\n" http://localhost:5000/
curl -s -o /dev/null -w "GET /about    -> %{http_code}\n" http://localhost:5000/about
curl -s -o /dev/null -w "GET /static   -> %{http_code}\n" http://localhost:5000/static/style.css
curl -s -o /dev/null -w "GET /missing -> %{http_code}\n" http://localhost:5000/nonexistent

# Tear down when done
podman compose down
```

Expected status codes: `200`, `200`, `200`, `404`.

### Automated smoke test (local or container)

Run this script to check HTTP status codes and key content:

```bash
python - <<'EOF'
import urllib.request
import urllib.error

tests = [
    ("GET /",         "http://localhost:5000/",               200, "Welcome to your Python web app"),
    ("GET /about",    "http://localhost:5000/about",          200, "About this project"),
    ("GET /static",   "http://localhost:5000/static/style.css", 200, "background: #0f172a"),
    ("GET /missing",  "http://localhost:5000/nonexistent",    404, None),
]

for name, url, expected_status, expected_text in tests:
    try:
        with urllib.request.urlopen(url) as resp:
            status, body = resp.status, resp.read().decode()
    except urllib.error.HTTPError as e:
        status, body = e.code, e.read().decode()

    ok = status == expected_status and (expected_text is None or expected_text in body)
    print(f"{'PASS' if ok else 'FAIL'}  {name} -> {status}")
EOF
```

Expected output:

```
PASS  GET / -> 200
PASS  GET /about -> 200
PASS  GET /static -> 200
PASS  GET /missing -> 404
```

### Using curl

```bash
curl -s -o /dev/null -w "%{http_code}\n" http://localhost:5000/        # 200
curl -s -o /dev/null -w "%{http_code}\n" http://localhost:5000/about   # 200
curl -s -o /dev/null -w "%{http_code}\n" http://localhost:5000/badurl  # 404
```

---

## Troubleshooting

### `ModuleNotFoundError: No module named 'flask'`

The virtual environment is not activated or dependencies are not installed:

```bash
source venv/bin/activate
pip install -r requirements.txt
```

### `Address already in use` (port 5000)

Another process is using port 5000. Either stop that process or change the port in `app.py`:

```python
app.run(debug=True, port=5001)
```

On macOS, AirPlay Receiver sometimes occupies port 5000. Disable it in **System Settings → General → AirDrop & Handoff → AirPlay Receiver**, or use a different port.

### Page loads without styles

Check that `static/style.css` exists and the server is running. Open `http://localhost:5000/static/style.css` directly — you should see the CSS content.

### Changes not appearing

- Make sure debug mode is on (`debug=True` in `app.py`).
- Hard-refresh the browser: `Ctrl+Shift+R` (Windows/Linux) or `Cmd+Shift+R` (macOS).
- Check the terminal for errors after saving a file.

### `python: command not found`

Use `python3` instead of `python`:

```bash
python3 app.py
```

### Podman: `could not find a matching machine`

Start the Podman virtual machine (macOS/Windows):

```bash
podman machine start
```

### Podman/Docker: port 5000 already in use

Stop any local Flask server or other container using port 5000:

```bash
# Stop local dev server with Ctrl+C, or find the process:
lsof -i :5000

# Stop Podman compose services
podman compose down
```

Alternatively, change the host port in `docker-compose.yml`:

```yaml
ports:
  - "5001:5000"
```

Then visit `http://localhost:5001`.

### Container builds but page won't load

Check container logs:

```bash
podman compose logs web
```

Ensure the container is running:

```bash
podman compose ps
```

---

## Next Steps

Once you're comfortable with this project, consider extending it with:

- **Forms** — accept user input with `request.form` and POST routes
- **API endpoints** — return JSON with `jsonify()` for a frontend or mobile app
- **Database** — add SQLite or PostgreSQL with Flask-SQLAlchemy
- **Authentication** — user login with Flask-Login
- **Production deployment** — serve with Gunicorn behind Nginx or deploy to Render, Railway, or Fly.io
- **Testing framework** — write unit tests with `pytest` and Flask's test client

---

## License

This is a sample project provided for educational purposes. Use and modify it freely.
