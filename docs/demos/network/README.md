# Network

Demos where Ansible changes network devices, and shows who approved the change.
The F5 and Palo Alto demos run on AWS.

| Demo | What it shows |
|---|---|
| [F5: start read-only](f5-read-only/README.md) | A slide deck for a network team new to automation. Every job only reads the BIG-IP |
| [F5 Load Balancer](f5/README.md) | Two web servers behind a BIG-IP. Ansible patches the servers while the app stays up |
| [Palo Alto Firewall](panos/README.md) | A web server behind a firewall. Access changes ask for approval first, and an attacker's address is blocked in seconds |

Length and status are in the [demo list](../README.md#use-cases).

Building on AWS needs an RHDP order that includes an AWS environment. The
[network MCP plan](../../plan/network-mcp-plan.md) covers what is being
considered for AI-assisted network work.
