# Week 10 — CI/CD and GitHub Actions

> **Historical lab.** The current workflow uses immutable commit tags and the current health route reports 2.1. These steps describe the earlier deployment.

I automated the deployment of PropertyLite to Amazon ECS. In Week 09, I built the Docker image and pushed it to ECR from WSL. This week, a push to `main` triggered GitHub Actions to build the image, publish it to ECR, and deploy it to the existing Fargate service.

## Build and deployment

1. Configured GitHub as an OpenID Connect (OIDC) identity provider in AWS and created `github-actions-deploy-role`. The workflow requested temporary AWS credentials, so I did not need to store AWS access keys in GitHub.
2. Added `.github/workflows/deploy.yml` at the repository root. The workflow runs on pushes to `main` and has `id-token: write` permission to request an OIDC token.
3. Updated the `/health` route in `propertylite/app.py` to return version `1.2`. The GitHub runner built the Docker image from `propertylite/` and pushed it to ECR as `property-api:latest`.
4. The workflow called `aws ecs update-service --force-new-deployment` on `property-api-service` and waited for ECS to reach a stable state.

## How a commit reaches the running app

The push to `main` starts a GitHub runner. AWS checks the runner’s OIDC token against the deployment role’s trust policy. Once authenticated, the runner can push the new image and request an ECS deployment.

The image tag stays `latest` across builds. Forcing a new deployment starts replacement tasks that pull the updated image. The version marker in `/health` lets me distinguish the new application from the previous build.

## Verification

The GitHub Actions job completed successfully, including role assumption, ECR login, image build and push, and ECS deployment. I checked the ECS service events and queried the running task’s public IP on port `8080`.

```json
{"status":"ok","version":"1.2"}
```

The green workflow showed that the deployment steps passed. The `1.2` response showed that the running container was serving the updated Flask code.

![Successful GitHub Actions deployment](screenshots/actions-deploy.png)

![ECS service deployment event](screenshots/ecs-deployment.png)

The archived [health capture](screenshots/live-health.png) is the same one used in Week 09. It shows `status: ok` only. The version above is from my lab notes.

## Troubleshooting

- **Workflow location and YAML formatting.** I initially placed `deploy.yml` under `week-10/.github/workflows/`. I moved it to `.github/workflows/` at the repository root. Line breaks copied from the PDF also split the ECR hostname and an AWS CLI command. I corrected the YAML and used an environment variable for the registry address.
- **OIDC role assumption.** AWS rejected `sts:AssumeRoleWithWebIdentity`. Reading the saved IAM trust policy revealed that the `sub` condition contained the repository’s full HTTPS clone URL. I corrected the condition to match the GitHub repository and `main` branch, then reran the same commit. The role-assumption step passed and the deployment completed.

## Deliverables

- [GitHub Actions deployment workflow](../.github/workflows/deploy.yml)
- [PropertyLite health route](../propertylite/app.py)
- [GitHub OIDC role trust policy](github-oidc-trust-policy.json)
- [Successful GitHub Actions job](https://github.com/jack7124/aws-cloud-engineer-journey/actions/runs/46110347985/job/ACCOUNT_ID)
- [ECS deployment event](screenshots/ecs-deployment.png)
- [Health response (shared with Week 09)](screenshots/live-health.png)

## Cleanup checklist (unverified)

- [ ] Disabled the deployment workflow before pushing documentation changes.
- [ ] Destroyed the Terraform-managed lab stack and verified that `terraform state list` was empty.
- [ ] Deleted the `property-api` ECR repository and verified its removal.
- [ ] Removed the lab-only GitHub deployment role after exporting its trust policy.

---

[Portfolio](../README.md) · [Week 11 →](../week-11/README.md)
