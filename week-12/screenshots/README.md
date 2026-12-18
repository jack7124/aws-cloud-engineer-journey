# Capstone evidence

[Capstone guide](../README.md) · [Presentation](../../PropertyLite-Capstone.pdf)

I keep the original terminal captures and billing screens local. The following checks can be reviewed without exposing database rows or account details.

| Question | Evidence | Interpretation |
|---|---|---|
| What did the database restore take? | [Timing log](../docs/recovery-timings.txt) | The verified interval includes provisioning. |
| Which fields survive the import? | [SQL allowlist](../scripts/sanitize.sql) | The schema shows which columns are copied. |
| Can the API write? | [Privilege test](../docs/secrets-management.md) | A denied statement demonstrates the permission boundary. |
| How did I check a release? | [Workflow](../../.github/workflows/deploy.yml) | The last step compares the service revision with the newly registered ARN. |

For public captures, use synthetic records and crop away browser tabs, usernames, account menus, identifiers, endpoints and unrelated notifications. Keep originals private. Place reviewed copies under a separate directory using descriptive lowercase filenames.
