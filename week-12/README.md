# Week 12 — PropertyLite capstone

I took the Flask application supplied by IDX Exchange from CSV reads to a private MySQL backend. I built the network, deployment path and recovery procedure around a question I could test directly. Could I still retrieve the right listing after a deployment or a database restore?

[Portfolio](../README.md) · [Architecture](architecture.md) · [Evidence](screenshots/README.md) · [Slides](../PropertyLite-Capstone.pdf) · [Costs](docs/cost-analysis.md)

## Reproduction guide

This is a staged reconstruction for an isolated AWS account. It creates billable resources. The original data is excluded. Use synthetic records for a public demonstration.

### 1. Prepare access

Use Bash, Git, Terraform 1.9 or later below 2.0, AWS CLI v2 with the Session Manager plugin, Docker with Linux amd64 builds, a MySQL 8.4 client, curl and jq. The [container](../propertylite/Dockerfile) installs [Python dependencies](../propertylite/requirements.txt) on Python 3.12, downloads the RDS CA bundle and starts Gunicorn as a non-root user.

Authenticate with temporary credentials in the intended account. Check account and region before any plan. The operator needs infrastructure and IAM provisioning permissions, role passing, ECR push, secret administration and SSM session access. The [GitHub role](terraform/github-actions.tf) looks up an **existing** IAM OIDC provider for `https://token.actions.githubusercontent.com`. Configure it for STS first. Adapt the repository subjects, including numeric IDs, to your own main branch and review the workflow registry and role ARN before enabling delivery.

~~~bash
cd week-12/terraform
cp -n terraform.tfvars.example terraform.tfvars
git rev-parse HEAD
~~~

Edit the [example inputs](terraform/terraform.tfvars.example) in the ignored copy. Set your public IPv4 /32, notification address and full source SHA. Check for overriding local auto-loaded variable files. Keep the default region and [network allocations](architecture.md) together. Use a fresh working directory with separate state for a new environment.

### 2. Bootstrap without serving traffic

Set `enable_db_access = true` and leave `desired_count = 0`. Keep both recovery flags off. The service can exist before its image, database rows and secret value are ready.

~~~bash
terraform init
terraform validate
terraform plan -out=bootstrap.tfplan
# Only after inspecting the planned resources and costs
terraform apply bootstrap.tfplan
~~~

Treat plans and state as sensitive. Confirm the SNS subscription. During my original build RDS returned `KMSKeyNotAccessibleFault` after 32 of 33 resources had been provisioned at that stage. I checked IAM permissions and the AWS-managed RDS key, verified it was enabled and generated a fresh plan. The remaining database then provisioned. I never confirmed the root cause.

### 3. Seed the immutable image

From the Terraform directory, use the same SHA as `image_tag` and a clean source tree. Check ECR first and reuse an existing matching tag. For a missing tag, run the following once.

~~~bash
repo=$(terraform output -raw ecr_repository_url)
registry=${repo%%/*}
image="$repo:$(git rev-parse HEAD)"
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin "$registry"
docker build --platform linux/amd64 -t "$image" ../../propertylite
docker push "$image"
~~~

### 4. Prepare data privately

I imported a 629 MB MariaDB 10.2.44 export into isolated local MySQL 8.4 in Docker in about 6m 02s. The source table already had an auto-increment primary key. I created a separate reduced table to avoid a conflicting key definition.

The [SQL transformation](scripts/sanitize.sql) expects `propertylite.rets_property` with an `id` column. It excludes the 17 required identifying fields plus unnecessary columns and free text by selecting an allowlist. It generates a synthetic primary key using row numbers ordered by source ID and indexes city. I retained 55,212 records across 14 columns. My [row-count comparison](screenshots/reviewed/listing-counts.png) also shows 55,212 distinct synthetic IDs. This is pseudonymization and field reduction. Attribute combinations can still identify records and generated IDs can change across imports.

For a public demo, use the fictional data below. For an authorized import instead, run the transformation once locally, check counts and keys, then transfer only the reduced table into RDS `propertylite`. Never upload the source dump.

### 5. Connect and initialize credentials

Start the tunnel below in one terminal. In another, connect a MySQL client to 127.0.0.1:3307 over TCP using the RDS CA and certificate verification. Use interactive authentication. Choose one data path, then follow the [credential setup and negative test](docs/secrets-management.md).

~~~bash
tunnel() {
  aws ssm start-session --region us-east-1 \
    --target "$(terraform output -raw db_access_instance_id)" \
    --document-name AWS-StartPortForwardingSessionToRemoteHost \
    --parameters "$(jq -cn --arg host "$(terraform output -raw "$1")" --arg port "$2" \
      '{host:[$host],portNumber:["3306"],localPortNumber:[$port]}')"
}
tunnel rds_address 3307
# During recovery, define the same function in a second terminal
# tunnel restored_rds_address 3308
~~~

[PyMySQL](../propertylite/app.py) verifies the CA and hostname in ECS. Local `LOCAL_TUNNEL=true` uses loopback port 3307 and disables hostname verification while retaining CA verification. Keep that override out of ECS.

### Synthetic demo

I created 24 fictional listings across eight Michigan cities for reproduction. They use a separate `DEMO_MI_` prefix. The original measurements above and the API timings below came from the 55,212-row capstone.

From `week-12/terraform`, keep the tunnel open. Use an empty demo instance with the existing `propertylite` database and MySQL 8.4 client. Download the [RDS trust bundle](https://truststore.pki.rds.amazonaws.com/global/global-bundle.pem) to your home directory. Enter the administrator password at each prompt. The local tunnel uses CA verification because the client connects to loopback.

~~~bash
demo_mysql() {
  mysql --protocol=TCP --host=127.0.0.1 --port=3307 --user=admin --password \
    --ssl-mode=VERIFY_CA --ssl-ca="$HOME/global-bundle.pem" propertylite "$@"
}
demo_mysql < ../scripts/create-schema.sql
demo_mysql < ../scripts/seed-demo-data.sql
demo_mysql -e "SHOW CREATE TABLE rets_property;"
demo_mysql -e "SELECT COUNT(*) AS total, COUNT(DISTINCT L_City) AS cities,
  SUM(L_City='Detroit') AS detroit FROM rets_property;"
~~~

Expect 24 rows, eight cities and three Detroit listings on a fresh demo. The [schema](scripts/create-schema.sql) leaves existing tables unchanged. The [seed](scripts/seed-demo-data.sql) keeps existing values on duplicate keys. Neither script migrates an incompatible schema. Complete the read-only user and secret setup before starting tasks.

### 6. Start and verify

Set desired count to 2. Review a fresh plan and apply the reviewed change. Check `propertylite-cluster` → `propertylite-service` for two healthy targets. Each `propertylite` task requests 256 CPU units and 512 MiB.

~~~bash
base=$(terraform output -raw application_url)
curl -fsS "$base/health"
curl -fsS "$base/properties" | jq length
curl -fsS "$base/properties?city=Detroit" | jq length
curl -fsS "$base/properties/DEMO_MI_002" | jq '{L_ListingID, L_City}'
curl -sS -o /dev/null -w '%{http_code}\n' "$base/properties/DEMO_MI_MISSING"
~~~

For the demo, expect 24 listings, three Detroit matches, a single Detroit record and HTTP 404 for the missing ID. Health returns version 2.1 independently of MySQL. Listing queries bind parameters, return ten fields and limit results to 50 ordered by listing ID. An unknown ID returns 404 and MySQL errors return 503.

![ECS reports two running tasks and both ALB targets healthy on port 8080](screenshots/reviewed/ecs-target-health.png)

## Validation before deployment

The [validation workflow](../.github/workflows/validate.yml) runs on pull requests to main, relevant pushes to main and manual dispatch. It checks Week 12 Terraform using the committed provider lock with the backend disabled. It also checks Markdown paths, runs [mocked database tests](../tests/test_propertylite.py) and builds a local image for a [network-isolated health check](../scripts/smoke.sh). The health check exercises Gunicorn startup without querying MySQL.

To run the application and documentation checks from the repository root with Python 3.12 in a virtual environment, use these commands.

~~~bash
python -m pip install -r propertylite/requirements.txt markdown-it-py==4.0.0
python -m unittest discover -s tests -v
python scripts/check_links.py
docker build -t propertylite:validation ./propertylite
bash scripts/smoke.sh propertylite:validation
~~~

Validation has read-only repository access and no deployment credentials. The deployment workflow runs independently on matching main pushes. Validation does not gate deployment automatically.

## Delivery

~~~mermaid
flowchart TD
    A[Matching push to main] --> B[GitHub OIDC to temporary AWS credentials]
    B --> C[Build and push or reuse immutable SHA image]
    C --> D[Clone active definition and replace image]
    D --> E[Register revision and roll ECS service]
    E --> F[Wait for stability]
    F --> G{Expected revision active?}
    G -->|Yes| H[Pass deployment]
    G -->|No| I[Fail workflow]
    E -.->|Circuit breaker on failure| J[Roll back to last successful deployment]
~~~

The [workflow](../.github/workflows/deploy.yml) runs only for pushes to `main` touching `propertylite/**` or the workflow itself. It uses `id-token: write` and temporary credentials. During a rollout ECS keeps a minimum healthy capacity of 100% and allows up to 200% of desired capacity in running or pending tasks. A rollback can leave a stable service on an older revision, so the job compares ARNs. Terraform ignores service task-definition changes. Coordinate future definition changes explicitly because the pipeline copies the **active** revision.

Run #7 at `439a624` took 3m 39s. The [deployment job](screenshots/reviewed/deployment-steps.png) took 3m 35s, including 3m 04s waiting for stabilization.

![Successful main branch workflow run 7 at commit 439a624](screenshots/reviewed/workflow-run.png)

The workflow file is unchanged since that commit.

## Monitoring and recovery

The [dashboard](terraform/monitoring.tf) tracks ECS CPU and memory, ALB requests and healthy targets, and RDS CPU and connections. Compare the request window with seven-day container logs. The SNS alarm requires average ECS CPU above 70% for two consecutive 60-second periods. I used a [controlled alarm state change](screenshots/reviewed/alarm-history.png) to exercise the notification path. The [email](screenshots/reviewed/alarm-email.png) confirms the return to OK at 05:19:31 UTC, matching the history at 00:19:31 UTC−5. This check did not require a CPU spike.

![CloudWatch showing ECS CPU and memory, ALB requests and healthy targets](screenshots/reviewed/cloudwatch-metrics.png)

I made [30 sequential requests](screenshots/reviewed/request-timings.png) to `/properties`. All returned HTTP 200. Client-observed times ranged from about 99 to 178 ms with a median near 115 ms. Two targets were healthy at the end. This small functional check establishes neither concurrency capacity nor an SLA.

Follow the [snapshot drill](docs/backup-restore.md) to test recovery through a second tunnel while the original stays online.

## Teardown

Close sessions and disable temporary access when idle. Remove the restore before its snapshot. Review retention before destroying anything. Both database definitions skip final snapshots, ECR allows forced image deletion and the application secret has a seven-day deletion window. Preserve any required backup independently of the stack.

~~~bash
terraform plan -destroy -out=cleanup.tfplan
# Only after confirming the account, state and deletion list
terraform apply cleanup.tfplan
terraform state list
~~~

Check the [cost review](docs/cost-analysis.md) for residual resources. Keep shared OIDC infrastructure outside this cleanup.
