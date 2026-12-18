# What the lab cost

[Capstone](../README.md) · [Network](../terraform/networking.tf) · [Database](../terraform/rds.tf)

I recorded these **account-wide** Billing dashboard figures on December 17, 2026. Free-plan credits applied to eligible usage. The dashboard does not isolate PropertyLite spending or establish what I paid out of pocket.

| Account measure | USD |
|---|---:|
| December to date | $8.48 |
| December forecast | $14.58 |
| November total | $21.11 |
| Equivalent November period | $10.25 |

![Account cost summary showing December usage and forecast alongside November totals](../screenshots/reviewed/account-costs.png)

## Decisions with recurring costs

- I shared one NAT gateway across both application subnets. That saved a second hourly charge at the cost of cross-zone traffic and dependence on one zone.
- Single-AZ MySQL on `db.t3.micro` kept the database small and omitted a standby. I paid for that choice in recovery work during the drill.
- Two Fargate tasks each request 0.25 vCPU and 512 MiB. The short request sample doesn't establish capacity under sustained traffic.
- I limited the private EC2 administrator and restored database to maintenance windows. Seven-day log retention bounds log storage while shortening the investigation window.

## Teardown evidence

An initial December 15 Terraform teardown destroyed 38 resources before the complete stack was deployed. That count applies only to that stage. After [teardown](../README.md#teardown), check for retained snapshots, public addresses, NAT gateways, load balancers, databases and image storage. Review later billing data by service before attributing any change to the project.
