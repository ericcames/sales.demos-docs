# Architecture: Your first network change

What this demo adds to the [Network Lab](../architecture.md). The lab, the devices
and the execution node are the same.

Links are pinned to commit `456e132` of `ericcames/sales.demos`.

---

## One standard, one playbook

```mermaid
flowchart LR
    S["<b>The standard</b><br/><i>one time server</i>"] --> P["<b>One playbook</b>"]
    P -->|check| C["Shows the commands<br/><i>changes nothing</i>"]
    P -->|fix| F["Sends those commands"]
```

- The standard is written once, in
  [`group_vars/network/main.yml`](https://github.com/ericcames/sales.demos/blob/456e1329c1472d6b7d0750dce4cdbbe1fd5aaf6f/playbooks/group_vars/network/main.yml).
- The check and the fix are
  [the same task](https://github.com/ericcames/sales.demos/blob/456e1329c1472d6b7d0750dce4cdbbe1fd5aaf6f/playbooks/netlab_standards.yml),
  so the fix sends exactly what the check showed.
- **Drift does not fail the check.** Failing to read a device does.

---

## The workflow

```mermaid
flowchart LR
    A["Check"] --> B{"Drift?"}
    B -->|no| Z["Done, nobody asked"]
    B -->|yes| O["Open<br/>incident"] --> Y["<b>Approval</b>"]
    Y -->|rejected| X["Nothing changes"]
    Y -->|approved| F["Fix"] --> P["Prove"] --> K["Close<br/>incident"] --> G["Backup"]
```

**Prove** is the same check again, set to fail if the device still differs. So the
incident closes only when the device matches.

---

## Inputs

| Question | Variable | Default |
|---|---|---|
| Which device (the workflow) | `target_host` | `rtr1`. Also `rtr2` and `rtr4` |
| Your line in the login message (Set Banner) | `banner_text` | *Managed by Ansible. Changes made by hand will be found.* |

---

## What AAP and Automation Orchestrator hold

| Type | Name |
|---|---|
| Workflow, in Automation Orchestrator | `Network Lab Day 2 - Fix Drift (as code)` |
| Job templates that only read | `Network Lab Day 2 - Check Standards`, `- Prove Standards` |
| Job templates that change a device | `Network Lab Day 2 - Set Banner`, `- Fix Standards` |
| Incident steps | `Network Lab Day 2 - Open Incident`, `- Close Incident` |

---

## Timing

Measured on sandbox, 2026-12-31.

| Step | Time |
|---|---|
| Check Standards, three devices | 17 seconds |
| Check Standards, one device | 8 seconds |
| Set Banner | 11 seconds |
| The workflow with no drift, start to finish | 11 seconds |
| From approval to a saved backup | About 50 seconds |

---

## What does not work yet

- **The Juniper (`rtr3`) is not covered.** The check says so each time.
- **ServiceNow is not connected.** The incident steps say what they would record
  ([sales.demos#243](https://github.com/ericcames/sales.demos/issues/243)).
- **Nothing starts the workflow by itself**
  ([sales.demos#1084](https://github.com/ericcames/sales.demos/issues/1084)).
- **Changes do not survive a stop.** The devices always start from their original
  configurations, which match the standard.
