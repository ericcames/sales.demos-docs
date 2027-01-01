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
    Y -->|rejected| X["Nothing is sent.<br/>Incident stays open"]
    Y -->|approved| F["Fix"] --> P["Prove"] --> K["Close<br/>incident"] --> G["Backup"]
```

**Prove** is the same check again, set to fail if the device still differs. So the
incident closes only when the device matches.

### The ServiceNow incident

- It needs `servicenow_host`, `servicenow_username` and `servicenow_password` in
  the encrypted secrets file. **Without them the incident steps skip.**
- If ServiceNow does not answer, the step says so and the repair goes on.
- The instance is shared, so every incident carries a marker, and
  [the playbook](https://github.com/ericcames/sales.demos/blob/4968e2f8b2daf0e0f50f3afcf84a33da314a1da7/playbooks/netlab_incident.yml)
  refuses to change one without it.
- It is filed under Network, for the group *Ansible West Tigers*.

---

## Inputs

| Question | Variable | Default |
|---|---|---|
| Which device (the workflow) | `target_host` | `rtr1`. Also `rtr2` and `rtr4` |
| Which devices (Set Banner) | the limit | `rtr1`. Also `rtr2`, `rtr3`, `rtr4`, a list such as `rtr1,rtr3`, or `network` for all four |
| Your line in the login message (Set Banner) | `banner_text` | *Managed by Ansible. Changes made by hand will be found.* |

---

## What AAP and Automation Orchestrator hold

| Type | Name |
|---|---|
| Workflow, in Automation Orchestrator | `Network Lab Day 2 - Fix Drift (as code)` |
| Job templates that only read | `Network Lab Day 2 - Check Standards`, `- Prove Standards` |
| Job templates that change a device | `Network Lab Day 2 - Set Banner`, `- Fix Standards` |
| Incident steps | `Network Lab Day 2 - Open Incident`, `- Close Incident`, `- Note Rejection` |

---

## Timing

Measured on sandbox, 2026-12-31.

| Step | Time |
|---|---|
| Check Standards, three devices | 17 seconds |
| Check Standards, one device | 8 seconds |
| Set Banner, one device | 7 to 11 seconds |
| Set Banner, all four | 16 seconds, when nothing needs changing |
| The workflow with no drift, start to finish | 11 seconds |
| From approval to a saved backup | About 50 seconds |

---

## What does not work yet

- **The Juniper (`rtr3`) is not covered.** The check says so each time.
- **ServiceNow gets an incident, not a change request.** Requests and the CMDB are
  separate work ([sales.demos#243](https://github.com/ericcames/sales.demos/issues/243)).
- **Nothing starts the workflow by itself**
  ([sales.demos#1084](https://github.com/ericcames/sales.demos/issues/1084)).
- **Changes do not survive a stop.** The devices always start from their original
  configurations, which match the standard.
