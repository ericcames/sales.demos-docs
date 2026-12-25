# Architecture: Palo Alto firewall

Reference for the presenter: what exists, what runs what, and how long each part
takes.

Links are pinned to commit `0bd182f` of `ericcames/sales.demos`.

---

## The network

```mermaid
flowchart LR
    V["Visitor"] --> O["<b>Outside</b><br/><i>fixed public address</i>"]
    subgraph FW["Palo Alto VM-Series"]
      O --> R{"<b>Security rules</b>"}
      M["<b>Management</b><br/><i>fixed public address</i>"]
    end
    R -->|allowed| W["<b>Web server</b><br/><i>private address only</i>"]
    R -->|no rule| X["Dropped"]
    A["AAP and the presenter"] --> M
```

What is not obvious from the picture:

- **AWS is not what blocks the traffic.** It lets ports 80, 443 and 8080 reach
  the firewall from anywhere, so the firewall's rules make the decision
  ([`firewall.tf`](https://github.com/ericcames/sales.demos/blob/0bd182ff8ef784597737480139435dad5ef806b0/terraform/aws/firewall.tf)).
- **The web server's traffic out also goes through the firewall**, updates
  included.
- **Every demo port is already forwarded.** Opening one takes a single security
  rule.

---

## The three stories

### A change request

```mermaid
flowchart LR
    C{"<b>Check Request</b><br/><i>already allowed?</i>"} -->|no| A{"<b>Approval</b>"} --> R["<b>Add Rule</b><br/><i>and save a backup</i>"] --> P["<b>Prove Access</b>"]
    C -->|yes| S["<b>Stop.</b> Name the rule"]
```

### An attacker

```mermaid
flowchart LR
    T["<b>Raise an Attack Alert</b><br/><i>stands in for a security tool</i>"] --> E["<b>Event-Driven Ansible</b>"] --> C{"<b>Allowed to<br/>block it?</b>"}
    C -->|yes| B["<b>Tag the address</b><br/><i>a standing rule drops it</i>"]
    C -->|no| X["<b>Refuse</b>"]
```

Blocking changes no configuration, so nothing is committed and the next story
does not report it. **A stop or restart of the firewall clears every blocked
address.**

### A manual change

```mermaid
flowchart LR
    C{"<b>Compare with Backup</b><br/><i>anything different?</i>"} -->|yes| A{"<b>Approval</b>"} --> R["<b>Restore Backup</b>"] --> P["<b>Compare again</b>"]
    C -->|no| S["<b>Stop</b>"]
```

- **Backups are commits in a private git repository**, one after each change AAP
  makes, with the reason as the message.
- **Password hashes and keys never appear in the job log.**
- **AAP will not save a backup over a manual change.** Otherwise the change would
  start to look official.

---

## Inputs

| Question | Variable | Choices | Default |
|---|---|---|---|
| Admin address (Day 1) | `firewall_admin_from` | One IPv4 address, or empty | The laptop that last ran `config.yml` |
| Who needs access | `access_from` | One IPv4 address, or `any` | `any` |
| Port | `access_port` | `8080`, `443`, `80` | `8080` |
| Reason | `access_reason` | Text, kept on the rule | `Monitoring team needs the status page` |
| Attacker's address | `attacker_ip` | One public IPv4 address | `203.0.113.66`, which belongs to nobody |

---

## What gets created

| Resource | Purpose |
|---|---|
| One VM-Series firewall, PAN-OS 11.2, Bundle 1, hourly (`m5.xlarge`) | The firewall |
| One RHEL 9 server (`t3.large`) | The app, and a status page on 8080 |
| Two fixed public addresses | The firewall's admin page, and the app |

The admin page and SSH open only to AAP and to one other address.

---

## What AAP holds

| Type | Name |
|---|---|
| Workflow | `Palo Alto Day 1 - 0 Workflow` |
| Workflow | `Palo Alto Day 2 - 0 Firewall Change Request` |
| Workflow | `Palo Alto Day 2 - 0 Undo a Manual Change` |
| Job templates, attacker | `Palo Alto Day 2 - Raise an Attack Alert`, `- Block an Attacker`, `- Unblock an Address` |
| Job templates, other Day 2 | `Palo Alto Day 2 - Gather Facts`, `- Remove Access`, `- Backup`, `- Compare with Backup`, `- Restore Backup` |
| Job templates, running it | `Palo Alto Day 1 - Stop`, `- Start`, `- Teardown` |
| Rulebook activation | `Sales Demos - Block an Attacker` |
| Credentials | `Sales Demos - Palo Alto`, `Sales Demos - Network Backups` |
| Label | `panos` |

`Palo Alto Day 2 - Gather Facts` changes nothing. It shows the firewall's model,
version, serial number, zones, and each rule with how often it was used.

---

## Timing

Measured on sandbox, 2026-12-24 and 2026-12-25.

| Step | Time |
|---|---|
| Day 1 build | 25 to 26 minutes |
| Start, until the app answers | About 3 minutes |
| Stop | Just under 5 minutes |
| Check a change request | 7 seconds |
| Add the rule, commit, save the backup | 91 seconds |
| Alert to block job finished | 6 to 14 seconds after the alert job |
| Unblock | 12 to 14 seconds |
| Compare with the backup | 13 to 16 seconds |
| Put the backup back | 131 seconds |
| Teardown | About 5 minutes |

---

## What does not work yet

- **AWS only.** There is no firewall on OpenShift Virtualization.
- **One firewall, not a pair**, and no Panorama.
- **The undo is all or nothing.** It restores the whole backup.
- **The alert is simulated.** No security tool is connected.
- **Blocks do not expire.** They last until someone unblocks the address or the
  firewall restarts.

---

## Cost and cleanup

| | While it runs | Stopped |
|---|---|---|
| Two servers | About 30 cents an hour | Nothing |
| Palo Alto licence | Hourly; check AWS Marketplace for the current rate | Expected to stop with the server; confirm on your bill |
| Disks and two addresses | About 2 cents an hour | About 2 cents an hour |

**`Palo Alto Day 1 - Stop`** runs every evening: 6:05 PM and 10:05 PM Phoenix time
on sandbox, 6:05 PM on demo. Nothing starts it again but
**`Palo Alto Day 1 - Start`**. The addresses do not change.

The nightly teardown leaves this demo alone. **`Palo Alto Day 1 - Teardown`**
removes it all. **Run it before the OpenShift cluster expires**, because the
cluster holds the only record of what to remove.
