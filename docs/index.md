# Sales Demos Documentation

Talk tracks, run sheets, architecture guides, and design plans for the
[sales.demos](https://github.com/ericcames/sales.demos) automation platform.

## For pre-sales engineers

### Who is in the room?

| They are | Start with | Then, if there is time |
|---|---|---|
| **Linux administrators** | [OpenShift Virtualization](demos/virtualization/openshift-virtualization/README.md) | [Identity](demos/identity/idm/README.md), [Drift Remediation](demos/drift-remediation/README.md) |
| **Windows administrators** | [OpenShift Virtualization, Windows run sheet](demos/virtualization/openshift-virtualization/run-sheet-windows.md) | [Identity with Active Directory](demos/identity/idm/README.md) |
| **Cloud and platform engineers** | [Terraform and Ansible, together](demos/virtualization/terraform/README.md) | [Observability](demos/observability/grafana/README.md) |
| **Network teams** | [Network Lab](demos/network/netlab/README.md) | [F5 Load Balancer](demos/network/load-balancers/f5/README.md), [Palo Alto Firewall](demos/network/firewalls/panos/README.md) |
| **Security and compliance** | [Policy as Code](demos/policy-as-code/README.md) | [Drift Remediation](demos/drift-remediation/README.md), [Palo Alto Firewall](demos/network/firewalls/panos/README.md) |
| **Automation leads** | [Automation Orchestrator](demos/automation-orchestrator/README.md) | [Private Automation Hub](demos/private-automation-hub/README.md), [MCP Servers](demos/mcp-servers/README.md) |
| **Edge and remote sites** | [Single Node OpenShift](demos/edge-sno/README.md) | |

Some demos are still drafts. The [demo list](demos/README.md#use-cases) shows the
length and status of all of them.

### What each demo has


- **Run sheet** — the page you hold while presenting (minute markers, exact
  commands, recovery moves)
- **Talk track** — the narrative you read once the week before
- **Architecture** — the moving parts, timing, and object inventory
- **Objections** — what the audience asks, answered honestly

## For builders

New here? [Start here](reference/start-here.md) covers your first day, how a change
gets made, and the rules that matter.

We develop on **Ansible Product Demos**, a catalog item in the Red Hat Demo
Platform.
[See which tile to order](reference/environments.md#where-sandbox-and-demo-come-from).

The [Design Plans](plan/README.md) tab has the engineering plans behind each use
case — the research, the decisions, and the phase plan.

The **Image Factory** tab covers where the hardened RHEL and Windows images
come from, the compliance evidence behind them, and
[how the pipeline extends to another OS, benchmark or hypervisor](image-factory/extending.md).

## Links

| Resource | Description |
|---|---|
| [sales.demos](https://github.com/ericcames/sales.demos) | The automation code — playbooks, inventory, skills |
| [sales.demos-docs](https://github.com/ericcames/sales.demos-docs) | This repo — the markdown source for this site |
| [Preview of the new site](https://ericcames.github.io/sales.demos-docs/zensical/) | These same pages built with Zensical, which is planned to replace MkDocs ([#231](https://github.com/ericcames/sales.demos-docs/issues/231)) |
| [image.builder.pipeline](https://github.com/ericcames/image.builder.pipeline) | The [image factory](image-factory/README.md) — CIS-hardened RHEL and Windows images, plus the evidence |
| [Sales Demos (Google Drive)](https://drive.google.com/drive/folders/1Me_blEFV-xHUyZeL48F0GjCyWl3_KSxG) | Marketing content — key messages, Gemini prompts, Red Hat product links |
