# Week 03 — EC2 Compute and PropertyLite Deployment

I launched PropertyLite on a `t3.micro` instance using an Amazon Linux 2023 AMI. EC2 user data installed dependencies, created the application files and started Flask. I restricted SSH to my public IP, allowed application traffic on TCP 8080 and set the private key permissions with `chmod 400`.

## Verification

I ran curl from the instance against localhost, then from my laptop against the public IP. The first check isolated the process and listener. The second also exercised the route and inbound security group rule.

[Compare the HTTP responses](screenshots/week-03-property-curl-responses.png)

## Cleanup

Terminate the lab instance and check for retained EBS volumes and allocated public addresses.



---

[Portfolio](../README.md) · [Week 04 →](../week-04/README.md)
