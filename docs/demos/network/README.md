# Network

Demos where Ansible changes network devices, and shows who approved the change.
The Network Lab runs on Azure, the other two on AWS.

## Start here

| Demo | What it shows |
|---|---|
| [Network Lab](netlab/README.md) | Cisco, Arista and Juniper devices, one playbook. Read, report and back up, without changing anything |
| [Your first network change](netlab/first-change/README.md) | The next step, in the same lab: a small change, then drift found and fixed after an approval |

## Routers

| Page | What it is |
|---|---|
| [Cisco](routers/cisco/README.md) | `rtr1` in the Network Lab: what a router is, and how to log in |

## Switches

| Page | What it is |
|---|---|
| [Arista](switches/arista/README.md) | `rtr2` and `rtr4` in the Network Lab |

## Firewalls

| Demo | What it shows |
|---|---|
| [Juniper](firewalls/juniper/README.md) | `rtr3` in the Network Lab |
| [Palo Alto Firewall](firewalls/panos/README.md) | A web server behind a firewall. Access changes ask for approval first, and an attacker's address is blocked in seconds |

## Load balancers

| Demo | What it shows |
|---|---|
| [F5 Load Balancer](load-balancers/f5/README.md) | Two web servers behind a BIG-IP. Ansible patches the servers while the app stays up |

## Before you build

Length and status are in the [demo list](../README.md#use-cases).

Your RHDP order must include the cloud a demo runs on. The
[network MCP plan](../../plan/network-mcp-plan.md) covers what is being
considered for AI-assisted network work.
