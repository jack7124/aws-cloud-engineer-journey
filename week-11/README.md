# Week 11 — Observability and Cost Optimization

I published a CloudWatch dashboard for `property-api-service` in `training-cluster` and created the `training-alerts` SNS topic. The dashboard tracks average ECS CPU utilization in one-minute periods. Publishing it gave me a place to watch the service. My remaining observability check is to generate CPU load on the Fargate task, see the alarm change state, and receive the email.

## Six-pillar review

I scored the capstone as it stands at the end of Week 11. A **1/3** means I have a gap with no verified control for it yet. A **2/3** means I have a working control and a specific gap to close. A **3/3** would require testing the control against the gap and recording the result.

| Pillar | Score | What I have and where it falls short | What I’ll do next |
| --- | --- | --- | --- |
| Operational Excellence | 2/3 | I verified a Week 10 deployment through GitHub Actions and the live health endpoint. I published the CPU dashboard, but I still need evidence that an operator receives an alert. | Confirm the SNS subscription, check that the alarm starts in `OK`, and generate load on the ECS task. Save the state history and email showing the alarm fired after two one-minute averages above 70%. |
| Security | 2/3 | GitHub Actions already assumes an AWS role through OIDC. The capstone still needs a verified way to deliver database credentials to PropertyLite. | Use Secrets Manager for RDS credentials, reference the application secret from the ECS task definition, and verify a database read from a fresh task. |
| Reliability | 1/3 | I’ve used RDS for property data, but I haven’t timed a restore or verified that a missing record can be recovered. | Take a manual snapshot with a known test row, restore to a separate DB instance, and time how long it takes to read that row again. |
| Performance Efficiency | 2/3 | PropertyLite served a health response on a task with 0.25 vCPU and 512 MiB of memory. That proves the app runs, but it tells me little about latency during listing lookups. | Run a repeatable set of listing requests and record request rate, p95 latency, CPU, and memory before deciding whether to resize the task. |
| Cost Optimization | 1/3 | The Week 9 Terraform provisions a NAT gateway, while the ECS task runs in a public subnet with a public IP. I haven’t established which capstone resources need the NAT gateway or what it costs over a lab week. | Check seven days of Cost Explorer charges and trace which private resources need outbound access. Use those findings to decide when the gateway needs to run. |
| Sustainability | 1/3 | The lab service has a desired count of one, even during stretches when I’m only writing documentation. I haven’t measured those idle task-hours. | Set the lab service to zero between test windows when no availability check is running. Record its running hours across a week and compare them with an always-on task. |

## Capstone choices

### Secrets management

I’ll enable RDS-managed master credentials in Secrets Manager and give PropertyLite a separate database user with only the permissions its queries need. In Terraform, the ECS container definition will reference the application secret by ARN. The task execution role will have permission to retrieve that secret at startup. I’ll keep credential values out of the image, committed files, and Terraform state.

**Verification.** I’ll deploy a fresh task and request a known listing through the database-backed route. A successful read will check both credential delivery and database permissions. I’ll save the task definition’s secret reference and the application response. The existing `/health` response alone doesn’t exercise the database connection.

### Snapshot restore drill

I’ll insert a disposable listing into the lab database and record its ID and expected value. Once a manual snapshot reaches `available`, I’ll delete only that test row and query the source to confirm it is missing. Then I’ll restore the snapshot to a separate RDS instance and run the same query against the restored endpoint.

**Verification.** I’ll record the time I request the restore and the time the restored database first returns the expected row. That interval measures recovery through a successful read and includes the wait after the restore request. My evidence will show the same ID missing on the source and present on the restored instance. After collecting it, I’ll remove the temporary restore instance and review snapshot retention.

## Deliverables and verification

- [x] Published the [CloudWatch dashboard definition](dashboard.json).
- [x] Created the `training-alerts` SNS topic and requested an email subscription.
- [ ] Confirm the subscription and capture the CPU graph, alarm transition, and notification from the same test window.
- [ ] Record the top three services by cost over the last seven days and explain what produced each charge.
- [ ] Add the database-read evidence and measured restore time during the capstone.

[Week 9 infrastructure](../week-09/main.tf) · [Week 10 deployment and verification](../week-10/README.md)

## Follow-up

I kept this scorecard as a record of Week 11. The capstone added [credential checks](../week-12/docs/secrets-management.md), a [measured restore](../week-12/docs/backup-restore.md) and an [account cost review](../week-12/docs/cost-analysis.md). The totals don't establish a service-by-service breakdown.

---

[Portfolio](../README.md) · [Week 12 →](../week-12/README.md)
