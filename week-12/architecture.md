# PropertyLite network and request paths

[Capstone](README.md) · [Routes](terraform/networking.tf) · [Security groups](terraform/security-groups.tf) · [Administration](terraform/database-access.tf)

I put the load balancer at the public edge, gave the tasks an outbound route for service access and left the database tier without a default route. The [system overview](../README.md#architecture) shows how deployment and monitoring fit around this path.

## Subnet allocation

The VPC is `10.1.0.0/16` in `us-east-1`. Each row shares one custom route table across its two subnets.

| Tier | us-east-1a | us-east-1b | Default route |
|---|---|---|---|
| Public | 10.1.1.0/24 | 10.1.2.0/24 | Internet gateway |
| Application | 10.1.10.0/24 | 10.1.20.0/24 | NAT gateway in public A |
| Database | 10.1.100.0/24 | 10.1.101.0/24 | None |

~~~mermaid
flowchart BT
    subgraph VPC[PropertyLite VPC]
      DB[Database A and B] --- Local[Local VPC route]
      App[Application A and B] --- Local
      Public[Public A and B] --- Local
      App -->|Default| NAT[NAT with Elastic IP in public A]
      NAT --> PubRT[Public route table]
      Public --> PubRT
      PubRT -->|Default| IGW[Internet gateway]
    end
    IGW --> Internet[Internet]
    style NAT fill:#ffdfaa,color:#142536
    style DB fill:#dcd6ff,color:#142536
~~~

The local /16 wins over the default /0 by longest-prefix matching. MySQL traffic stays inside the VPC. The NAT gateway serves outbound connections from private clients, including the SSM agent on the temporary EC2 instance in application A.

I checked the [six deployed subnets](screenshots/reviewed/subnet-allocation.png) against the table above. The [RDS configuration](screenshots/reviewed/rds-configuration.png) shows encrypted MySQL 8.4.11 in us-east-1b with public access and Multi-AZ disabled.

## Security group communication matrix

| Initiator | Destination | TCP | Purpose |
|---|---|---:|---|
| Demo public IPv4 /32 | ALB | 80 | Restricted HTTP listener |
| ALB group | ECS group | 8080 | Requests and health checks |
| ECS group | RDS group | 3306 | Application reads |
| Administration group | RDS group | 3306 | Import and recovery |
| ECS and administration groups | 0.0.0.0/0 | 443 | Outbound HTTPS through NAT |

The /32 is a deployment input. The HTTPS rule permits any IPv4 destination on that port. Group references identify the allowed peers for internal hops. Stateful tracking allows replies without opening a reverse listener. Neither tasks nor databases have public addresses. SSM requires no inbound SSH.

## Application request

~~~mermaid
sequenceDiagram
    participant C as Demo client
    participant L as ALB
    participant F as Gunicorn and Flask
    participant D as MySQL
    C->>L: GET /properties?city=Detroit
    L->>F: HTTP to task IP on 8080
    F->>D: Parameterized SELECT over TLS
    D-->>F: Up to 50 rows
    F-->>L: JSON
    L-->>C: HTTP response
    L->>F: GET /health
    F-->>L: Process status without SQL
~~~

The [IP target group](terraform/alb.tf) registers task interfaces. With `awsvpc`, each task has its own IP. The [service](terraform/ecs.tf) requests two tasks across eligible subnets. This does not guarantee one per zone.

## Failure boundaries

Losing zone A can interrupt outbound service access in both zones. A durable deployment would use redundant zone-local egress. The database subnet group spans two zones, but Single-AZ RDS has no automatic standby. Multi-AZ RDS would reduce that exposure. A /32 limits who can connect without encrypting HTTP. I would add an HTTPS listener and certificate before broader use.

[Credential sequence](docs/secrets-management.md) · [Deployment sequence](README.md#delivery) · [Recovery sequence](docs/backup-restore.md)
