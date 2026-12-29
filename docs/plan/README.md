# Design Plans

Why each part of the automation is built the way it is: what we measured, what we
decided, and what we changed our minds about.

**These are for people building or changing the automation.** To present a demo, go
to [Demos](../demos/README.md) instead.

| Plan | What it covers |
|---|---|
| [OpenShift Virtualization](ocpvirt-demo-plan.md) | Running VMs on the RHDP cluster: Terraform, golden images, sizes, and the Linux and Windows workflows |
| [Private Automation Hub](pah-plan.md) | Filling the hub from git, and pointing AAP at a curated repository |
| [Grafana Cloud](grafana-plan.md) | Sending metrics and logs to Grafana Cloud, with dashboards and alerts as code |
| [Network MCP](network-mcp-plan.md) | Options for giving an AI assistant context about Cisco, Palo Alto and Aruba. Three decisions are still open |
| [Automation Orchestrator](automation-orchestrator-plan.md) | Installing and configuring it, and keeping its workflows as code |
| [Platform Add-ons](platform-addons-plan.md) | The MCP servers for OpenShift and AAP. Written for someone new to MCP |
| [Identity Management (IdM)](idm-plan.md) | IdM and Active Directory as code, joining servers, and signing in to AAP |

A plan is a record of the time it was written. Later corrections are marked in
place, so read the notes around a decision before you rely on it.

For rules that apply across the whole repo, and the history behind them, see
[Conventions rationale](../reference/conventions-rationale.md).
