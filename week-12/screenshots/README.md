# PropertyLite evidence

[Capstone guide](../README.md) · [Architecture](../architecture.md) · [Recovery procedure](../docs/backup-restore.md)

I checked the deployment at three levels. ECS reported running tasks, the API returned listings, and a query against a separate restored database recovered the exact test row. Each capture below answers a different question.

## From deletion to recovery

| Check | What I observed |
|---|---|
| [API before deletion](reviewed/test-listing.png) | The synthetic listing returned Ann Arbor, MI, a price of $315,000 and a build year of 2026. |
| [Snapshot](reviewed/encrypted-snapshot.png) | The encrypted snapshot was available before deletion. |
| [Source after deletion](reviewed/source-deletion.png) | One row deleted, zero matches left and HTTP 404 for that ID. |
| [RDS comparison](reviewed/database-comparison.png) | Both MySQL instances were encrypted, available and private. |
| [Restored query and timings](reviewed/verified-recovery.png) | The six test fields matched. The verified read took 879 seconds from the restore request. |

## Deployment and access

| Evidence | What I checked |
|---|---|
| [Subnets](reviewed/subnet-allocation.png) · [RDS settings](reviewed/rds-configuration.png) | Six available subnets across two zones and one private Single-AZ MySQL instance. |
| [Row counts](reviewed/listing-counts.png) | Source rows, reduced rows and distinct synthetic IDs all totaled 55,212. |
| [Application permissions](reviewed/read-only-grants.png) | The read succeeded. MySQL rejected the no-op DELETE with error 1142. |
| [Run #7](reviewed/workflow-run.png) · [Job steps](reviewed/deployment-steps.png) | The job verified the deployed revision after waiting for ECS stability. |
| [Service and targets](reviewed/ecs-target-health.png) | Two tasks running and two healthy IP targets on port 8080. |

## Operations

| Evidence | What I checked |
|---|---|
| [CloudWatch graphs](reviewed/cloudwatch-metrics.png) · [Client timings](reviewed/request-timings.png) | Four dashboard panels and all 30 sequential responses from the same capture. |
| [Alarm history](reviewed/alarm-history.png) · [Notification](reviewed/alarm-email.png) | A controlled state change and the email for the return to OK. |
| [Billing summary](reviewed/account-costs.png) | Account-wide figures for the [December cost review](../docs/cost-analysis.md). |

I kept the originals private. Crops and solid masks remove unrelated screen content and identifiers. Visible results retain their original pixels. The listing shown here is synthetic.
