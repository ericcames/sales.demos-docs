# Architecture: Patch servers behind an F5

Reference for the presenter: what exists, what builds what, and how long each
part takes.

Links are pinned to commit `18e2df3` of `ericcames/sales.demos`.

---

## The flow

### Day 1: build it

```mermaid
flowchart LR
    P["<b>Provision</b><br/><i>Terraform: 2 servers, 1 BIG-IP</i>"] --> R["<b>Register</b>"] --> C["<b>Configure</b><br/><i>web servers</i>"] --> D
    P --> W["<b>Set admin password</b><br/><i>over SSH</i>"] --> D["<b>F5 Day 2 - Deploy Web App</b>"]
```

### Day 2: deploy the app

```mermaid
flowchart LR
    CE["Certificate"] --> S["Client SSL profile"] --> V["<b>Virtual server</b>"] --> K["Check"]
    T["TCP profile"] --> V
    H["HTTP profile"] --> V
    PO["Pool and members"] --> V
```

`F5 Day 2 - Remove Web App` runs the same templates in reverse.

### Day 2: patch the servers

```mermaid
flowchart TD
    A["<b>Check</b><br/><i>both servers answer</i>"] --> B{"<b>Approval</b>"} --> O
    subgraph each["For each server, one at a time"]
      O["Out of the pool"] --> F["Connections finish"] --> U["Every update, then reboot"] --> HC{"Healthy?"}
      HC -->|yes| I["Back in the pool"]
    end
    HC -->|no| X["<b>Stop.</b> It stays out<br/><i>no other server is touched</i>"]
    I --> Z["<b>Check</b>"]
```

What is not obvious from the graphs:

- **"Out of the pool" means disabled, not forced offline.** Both stop new
  visits. The BIG-IP keeps health-checking a disabled member, so its verdict is
  known before visitors are sent back.
- **A server already out of the pool is patched first**, while the others carry
  the app. That is how a second run repairs a failed first one.
- **RHEL decides whether a reboot is needed**, through `dnf needs-restarting -r`.
  The survey can force one.
- **Pool members use private addresses.** The BIG-IP is in the same AWS network.
  Their names are the AWS public names, the same as in the AAP inventory.
- **AWS opens the web ports last.** A booting BIG-IP serves its admin login on
  443 for about a minute before moving it to 8443. Terraform waits for that move
  before opening 80 and 443
  ([`bigip.tf`](https://github.com/ericcames/sales.demos/blob/18e2df39bcfccb8d50f78fe6da50075a6035e692/terraform/aws/bigip.tf)).

---

## Inputs

| Question | Variable | Choices | Default |
|---|---|---|---|
| App name | `app_name` | Letters, digits, underscores | `cool_app` |
| Admin address (Day 1) | `bigip_admin_from` | One IPv4 address, or empty | The laptop that last ran `config.yml` |
| Reboot (patching) | `patch_reboot` | `when needed`, `always` | `when needed` |

---

## What gets created

| Resource | Purpose |
|---|---|
| Two RHEL 9 servers (`t3.large`) | The app |
| One BIG-IP 17.5.1, Good 1 Gbps, hourly (`m5.xlarge`) | The load balancer |
| Virtual server on 443, and a redirect from 80 | The app's address |
| Pool, client SSL, TCP and HTTP profiles, self-signed certificate | What the virtual server uses |

The admin page (8443) and SSH on the BIG-IP open only to AAP and to one other
address. The app is open to everyone.

---

## What AAP holds

| Type | Name |
|---|---|
| Workflow | `F5 Day 1 - 0 Workflow` |
| Workflow | `F5 Day 2 - 0 Rolling Patching` |
| Workflow | `F5 Day 2 - Deploy Web App`, `F5 Day 2 - Remove Web App` |
| Job templates | `F5 Day 1 - 1 Provision` to `F5 Day 1 - 9 Check`, `F5 Day 2 - 1 Rolling Patch`, `F5 Day 2 - Gather Facts`, `F5 Day 1 - Teardown` |
| Credential | `Sales Demos - BIG-IP` |
| Label | `f5` |

[`F5 Day 2 - Gather Facts`](https://github.com/ericcames/sales.demos/blob/1236b7e6acc7d90c5d9902151fbe779feb4a2430/playbooks/f5_facts.yml)
changes nothing. It shows the BIG-IP's version, platform, serial number and MAC
address, then each virtual server, and whether each server in the pool is
healthy and taking traffic.

---

## Timing

Measured on sandbox, 2026-12-23.

| Step | Time |
|---|---|
| Day 1 build | 13 minutes |
| Remove Web App | 45 to 51 seconds |
| Deploy Web App | 76 to 77 seconds |
| Rolling patch, both servers: 114 packages each, both rebooted | 5 min 30 s |
| Rolling patch, nothing to install | About 75 seconds |
| Teardown | 86 to 89 seconds |

| Patching test | Requests | Failed |
|---|---|---|
| Both servers patched and rebooted | 799 | 0 |
| Health check failed on purpose; server stayed out | 265 | 0 |
| Run again; server back in the pool | 167 | 0 |
| Second server already out; patched first | 163 | 0 |

---

## What does not work yet

- **AWS only.** There is no BIG-IP on OpenShift Virtualization.
- **One BIG-IP, not a high-availability pair.** Upgrading the BIG-IP itself is
  not shown.
- **No rollback.** A server that fails after patching stays out of the pool until
  someone fixes it.
- **The approver does not see the list of updates.**
- **The patching workflow will not start while a server is out of the pool**,
  because its first check needs both. Launch `F5 Day 2 - 1 Rolling Patch`
  directly.

---

## Cleanup

| Destroyed | Preserved |
|---|---|
| The BIG-IP, both servers, their AWS network, and their AAP hosts | The AAP templates, workflows and credentials |

Launch **`F5 Day 1 - Teardown`**. On sandbox, the nightly AWS teardown (6:30 PM
and 10:30 PM Phoenix time) covers it too.
