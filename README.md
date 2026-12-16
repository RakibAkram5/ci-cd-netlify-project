# CI/CD Netlify Project

**Live Website:** https://ci-cd-netlify-project-rakib-2026.netlify.app

A professional static website deployed through an automated CI/CD pipeline using **GitHub Actions** and **Netlify**, with a safe Apache JMeter smoke/load test.

This project is built to demonstrate the full DevOps flow: code change → push to GitHub → automatic validation → automatic deployment → live site updated.

---

## Live Links

- **GitHub Repository:** https://github.com/RakibAkram5/ci-cd-netlify-project
- **Live Website (Netlify):** https://ci-cd-netlify-project-rakib-2026.netlify.app

- **GitHub Actions (latest successful run):** https://github.com/RakibAkram5/ci-cd-netlify-project/actions/runs/49468778196

> Both links were verified after a successful deployment. The live-change demo (heading changed to lowercase) was pushed and confirmed live.

---

## Project Overview

The website is a responsive single-page site (HTML/CSS/JS) with a clear version indicator and an easily editable heading. The key demo is:

1. Edit `index.html` (for example change the `<h1>` text).
2. Commit and push to `main`.
3. GitHub Actions automatically validates and deploys.
4. Netlify serves the updated site — no manual deployment.

---

## Technologies Used

- **HTML5 / CSS3 / JavaScript** — static frontend
- **Git & GitHub** — version control and repository hosting
- **GitHub Actions** — CI/CD automation
- **Netlify** — hosting/CDN and production deployment target
- **Netlify CLI** — deployment from the CI pipeline
- **html-validate (npm)** — HTML validation in CI
- **Apache JMeter** — load/performance testing

---

## Project Structure

```text
ci-cd-netlify-project/
├── index.html                  # Main website page (editable heading + version indicator)
├── css/
│   └── style.css               # Responsive styles
├── js/
│   └── script.js               # Small UI behavior (mobile nav, date)
├── .github/
│   └── workflows/
│       └── ci-cd.yml           # GitHub Actions CI/CD pipeline
├── tests/
│   └── validate.sh             # Project validation checks (used locally & in CI)
├── jmeter/
│   ├── load-test.jmx           # Legacy/local JMeter plan
│   └── README.md               # How to run JMeter and read results
├── tests/
│   └── jmeter/load-test.jmx    # CI JMeter plan: homepage, CSS, and JS requests
├── .env.example                # Documents that deployment secrets are external
├── SECRETS_SETUP.md             # Secure GitHub secret configuration
├── EVALUATION_GUIDE.md         # Teacher demonstration script and viva answers
├── .gitignore
└── README.md
```

---

## CI/CD Architecture

```text
Developer edits index.html
        |
        v
 git commit + git push (main)
        |
        v
 GitHub Actions workflow triggers
        |
        +--> Checkout code
        +--> Setup Node.js
        +--> Install html-validate
        +--> Validate HTML
        +--> Run tests (bash tests/validate.sh)
        +--> Install Netlify CLI
        +--> Deploy to Netlify (production) using secrets
        +--> Run 10-user / 2-iteration JMeter test
        +--> Generate and upload HTML dashboard artifact
        |
        v
 Netlify serves updated live website
```

### What the pipeline does

- **Triggers:** on every push to `main` (and when relevant files change), plus manual `workflow_dispatch`.
- **Validates:** runs `html-validate` on `index.html` and runs `tests/validate.sh`.
- **Deploys:** deploys the site folder to Netlify using Netlify CLI **only if validation passes**.
- **Fails safely:** if validation or deployment fails, the workflow fails and the bad version is not deployed.
- **Load tests safely:** before production deployment, JMeter uses 10 users, a 10-second ramp-up, 2 iterations, and a 1-second pacing delay against the current live site. It checks HTTP 200 responses, reports average response time/throughput/error rate, and fails above 5% errors or 3 seconds average response time.

Workflow file: `.github/workflows/ci-cd.yml`. The workflow runs JMeter against
the current live site before production deployment; a failed mandatory test
prevents the deploy. Pull requests run validation and JMeter but do not deploy.

---

## GitHub Secrets Configuration

The workflow uses GitHub Actions secrets (never hardcoded):

| Secret Name | Purpose | Required |
|---|---|:---:|
| `NETLIFY_AUTH_TOKEN` | Netlify personal access token used by Netlify CLI to authenticate deployment | Yes |
| `NETLIFY_SITE_ID` | The Netlify site API/site ID identifying which site to deploy to | Yes |
| `PROJECT_ID` | Project identifier (only if your own deployment setup needs it) | No |

### About `PROJECT_ID`

This project deploys a static site to Netlify using **Netlify CLI** (`netlify deploy --site ... --auth ...`). Netlify identifies the target site with `NETLIFY_SITE_ID` and authenticates with `NETLIFY_AUTH_TOKEN`. **A separate `PROJECT_ID` is not required** for this setup, so we do not invent or store one. If you later switch to a platform that needs a project ID, add it as a secret the same way.

### How to add secrets (GitHub UI)

1. Open your repository on GitHub.
2. Go to **Settings** → **Secrets and variables** → **Actions**.
3. Click **New repository secret**.
4. Add `NETLIFY_AUTH_TOKEN` and paste your Netlify personal access token.
5. Add `NETLIFY_SITE_ID` and paste your Netlify site ID.
6. Save each secret.

The workflow references them securely like this:

```yaml
env:
  NETLIFY_AUTH_TOKEN: ${{ secrets.NETLIFY_AUTH_TOKEN }}
  NETLIFY_SITE_ID: ${{ secrets.NETLIFY_SITE_ID }}
```

### How to get the Netlify values (official CLI flow)

> Never share your token in chat or commit it to git.

1. Install Node.js and Netlify CLI (or use `npx netlify-cli`).
2. Log in (opens official browser auth flow):
   ```bash
   netlify login
   ```
3. Create/link a site and get the Site ID:
   ```bash
   netlify sites:create --name ci-cd-netlify-project-<your-unique-suffix>
   # or link an existing site
   netlify link
   netlify status
   ```
4. Create a personal access token in Netlify UI: **User settings → Applications → Personal access tokens** (copy it once, store as a GitHub secret).

---

## Local Setup & Run (Ubuntu)

### 1) Clone the repo

```bash
git clone https://github.com/RakibAkram5/ci-cd-netlify-project.git
cd ci-cd-netlify-project
```

### 2) Run locally (simple static server)

```bash
python3 -m http.server 8000
```

Open: http://localhost:8000

### 3) Run validation tests

```bash
bash tests/validate.sh
```

Expected: all tests pass.

---

## Deployment Instructions (Netlify + GitHub Actions)

### Option A — Automatic via GitHub Actions (recommended for this project)

1. Create a Netlify site (CLI or Netlify UI) and note the **Site ID**.
2. Create a Netlify **Personal Access Token**.
3. Add `NETLIFY_AUTH_TOKEN` and `NETLIFY_SITE_ID` to GitHub repo secrets (see above).
4. Push to `main`. The workflow deploys automatically.
5. Check the Actions tab for a green run and confirm the live Netlify URL.

### Option B — Manual Netlify CLI deploy (for first-time setup)

```bash
# login (official browser flow)
netlify login

# create a site (pick a unique name)
netlify sites:create --name ci-cd-netlify-project-rakib

# deploy production
netlify deploy --dir=. --prod
```

---

## The HTML Live Change Evaluation (Key Demo)

This is the main test: **change HTML → push → GitHub Actions runs → Netlify updates automatically**.

### Example

Initial:

```html
<h1 id="main-heading">Welcome To My Website</h1>
```

Change to:

```html
<h1 id="main-heading">welcome to my website</h1>
```

### Commands

```bash
# edit index.html (change the h1 text)
git add index.html
git commit -m "Update heading text for CI/CD demo"
git push origin main
```

### What to verify

1. GitHub → **Actions** tab: workflow starts automatically.
2. Workflow steps pass (HTML validation, tests, deploy).
3. Open the Netlify live URL and confirm the heading shows the new text.
4. The previous version is replaced by the new version.

No manual deployment is needed.

## Evaluation preparation

Use [EVALUATION_GUIDE.md](EVALUATION_GUIDE.md) for the three live demonstrations:
HTML change and deployment, JMeter execution/reporting, and GitHub Secrets. The
workflow artifact is named `jmeter-report-<run-number>` and contains both the
JTL results and the generated dashboard `report/index.html`.

---

## JMeter Load Testing

See **[`jmeter/README.md`](jmeter/README.md)** for full instructions.

Quick summary:

- Test plan: `tests/jmeter/load-test.jmx`
- CI uses **10 virtual users**, a 10-second ramp-up, and 2 iterations so the free Netlify site is not overloaded
- The plan is property-driven, so a larger authorized test can be run manually only after the smoke test is stable
- Produces CSV/JTL results and an HTML dashboard report

Example (same bounded configuration used by CI):

```bash
mkdir -p jmeter/results
/opt/jmeter/bin/jmeter -n \
  -t tests/jmeter/load-test.jmx \
  -l jmeter/results/results.jtl \
  -e -o jmeter/results/report \
  -Jprotocol=https -Jhost=ci-cd-netlify-project-rakib-2026.netlify.app \
  -Jport=443 -Jusers=10 -Jrampup=10 -Jloops=2 -Jthinktime=1000
```

> Only load-test your own deployed site. Start small and ramp up.

---

## Common Errors & Fixes

- **`NETLIFY_AUTH_TOKEN secret is not set` in Actions:** Add the secret in GitHub Settings → Secrets and variables → Actions.
- **Netlify deploy fails with 401/403:** Token is missing/invalid or lacks permissions. Create a new personal access token and update the secret.
- **Wrong site deployed:** `NETLIFY_SITE_ID` is incorrect. Copy the correct Site ID from `netlify status` or Netlify site settings.
- **Workflow didn't trigger:** Make sure you pushed to `main` and changed a watched path (html/css/js/workflow/tests). You can also run manually via `workflow_dispatch`.
- **HTML validation fails:** Run `npx html-validate index.html` locally, fix the reported issue, commit, push.
- **JMeter `Connection refused` / errors:** Check the host is correct (no `https://` prefix in `-Jhost`), and ensure the site is live.
- **JMeter shows 429/503:** You're hitting rate limits; lower users, increase ramp-up and think time.

---

## Security Notes

- No passwords or API tokens are stored in this repository.
- `.env` and `.netlify/` are ignored by git.
- GitHub Actions uses `${{ secrets.* }}` for sensitive values.
- Use the official Netlify browser/CLI login flow to authenticate.

---

## Author / Course Context

Created as a DevOps/CI-CD practical project demonstrating automated deployment and load testing.
