# Apache JMeter test plan

`tests/jmeter/load-test.jmx` tests the deployed Netlify homepage and its CSS/JavaScript
assets. It includes a Thread Group, HTTP Request Defaults, HTTP Header Manager,
HTTP 200 assertions, and summary/aggregate listeners for dashboard generation.

## CI configuration

The main workflow downloads Apache JMeter 5.6.3, deploys the site, then runs:

```text
10 users × 2 iterations, 10-second ramp-up, 1-second think time
```

This is intentionally bounded so the demonstration does not overload free
hosting. It writes `results.jtl`, generates `report/index.html`, checks for no
more than 5% errors and 3000 ms average latency, and uploads both as the
`jmeter-report-<run-number>` GitHub Actions artifact.

## Local execution

Install Java and Apache JMeter, start the site or use the live URL, then run:

```bash
mkdir -p jmeter/results
jmeter -n -t jmeter/load-test.jmx \
  -l jmeter/results/results.jtl \
  -e -o jmeter/results/report \
  -Jprotocol=https \
  -Jhost=ci-cd-netlify-project-rakib-2026.netlify.app \
  -Jport=443 -Jusers=10 -Jrampup=10 -Jloops=2 -Jthinktime=1000
```

Never point the plan at a site you do not own or have permission to test. The
generated `jmeter/results/` directory is ignored by Git.
