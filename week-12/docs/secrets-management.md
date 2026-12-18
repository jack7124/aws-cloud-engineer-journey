# Database credentials and least privilege

[Capstone](../README.md) · [IAM permissions](../terraform/iam.tf) · [Task definition](../terraform/ecs.tf)

I separated database administration from application reads. In [RDS](../terraform/rds.tf), `manage_master_user_password = true` delegates the master password to RDS and Secrets Manager. The [application secret](../terraform/secrets.tf) is a separate container for a value I initialize outside Terraform.

```mermaid
sequenceDiagram
    participant ECS as ECS task startup
    participant SM as Secrets Manager
    participant App as Gunicorn and Flask
    participant DB as Private MySQL
    ECS->>SM: GetSecretValue with execution role
    SM-->>ECS: Application JSON
    ECS->>App: Inject DB_SECRET before import
    App->>DB: TLS connection as propertylite_app
    DB-->>App: Selected columns
```

## Initialize and verify

1. Through the private tunnel, use the RDS master secret from an authorized session. Create `propertylite_app` with a generated password and `REQUIRE SSL`. Restrict its host scope to the required clients. Grant only `SELECT` on `propertylite.rets_property`. Use the same account host qualifier for creation and grants.
2. Store one JSON object at `app_db_secret_arn` using the Secrets Manager console. Set `host` to the RDS address without a port, `port` to 3306, `dbname` to `propertylite`, `username` to `propertylite_app` and `password` to its generated password. Keep values out of logs, shell history and Terraform.
3. Reconnect as the application user. I verified a successful read and a rejected DELETE. The false predicate protects rows even if privileges are too broad.

```sql
SHOW GRANTS;
SHOW SESSION STATUS LIKE 'Ssl_cipher';
SELECT COUNT(*) FROM propertylite.rets_property;
DELETE FROM propertylite.rets_property WHERE 1 = 0;
```

A zero-row DELETE that succeeds would fail the permission test. IAM authorizes the execution role to read this specific secret. Security groups decide which connections can reach MySQL. MySQL decides which statements the user may run.

![MySQL returns 55,212 rows for SELECT COUNT and denies DELETE with error 1142](../screenshots/reviewed/read-only-grants.png)

## Rotation

The process reads `DB_SECRET` at startup. For rotation, arrange overlapping credentials where possible, update the secret, replace tasks and test a listing query before retiring old access. Changing the secret alone leaves running tasks with the earlier value. Protect container inspection and debugging access accordingly.
