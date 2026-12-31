# Network

Demos where Ansible changes network devices, and shows who approved the change.
Both run on AWS.

## Firewalls

| Demo | What it shows |
|---|---|
| [Palo Alto Firewall](firewalls/panos/README.md) | A web server behind a firewall. Access changes ask for approval first, and an attacker's address is blocked in seconds |

## Load balancers

| Demo | What it shows |
|---|---|
| [F5 Load Balancer](load-balancers/f5/README.md) | Two web servers behind a BIG-IP. Ansible patches the servers while the app stays up |

## Before you build

Length and status are in the [demo list](../README.md#use-cases).

Building on AWS needs an RHDP order that includes an AWS environment. The
[network MCP plan](../../plan/network-mcp-plan.md) covers what is being
considered for AI-assisted network work.
