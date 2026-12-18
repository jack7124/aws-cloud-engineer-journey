# AWS Cloud Engineering — PropertyLite

[![Infrastructure and Application Validation](https://github.com/jack7124/aws-cloud-engineer-journey/actions/workflows/validate.yml/badge.svg?branch=main)](https://github.com/jack7124/aws-cloud-engineer-journey/actions/workflows/validate.yml)
[![PropertyLite ECS Deployment](https://github.com/jack7124/aws-cloud-engineer-journey/actions/workflows/deploy.yml/badge.svg?branch=main)](https://github.com/jack7124/aws-cloud-engineer-journey/actions/workflows/deploy.yml)

**IDX Exchange | 12-week cloud engineering program**

I deployed a Flask property API on Amazon ECS Fargate behind an Application Load Balancer. I used Terraform to separate public ingress, private compute and isolated MySQL subnets across two Availability Zones. To check recovery, I deleted a synthetic listing and verified it on a separate database restored from a snapshot in **14m 39s**.

[Screenshot evidence](week-12/screenshots/README.md) · [Capstone presentation](PropertyLite-Capstone.pdf) · [Build and teardown guide](week-12/README.md) · [Network design](week-12/architecture.md) · [Recovery evidence](week-12/docs/backup-restore.md)

IDX Exchange supplied the original CSV-backed PropertyLite application. I changed [the data access layer](propertylite/app.py) to use parameterized PyMySQL queries over TLS and engineered the AWS infrastructure, container delivery, access controls, monitoring and recovery procedures.

## Architecture

~~~mermaid
flowchart LR
    Client[Demo client /32] -->|HTTP 80| ALB[Public ALB]
    ALB -->|8080| ECS[Private Fargate tasks]
    ECS -->|TLS 3306| DB[(Private RDS MySQL)]
    Actions[GitHub Actions] -->|OIDC role| ECR[Amazon ECR]
    ECR -.->|Image| ECS
    SM[Secrets Manager] -.->|Startup| ECS
    ECS -->|Logs and metrics| CW[CloudWatch]
    CW -->|CPU alarm| SNS[SNS]
    Admin[SSM via private EC2] -->|3306| DB
    style ALB fill:#c8e6ff,color:#142536
    style ECS fill:#ffdfaa,color:#142536
    style DB fill:#dcd6ff,color:#142536
~~~

I restricted the HTTP listener to one demonstration IP. Private tasks use a shared NAT gateway for outbound service access. Single-AZ RDS and that gateway remain failure points. The [subnet and security group tables](week-12/architecture.md) explain the tradeoffs.

## What I verified

| Check | Observation | Scope |
|---|---|---|
| Data preparation | 55,212 rows retained, 14 columns stored, 10 returned | Pseudonymized data remains private |
| [Delivery](week-12/README.md#delivery) | Run #7 completed in 3m 39s at `439a624` | One deployment |
| [API](week-12/README.md#monitoring-and-recovery) | 30/30 HTTP 200, median ≈115 ms, range ≈99–178 ms | Sequential client requests, two healthy targets at the end |
| [Database permissions](week-12/docs/secrets-management.md) | SELECT succeeded and DELETE was denied | Dedicated application user |
| [Recovery](week-12/docs/backup-restore.md) | 670s to restore plus 209s to verify | Database read only, no application cutover |

## Twelve weeks of engineering

| Week | Focus | Question I worked through |
|---|---|---|
| 01 | [AWS Cloud Fundamentals and Account Setup](week-01/README.md) | Who controls access and spending? |
| 02 | [IAM and Security Foundations](week-02/README.md) | Why did the object operation fail? |
| 03 | [EC2 Compute and PropertyLite Deployment](week-03/README.md) | Which network path did curl test? |
| 04 | [Storage and Databases](week-04/README.md) | Which access pattern fits each store? |
| 05 | [VPC Networking](week-05/README.md) | Why does a private SSH hop work without NAT? |
| 06 | [Elastic Load Balancing and Auto Scaling](week-06/README.md) | What proves instance replacement? |
| 07 | [Serverless and Event-Driven Architecture](week-07/README.md) | Why did Lambda query the wrong region? |
| 08 | [Infrastructure as Code with Terraform](week-08/README.md) | How does state affect cleanup? |
| 09 | [Containers and Orchestration](week-09/README.md) | Which process answered on port 8080? |
| 10 | [CI/CD and GitHub Actions](week-10/README.md) | Why did AWS reject the OIDC subject? |
| 11 | [Observability and Cost Optimization](week-11/README.md) | What can a CPU graph establish? |
| 12 | [PropertyLite capstone](week-12/README.md) | Can I recover a missing listing? |

## Lessons I carried forward

- **Check each layer separately.** In WSL, I could reach an IP while DNS lookups failed. Comparing IP reachability, name resolution, the default route and resolver settings isolated the problem to resolution. Later, a Werkzeug header showed why a successful HTTP check hadn't proved Gunicorn was running.
- **Read the partial result.** When RDS provisioning failed, 32 resources already existed. I verified the managed KMS key and reviewed permissions before generating a fresh plan. The retry worked, but the cause remains unconfirmed.
- **Test the data path.** CloudWatch, SNS and ALB health checks cover infrastructure signals. A query for a known record answered the separate question of whether my data survived.

## Reproducing the project

Start with the [Week 12 guide](week-12/README.md). Terraform creates the infrastructure. Docker and ECR supply the initial image, SSM provides private administration, and Secrets Manager delivers the application credentials. GitHub Actions handles subsequent image revisions through OIDC.

The [synthetic demo](week-12/README.md#synthetic-demo) uses a [MySQL schema](week-12/scripts/create-schema.sql) and [24 fictional Michigan listings](week-12/scripts/seed-demo-data.sql). The measurements above come from the original deployment. The [validation workflow](.github/workflows/validate.yml) runs [Flask tests](tests/test_propertylite.py), checks Terraform and documentation, and starts the container without AWS access.

Keep database exports, secret values, plans and state private. Review [account costs](week-12/docs/cost-analysis.md) and [destructive cleanup settings](week-12/README.md#teardown) before provisioning. Earlier weeks document historical configurations and are independent of the capstone.

# Development Disclosure:
This project, with the exception of the discretionary capstone implementation, was done through a distributed intern handbook. Codex was used for refactoring this repository and capstone troubleshooting.
