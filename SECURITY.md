# Credential security

Never put an API key, database password, OAuth client secret or signing secret in
source code, Markdown examples, Dockerfiles, mobile apps or committed environment
files. Use the deployment provider's secret store for production and an ignored
local `.env` (backend) or exported environment variables (transcript service).

## Remediation after a credential exposure

Treat any previously committed secret as compromised. Deleting the value from the
current branch does not remove it from Git history, forks or cached copies.

1. Revoke the exposed OpenAI key and create a replacement; review usage and billing.
2. Regenerate the exposed Azure Speech key (use the other key temporarily if necessary).
   Review usage and costs.
3. Reset the exposed Google OAuth client secret. Client IDs are public identifiers,
   not client secrets.
4. Change the exposed PostgreSQL password wherever it was used or reused. Update
   the deployed connection string and use local PostgreSQL password handling
   (PGPASSWORD supplied privately or a protected .pgpass file).
5. Replace any JWT signing secret that used the old default. Generate a strong
   replacement with `openssl rand -base64 32`. Existing sessions signed with the
   former secret will need to sign in again.
6. Update the deployed secret variables, restart/redeploy, and check service health
   and authentication. Never commit replacement values.
7. Consider a coordinated Git history rewrite after rotation, including all
   affected refs, tags, forks and caches. Enable GitHub secret scanning and push
   protection where available.

Run the repository's targeted secret regression check before committing:

```sh
python3 -m unittest discover -s scripts -p 'test_check_secrets.py'
python3 scripts/check_secrets.py
```

The check detects supported patterns in tracked working-tree files; it is not a
complete secret scanner and it does not scan old commits or validate keys against
providers. Use a dedicated secret scanner for a broader audit.
