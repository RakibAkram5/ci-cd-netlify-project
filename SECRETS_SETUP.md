# GitHub Actions secrets setup

This project deploys a static site with the Netlify CLI. It does not use Vercel,
an application Product ID, or an account password.

## Required repository secrets

Add these under **GitHub → Settings → Secrets and variables → Actions → New
repository secret**:

| Secret | Value | Why it is needed |
| --- | --- | --- |
| `NETLIFY_AUTH_TOKEN` | A Netlify personal access token | Authenticates the CLI deployment |
| `NETLIFY_SITE_ID` | The ID of this Netlify site | Selects the deployment target |

The workflow reads them only through `${{ secrets.NETLIFY_AUTH_TOKEN }}` and
`${{ secrets.NETLIFY_SITE_ID }}`. GitHub masks secret values in logs; the
workflow also checks only whether the variables are present and never echoes
them. `NETLIFY_ACCOUNT_ID` is not required for this CLI command.

## Obtaining the values safely

Create a Netlify personal access token in Netlify user settings and copy the
site ID from the site settings or `netlify status`. Use the narrowest token
scope available. Do not put a token, password, or site ID in HTML, JavaScript,
the YAML file, `.env.example`, or a commit.

## Local development

No secret is needed to preview the static site locally:

```bash
python3 -m http.server 8000
```

If local CLI deployment is ever needed, use Netlify's official login flow or a
temporary shell environment variable; do not create a committed `.env` file.
