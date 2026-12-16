# Teacher evaluation guide

## Demo 1 — HTML change to live deployment

1. Open `index.html` and change the text inside `#main-heading` or the visible deployment banner.
2. Save, then run:

   ```bash
   git add index.html css/style.css
   git commit -m "Update deployment status display"
   git push origin main
   ```

3. Open the repository **Actions** tab. Explain that a push to `main` starts validation automatically.
4. Show the green steps: HTML validation, project tests, Netlify production deployment, and JMeter verification.
5. Open the Netlify URL and refresh. Show the exact heading/banner change live.

## Demo 2 — JMeter load testing

1. Open `.github/workflows/ci-cd.yml` and show **Install Apache JMeter**, the `jmeter -n` command, and artifact upload.
2. Open `jmeter/load-test.jmx`. Explain the Thread Group: 10 virtual users, 10-second ramp-up, 2 loops, and 1-second think time.
3. Show the HTTP Request Samplers for `/`, `/css/style.css`, and `/js/script.js`, plus the HTTP Header Manager and HTTP 200 assertions.
4. Open the completed run and download `jmeter-report-<run-number>` from **Artifacts**.
5. Open `report/index.html` and point out samples, average/min/max response time, throughput, percentiles, and error percentage. The workflow also prints a compact summary and fails if error rate exceeds 5% or average latency exceeds 3000 ms.

## Demo 3 — GitHub Secrets

1. Open **Settings → Secrets and variables → Actions**.
2. Show the names `NETLIFY_AUTH_TOKEN` and `NETLIFY_SITE_ID` without opening or copying their values.
3. Open `.github/workflows/ci-cd.yml` and show that the values are injected through `${{ secrets.NETLIFY_AUTH_TOKEN }}` and `${{ secrets.NETLIFY_SITE_ID }}`.
4. Explain that no password, token, or Product ID is stored in this repository. `NETLIFY_ACCOUNT_ID` and Vercel credentials are not needed for this project.

## Ten likely viva questions

1. **What is CI/CD?** Continuous Integration checks code automatically; Continuous Delivery/Deployment publishes approved changes automatically.
2. **What starts this pipeline?** A push to the `main` branch or a manual `workflow_dispatch` run.
3. **Why validate HTML before deployment?** It catches markup problems before they reach the live site.
4. **Why use Netlify CLI in Actions?** It lets the workflow deploy the exact checked-out files using a secure token.
5. **What is a JMeter thread?** One virtual user that sends requests according to the test plan.
6. **What does ramp-up mean?** The time JMeter takes to start all configured virtual users gradually.
7. **Why is this test only 10 users?** It demonstrates the integration without stressing a free hosting service.
8. **What does throughput measure?** The number of requests completed per second.
9. **Why use GitHub Secrets?** Credentials are kept outside source code and are masked by GitHub in logs.
10. **What happens if a test fails?** The job fails, the report is still uploaded, and the deployment result can be inspected before retrying.
