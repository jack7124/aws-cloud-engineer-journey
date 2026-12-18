# Week 09 — Containers and Orchestration

> **Historical lab.** The archived Dockerfile used the CSV-era application. The current application requires MySQL and a startup secret.

I containerized PropertyLite, the Flask API I previously deployed on EC2, and ran it on Amazon ECS using Fargate. The application code and `/health` endpoint stayed the same. This time, I packaged the runtime and dependencies into a Docker image, and an ECS service maintained one running copy.

For reuse, set `TF_VAR_demo_cidr` to your own public IPv4 address with a `/32` prefix. I removed my original address and the registering IAM identity from the published lab artifacts.

## Build and deployment

1. Built the image from `python:3.12-slim`. The Dockerfile installs the dependencies from `requirements.txt` before copying `app.py` and the sample property CSV. This lets Docker reuse the dependency layer when only the application code changes.
2. Ran the container locally and tested `/health` before pushing the image to the private `property-api` repository in Amazon ECR.
3. Used Terraform to provision the ECS cluster, task execution role, Fargate task definition, and ECS service in `us-east-1`.
4. Configured the task with 0.25 vCPU, 512 MiB of memory, and container port `8080`. The execution role gave ECS permission to pull the image from ECR.

## How a request reaches the app

The task uses `awsvpc` networking and has its own network interface in a public subnet. I looked up the running task’s network interface and public IPv4 address, then sent an HTTP request from my laptop directly to port `8080`. Flask handled the request at `/health`.

## Verification

ECS reported that the task was `RUNNING` on Fargate. I then tested the application from WSL:

```bash
curl "http://${PUBLIC_IP}:8080/health"
```

```json
{"status":"ok"}
```

The ECS status showed that the container was running. The successful HTTP response also verified the network path from my laptop to Flask.

![Running Fargate task and successful PropertyLite health check](screenshots/fargate-status.png)

## Troubleshooting

- **Docker socket permissions.** After installing Docker in WSL, my first build failed because my user could not access `/var/run/docker.sock`. Once I had access to the Docker daemon, the same build succeeded.
- **ECR login and image tagging.** Copying commands from the PDF inserted line breaks into the registry hostname and the `latest` tag. One command also used `propertyapi` instead of `property-api`. Storing the registry and full image URI in shell variables kept the login, tag, and push commands consistent.

## Deliverables

- [Dockerfile](Dockerfile)
- [Deployed ECS task definition](task-definition.json)
- [Running task and live health check](screenshots/fargate-status.png)

## Cleanup checklist (unverified)

- [ ] Destroyed the Terraform-managed lab stack and confirmed `terraform state list` returned no resources.
- [ ] Deleted the CLI-created ECR repository and confirmed the repository lookup returned `RepositoryNotFoundException`.

## Later container troubleshooting

When I switched to Gunicorn, Docker couldn't bind port 8080, yet curl returned 200. The Werkzeug header showed that the Flask development server was still answering. I mapped the container to a different host port and verified Gunicorn there. A successful response only helped once I knew which process sent it.

The screenshot also appears in Week 10. It isn't independent evidence of two deployments.

---

[Portfolio](../README.md) · [Week 10 →](../week-10/README.md)
