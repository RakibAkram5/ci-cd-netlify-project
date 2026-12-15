# JMeter Load Testing (Apache JMeter)

This folder contains a JMeter test plan to load-test the deployed Netlify website.

## Files

- `load-test.jmx` — JMeter test plan (10,000-user, property-driven)
- `README.md` — this guide
- `results/` — (generated) CSV/JTL results and HTML dashboard (not committed)

## What the test measures

- Average response time
- Minimum / Maximum response time
- Throughput (requests/second)
- Error percentage
- 90th and 95th percentile response times (in the HTML dashboard / statistics)
- HTTP response code validation (expects 200)

## Important: 10,000 users vs 10,000 requests

- **10,000 concurrent users (threads)** = 10,000 virtual users active during the test window (with ramp-up). This is what the project requires.
- **10,000 total requests** = total number of HTTP requests sent overall (could be 10 users sending 1000 requests each). This is different.

This plan uses a **Thread Group** with configurable users. For the full requirement, run with `-Jusers=10000`.

## Safety / responsible testing

- **Only test your own deployed website** (the Netlify URL for this project).
- Use a **staged ramp-up**. Do NOT start 10,000 users at once.
- Start with a small smoke test, then increase.
- Stop the test if you see high error rates, timeouts, or rate-limiting (HTTP 429/503).
- Netlify/free tiers may rate-limit or throttle aggressive traffic. A staged test is the correct approach.

## Prerequisites (Ubuntu)

Install Java (JMeter needs Java 8+):

```bash
sudo apt update
sudo apt install -y openjdk-17-jre-headless
java -version
```

Download and extract Apache JMeter:

```bash
cd /tmp
wget https://archive.apache.org/dist/jmeter/binaries/apache-jmeter-5.6.3.tgz
tar -xzf apache-jmeter-5.6.3.tgz
sudo mv apache-jmeter-5.6.3 /opt/jmeter
/opt/jmeter/bin/jmeter --version
```

(Optional) add to PATH:

```bash
echo 'export PATH=/opt/jmeter/bin:$PATH' >> ~/.bashrc
source ~/.bashrc
```

## Test plan configuration (properties)

The `.jmx` is parameterized. You can override these with `-J`:

| Property | Default | Description |
|---|---:|---|
| `protocol` | `https` | URL protocol |
| `host` | `example.netlify.app` | Your Netlify domain (no https://) |
| `port` | `443` | Port |
| `path` | `/` | Path to request |
| `users` | `10000` | Number of virtual users (threads) |
| `rampup` | `600` | Ramp-up time in seconds |
| `duration` | `300` | Test duration in seconds |
| `thinktime` | `2000` | Delay between requests per user (ms) |

## Recommended staged execution

## GitHub Actions: 1,000-user test

The workflow `.github/workflows/jmeter-1000-users.yml` runs the JMeter plan with
1,000 virtual users. Start it from GitHub: **Actions** → **JMeter Load Test - 1000
Users** → **Run workflow**. Enter the Netlify host without `https://`, then download
the generated report from the workflow artifacts.

> Replace `YOUR-SITE.netlify.app` with your real Netlify site domain.

Create a results folder (kept out of git):

```bash
mkdir -p jmeter/results
```

### Stage 1 — Smoke test (10 users)

```bash
/opt/jmeter/bin/jmeter -n \
  -t jmeter/load-test.jmx \
  -l jmeter/results/stage1-10u.jtl \
  -e -o jmeter/results/stage1-10u-report \
  -Jhost=YOUR-SITE.netlify.app \
  -Jusers=10 -Jrampup=10 -Jduration=60 -Jthinktime=1000
```

### Stage 2 — Small load (100 users)

```bash
/opt/jmeter/bin/jmeter -n \
  -t jmeter/load-test.jmx \
  -l jmeter/results/stage2-100u.jtl \
  -e -o jmeter/results/stage2-100u-report \
  -Jhost=YOUR-SITE.netlify.app \
  -Jusers=100 -Jrampup=60 -Jduration=120 -Jthinktime=2000
```

### Stage 3 — Medium load (1000 users)

```bash
/opt/jmeter/bin/jmeter -n \
  -t jmeter/load-test.jmx \
  -l jmeter/results/stage3-1000u.jtl \
  -e -o jmeter/results/stage3-1000u-report \
  -Jhost=YOUR-SITE.netlify.app \
  -Jusers=1000 -Jrampup=300 -Jduration=300 -Jthinktime=2000
```

### Full test — 10,000 users, staged ramp-up

Only run this after earlier stages are stable.

```bash
/opt/jmeter/bin/jmeter -n \
  -t jmeter/load-test.jmx \
  -l jmeter/results/stage4-10000u.jtl \
  -e -o jmeter/results/stage4-10000u-report \
  -Jhost=YOUR-SITE.netlify.app \
  -Jusers=10000 -Jrampup=600 -Jduration=300 -Jthinktime=2000
```

The same 10,000-user configuration is also the default in `load-test.jmx`, so the
`-Jusers`, `-Jrampup`, and `-Jduration` flags may be omitted when using those defaults.

**Notes for the 10k run:**
- `rampup=600` means JMeter adds users gradually over 10 minutes (about ~16-17 users/sec), which is much safer than starting all at once.
- `duration=300` keeps the test running for 5 minutes after ramp-up.
- `thinktime=2000` adds a 2-second pause per user between requests (more realistic).
- If your machine runs out of memory, increase JMeter heap: `export HEAP="-Xms1g -Xmx4g"` before running.

## How to generate the HTML dashboard report

The commands above use `-e -o <folder>` which generates the dashboard automatically after the test.

To generate a report from an existing JTL/CSV results file:

```bash
/opt/jmeter/bin/jmeter -g jmeter/results/stage2-100u.jtl -o jmeter/results/stage2-100u-report
```

Then open the report:

```bash
xdg-open jmeter/results/stage2-100u-report/index.html
```

## How to interpret results

Open the HTML dashboard (`index.html` inside the report folder) and review:

- **APDEX (Application Performance Index):** Overall user satisfaction score based on response time thresholds. Closer to 1.0 is better.
- **Statistics table:** Shows samples, FAIL, Error %, Average, Min, Max, Median, 90th pct, 95th pct, 99th pct, Transactions/s, Received/s.
  - **Average / Median:** Typical response time.
  - **90th/95th/99th percentile:** "Most users" experience. 95th pct means 95% of requests were faster than this value. This is often more important than average.
  - **Min/Max:** Best and worst observed response times.
  - **Throughput (Transactions/s):** How many requests per second the site handled.
  - **Error %:** Percentage of failed requests. For a healthy static site this should be 0% (or very close).
- **Over Time charts:** Show response times, throughput, and active users over time. Look for spikes during ramp-up.
- **Response Codes over Time:** Confirms you are getting HTTP 200s (not 429/503/500).

**What "good" looks like for a static Netlify site:**
- Error % near 0%
- Stable response times as users ramp up
- No sustained 429 (rate limited) or 5xx errors

**If you see problems:**
- High error % with 429/503: you are hitting rate limits or capacity limits — reduce users or increase ramp-up/think time.
- Rising response times over time: saturation; reduce concurrency.
- Connection timeouts: network or server throttling.

## Cleaning up

Results are ignored by git (see project `.gitignore`). To remove them:

```bash
rm -rf jmeter/results
```
