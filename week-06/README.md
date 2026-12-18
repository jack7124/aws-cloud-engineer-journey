# Week 06 — Elastic Load Balancing and Auto Scaling

I moved from testing one server to testing what happens when a server disappears. The lab design used an internet-facing ALB on HTTP 80, an instance target group on 8080 and a launch template for private EC2 instances across two subnets.

## Replacement and scaling

The lab specified minimum, desired and maximum capacities of 1, 2 and 4, with a 50% average CPU target. I refreshed instances and manually terminated instances, then watched Auto Scaling launch replacements from the template. That demonstrated replacement at the desired capacity. I don't have a timed CPU scale-out trace.

## Investigating a 502

I saw Bad Gateway and suspected the instance security group. I would check target health, test `/health` directly, then verify that the instance accepts port 8080 from the ALB security group. A rule for my laptop alone would miss that hop. My notes don't establish the final cause.

## Cleanup

Remove the Auto Scaling group first so it stops replacing instances. Then remove the ALB, target group and unused launch template.

---

[Portfolio](../README.md) · [Week 07 →](../week-07/README.md)
