# Week 12 — PropertyLite Architecture

## Objective

The objective of this capstone is to consolidate the infrastructure
and application components developed throughout Weeks 1–11 into a
single reproducible AWS deployment. PropertyLite will run as a
containerized Flask application on ECS Fargate, retrieve property
records from RDS MySQL, and receive application updates through
GitHub Actions.

Terraform will manage the infrastructure lifecycle.

## Service inventory

| Week | Component | Decision |
|---|---|---|
| 01 | AWS Budgets | Retain account-level cost monitoring |
| 02 | IAM | Consolidate permissions into dedicated roles |
| 03 | EC2 and Flask | Replace EC2 with Fargate and retain Flask |
| 04 | S3, RDS, DynamoDB | Use RDS as the primary application datastore |
| 05 | VPC, subnets, IGW, NAT | Rebuild through Terraform |
| 06 | ALB and Auto Scaling Group | Retain ALB and replace EC2 scaling with ECS service management |
| 07 | Lambda, API Gateway, SQS, DLQ | Exclude from the final application architecture |
| 08 | Terraform | Expand to manage the consolidated environment |
| 09 | Docker, ECR, ECS | Rebuild container infrastructure |
| 10 | GitHub Actions and OIDC | Adapt deployment workflow to the final ECS service |
| 11 | CloudWatch and SNS | Configure monitoring and notifications for the final environment |

## Architecture

```mermaid
flowchart TD
    User[Internet User]
    GitHub[GitHub Actions]

    subgraph AWS["AWS us-east-1"]
        ECR[Amazon ECR]
        IAM[IAM OIDC]
        Secrets[Secrets Manager]

        subgraph VPC["VPC 10.1.0.0/16"]
            subgraph Public["Public Subnets"]
                ALB[Application Load Balancer]
                NAT[NAT Gateway]
            end

            subgraph Private["Private Application Subnets"]
                A[ECS Fargate A]
                B[ECS Fargate B]
            end

            subgraph Database["Private Database Subnets"]
                RDS[(RDS MySQL)]
            end
        end

        CW[CloudWatch]
        SNS[SNS]
        Backup[RDS Snapshots]
    end

    User -->|HTTP 80| ALB
    ALB -->|8080| A
    ALB -->|8080| B
    A -->|3306| RDS
    B -->|3306| RDS
    A & B -.-> NAT
    GitHub -->|Authenticate| IAM
    GitHub -->|Push image| ECR
    ECR -.-> A & B
    Secrets -.-> A & B
    A & B --> CW
    CW --> SNS
    RDS --> Backup
```

## Network design

The VPC uses a 10.1.0.0/16 address space distributed across two
Availability Zones. Public subnets contain the Application Load
Balancer and a NAT Gateway. Private application subnets contain
Fargate tasks, while isolated database subnets contain RDS.

Security groups restrict application traffic to the load balancer
on TCP 8080 and database traffic to authorized application and
administrative tasks on TCP 3306.

## Deployment and monitoring

GitHub Actions authenticates to AWS through OIDC, builds the
PropertyLite Docker image, pushes it to ECR, and deploys the
updated application to ECS following a push to main.

CloudWatch collects application logs and service metrics.
CloudWatch alarms publish notifications through SNS.

## Additional implementations

- Secrets management — Store database credentials in AWS Secrets
  Manager and retrieve them through authorized ECS task execution.
- Backup and restore — Create an RDS snapshot, delete a designated
  test record, restore the snapshot into a separate instance, and
  measure the recovery time and verify data integrity.

## Architectural tradeoffs

The application runs across two Availability Zones to provide
redundancy at the compute layer. A single NAT Gateway and
Single-AZ RDS instance reduce lab expenses while introducing
availability limitations. The temporary demonstration uses HTTP.
A persistent production deployment would incorporate HTTPS,
Multi-AZ RDS, and redundant outbound connectivity.