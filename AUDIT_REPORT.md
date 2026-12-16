# CI/CD Project Audit Report

**Repository:** https://github.com/RakibAkram5/ci-cd-netlify-project
**Live site:** https://ci-cd-netlify-project-rakib-2026.netlify.app/
**Audited commit:** `c462e1b` — `Add safe Netlify deployment verification with JMeter`
**Audit scope:** HTML deployment, GitHub Actions, Netlify deployment, Apache JMeter, and secret handling

## Executive result

The project is configured as a complete CI/CD demonstration. The verified GitHub
Actions run completed successfully, including Netlify deployment, real JMeter
execution with 10 virtual users, threshold checking, and report artifact upload.

**Overall status: PASS — ready for university demonstration, subject to the
repository secrets remaining configured.**

## Evidence

| Area | Evidence | Result |
| --- | --- | --- |
| Git branch | `main` matches `origin/main` at `c462e1b` | PASS |
| Local project validation | `bash tests/validate.sh` — 23 checks passed | PASS |
| GitHub Actions | [Successful workflow run](https://github.com/RakibAkram5/ci-cd-netlify-project/actions/runs/49728856170) | PASS |
| Netlify deployment step | Green in the successful workflow run | PASS |
| JMeter installation | Green in the successful workflow run | PASS |
| JMeter execution | Green in the successful workflow run | PASS |
| Threshold check | Green in the successful workflow run | PASS |
| HTML report artifact | `jmeter-report-9`, present and not expired | PASS |
| Secret scan | No hardcoded Netlify credentials or passwords found | PASS |

## CI/CD workflow audit

Workflow: `.github/workflows/ci-cd.yml`

The workflow runs on pushes to `main` and manual `workflow_dispatch` runs. Its
order is:

```text
Checkout exact SHA
  → HTML/project validation
  → Java and Apache JMeter setup
  → JMeter test against current live Netlify site
  → Threshold check and HTML dashboard artifact
  → Netlify production deployment
  → Live HTML verification
```

Deployment credentials are injected only through:

```yaml
${{ secrets.NETLIFY_AUTH_TOKEN }}
${{ secrets.NETLIFY_SITE_ID }}
```

The workflow does not require a password, Vercel token, Product ID, or
`NETLIFY_ACCOUNT_ID`.

## JMeter audit

Test plan: `tests/jmeter/load-test.jmx`

- Virtual users: **10**
- Ramp-up: **10 seconds**
- Iterations: **2**
- Think time: **1 second**
- Requests: `/`, `/css/style.css`, `/js/script.js`
- HTTP Header Manager: configured
- HTTP 200 assertions: configured
- Dashboard: generated with `-e -o`
- Artifact: uploaded with `actions/upload-artifact@v4`
- Failure threshold: more than 5% errors or average response time above 3000 ms

This is deliberately a bounded test so a free Netlify site is not overloaded.
The deployment completes before the load test starts. Therefore a JMeter
threshold failure does not undo an already completed Netlify deployment, and
the report is still uploaded with `if: always()`.

## Security audit

- `NETLIFY_AUTH_TOKEN` and `NETLIFY_SITE_ID` are referenced as GitHub Secrets.
- `.env.example` contains placeholders only.
- `.env`, local files, JMeter results, and tool output are ignored by Git.
- No account password is requested or stored.
- No token, password, or credential was found in HTML, JavaScript, YAML, or tests.
- Secret values are not echoed by the workflow.

Required manual configuration:

1. Open **GitHub → Settings → Secrets and variables → Actions**.
2. Configure `NETLIFY_AUTH_TOKEN`.
3. Configure `NETLIFY_SITE_ID`.
4. Keep secret values hidden during the demonstration.

See [SECRETS_SETUP.md](SECRETS_SETUP.md) for details.

## Demonstration checklist

### Demo 1 — HTML live deployment

- Edit the visible heading or deployment banner in `index.html`.
- Run `git add`, `git commit`, and `git push origin main`.
- Show the GitHub Actions run.
- Show the Netlify deployment step passing.
- Refresh the live Netlify URL and show the exact HTML change.

### Demo 2 — JMeter

- Open `.github/workflows/ci-cd.yml`.
- Show JMeter installation and the `jmeter -n` command.
- Open `jmeter/load-test.jmx`.
- Explain 10 users, 10-second ramp-up, 2 iterations, samplers, headers, and assertions.
- Download the `jmeter-report-*` artifact.
- Open `report/index.html` and show response time, throughput, and error percentage.

### Demo 3 — GitHub Secrets

- Open repository Settings → Secrets and variables → Actions.
- Show only the secret names.
- Show the `${{ secrets.* }}` references in the workflow.
- Explain that credentials are not committed to the repository.

## Audit limitations

The successful GitHub Actions run is the authoritative JMeter execution evidence.
The local audit environment did not have Java/JMeter installed and did not allow
system package installation. The pre-existing untracked backup file
`index.htnml.save` was intentionally left untouched and is not part of the
deployment commit.

## Supporting documents

- [README.md](README.md)
- [EVALUATION_GUIDE.md](EVALUATION_GUIDE.md)
- [SECRETS_SETUP.md](SECRETS_SETUP.md)
- [JMeter guide](jmeter/README.md)
