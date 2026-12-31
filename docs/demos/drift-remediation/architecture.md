# Architecture — Drift Remediation

Reference for the presenter. What exists, what starts what, and how long each
part takes.

---

## The flow

```mermaid
flowchart TD
    B["<b>setenforce 0</b><br/>on the Linux VM"] --> A["<b>auditd</b><br/>reporter script on the VM"]
    A -->|"webhook, or event stream from AWS"| E["<b>Event-Driven Ansible</b><br/>Sales Demos - Drift Remediation"]
    E --> L["<b>AAP job</b><br/>Linux Day 2 - Trigger AO Remediation"]
    L -->|starts the AO workflow| G["<b>gather</b><br/>Linux Day 2 - Gather Facts"]
    G --> D["<b>decide</b><br/>AI: a reason and a template name"]
    D --> C{"<b>drift_check</b><br/>is it the one allowed fix?"}
    C -->|True| P[/"<b>security_approval</b><br/>named approver"/]
    C -.->|"False: run ends"| X1(["done"])
    P -->|Approved| F["<b>remediate</b><br/>Linux Day 2 - Fix SELinux"]
    P -.->|"Rejected, or 24 h pass: run ends"| X2(["done"])
    F --> V["<b>verify</b><br/>Linux Day 2 - Gather Facts"]
```

- **The break starts everything.** There is no button to press afterwards.
- **EDA can only start an AAP job,** so a small launcher job starts the AO
  workflow.
- **The check after the AI is not AI.** `drift_check` compares the template
  name with the one name allowed.
- **A run touches one server.** The event names the server that reported, and
  gather, fix and verify are limited to it. The approval names it too.
- **`gather` and `verify` don't notify EDA.** They used to, and one break
  started three runs
  ([sales.demos#804](https://github.com/ericcames/sales.demos/issues/804)).
- **`verify` reports, it doesn't judge.** It gathers the facts again so you can
  see the result. It doesn't fail the run if SELinux is still off.

---

## How the server notices, and tells EDA

Nothing polls the server. The server sends the event itself, using **auditd**,
the audit service that is already part of RHEL.

```mermaid
sequenceDiagram
    participant U as Someone on the server
    participant K as Linux kernel
    participant A as auditd
    participant S as eda-drift-reporter.sh
    participant E as Event-Driven Ansible
    U->>K: setenforce 0
    K->>A: audit record: MAC_STATUS enforcing=0
    A->>A: writes it to audit.log
    A->>S: passes the same record to the script
    S->>E: HTTP POST: has_investigate = true
    E->>E: rule matches, launches the AAP job
```

**1. The kernel records it.** Changing the SELinux mode always produces a
`MAC_STATUS` audit record. No audit rule is needed: `auditctl -l` on the demo VM
says `No rules`. This is a real one from sandbox:

```text
type=MAC_STATUS msg=audit(1798041097.245:4366): enforcing=0 old_enforcing=1
auid=1000 ses=39 enabled=1 old-enabled=1 lsm=selinux res=1 AUID="cloud-user"
```

`enforcing=0 old_enforcing=1` is the change. `AUID` is the login that made it.

**2. auditd passes it to a script.** A small plugin file tells auditd to start
the script and send it every audit record as it happens. The script runs all the
time as a child of auditd, so there is no timer and no delay.

| File on the server | Job |
|---|---|
| `/etc/audit/plugins.d/eda-drift-reporter.conf` | Tells auditd to run the script |
| `/usr/local/bin/eda-drift-reporter.sh` | Picks out the one record that matters, and calls EDA |

**3. The script calls EDA.** It ignores everything except `MAC_STATUS` with
`enforcing=0`. For that one it sends a web request with `curl`:

```json
{"has_investigate": true, "host": "ec2-3-84-67-159.compute-1.amazonaws.com"}
```

`host` is the server's name in AAP. The launcher job starts a run only if AAP
has that server in its `linuxweb` group.

Switching SELinux back **on** is `enforcing=1`. The script skips it, so the fix
doesn't set off the alarm again.

**4. EDA decides what to do.** The rulebook's one rule says: if `has_investigate` is true, launch
`Linux Day 2 - Trigger AO Remediation`.

### OpenShift or AWS

An OpenShift server and an AWS server can run side by side. Only the way in to
EDA differs:

| | OpenShift Virtualization | AWS EC2 |
|---|---|---|
| **Calls** | EDA's webhook, port 5000, inside the cluster | An AAP **event stream**, at AAP's public HTTPS address |
| **Proves who it is** | It doesn't. The port is only reachable inside the cluster | A token. A wrong one gets a 403 |
| **Rulebook activation** | `Sales Demos - Drift Remediation` | `Sales Demos - Drift Remediation (event stream)` |
| **Needs** | Nothing extra | `eda_event_stream_token` in the vault, then [`/sales-demos-config`](https://github.com/ericcames/sales.demos/blob/main/.claude/skills/sales-demos-config/SKILL.md), before the server is configured |

Both activations use the same rulebook. The token is in
`/etc/audit/eda-drift-reporter.header`, which only root can read.

### Where it comes from

**Linux Day 1 - 3 Configure** installs both files and restarts auditd. A VM that
hasn't finished that step can't report anything. The source:

- [`eda-drift-reporter.sh.j2`](https://github.com/ericcames/sales.demos/blob/main/playbooks/roles/linux_configure/templates/eda-drift-reporter.sh.j2) — the script
- [`eda-drift-reporter.conf.j2`](https://github.com/ericcames/sales.demos/blob/main/playbooks/roles/linux_configure/templates/eda-drift-reporter.conf.j2) — the auditd plugin
- [`drift_remediation.yml`](https://github.com/ericcames/sales.demos/blob/main/rulebooks/drift_remediation.yml) — the EDA rule

### Show it on the server

```bash
sudo cat /usr/local/bin/eda-drift-reporter.sh        # the whole script
ps -ef | grep '[e]da-drift-reporter'                 # running under auditd
sudo grep MAC_STATUS /var/log/audit/audit.log | tail -1   # the last change
```

### Limits worth knowing

- **It sends once.** If EDA doesn't answer within 5 seconds, the event is lost.
  The record stays in `audit.log`, but nothing sends it again.
- **Root can switch it off.** Someone with root could stop the script before
  changing SELinux. It catches mistakes, not a determined attacker.
- **Inside the cluster, the request has no password.** That listener is only
  reachable from inside the cluster. From AWS, it needs the token.

---

## What the AI sees and returns

| | |
|---|---|
| **Sees** | A short summary of the server's facts: host name, OS version, size, network addresses, SELinux mode, golden image. Also the baseline, and the allowed fix |
| **Returns** | `template`, a job template name or `none`, and `reason`, one short explanation |
| **Can run** | Nothing. This step has no tools |
| **Model** | `llama-scout-17b` on LiteMaaS, Red Hat Demo Platform's shared model service, **outside** the demo cluster |

---

## What AAP and AO hold

| Where | Type | Name |
|---|---|---|
| AAP | Rulebook activation | `Sales Demos - Drift Remediation` |
| AAP | Rulebook activation | `Sales Demos - Drift Remediation (event stream)`, for servers on AWS |
| AAP | Event stream | `Sales Demos - Drift Reports` |
| AAP | Job template | `Linux Day 2 - Trigger AO Remediation` (EDA's launcher) |
| AAP | Job template | `Linux Day 2 - Gather Facts` |
| AAP | Job template | `Linux Day 2 - Fix SELinux` |
| AAP | Host group | `linuxweb`, in the `Sales Demo VMs` inventory |
| AO | Workflow | `Linux Day 2 - Drift Remediation (as code)` |
| AO | Integration | `LiteMaaS` |

AAP also has a workflow called `Linux Day 2 - Drift Remediation`. It is an
older version without AO, and this demo doesn't use it.

---

## Timing

Measured on sandbox, 2026-12-23. The step times are from one approved run on
`llama-scout-17b`.

| Step | Time |
|---|---|
| Break → EDA reacts | About 1 s |
| Break → AO run starts | 9 to 17 s, over four runs |
| `gather` | 17 s |
| `decide` | 8 s |
| **Break → approval on screen** | **32 s and 44 s**, over two runs |
| `security_approval` | As long as you talk. 89 s that day |
| `remediate` | 12 s |
| `verify` | 17 s |
| **AO run, start to finish** | **2 m 25 s**, about 56 s of it automation |

A second approved run that day took 17 s, 2 s, 11 s and 17 s for the same four
automated steps. The AI step varies the most.

![The second run, with the time for each step](../../images/drift-run-complete.png)

Building the VM took **13 minutes** on OpenShift and **9.5 minutes** on AWS,
including patches and a compliance scan.

An approved run on AWS the same day took 17 s, 9 s, 12 s and 17 s for the four
automated steps, about the same as on OpenShift.

---

## What does not work yet

| Limit | What it means |
|---|---|
| Only SELinux going permissive is reported | Other drift is found only when someone gathers facts |
| One fix is allowed | Adding another means changing the workflow, not only the prompt |
| **Run** in AO works on every Linux VM | Nobody reported a server, so the workflow uses the whole `linuxweb` group. Start it by breaking a server instead |
| Approvers are named people | The environment's AAP admin user, and the names in `ao_approvers`. AAP groups are not mapped into AO |

---

## Cleanup

Nothing is created, so there is nothing to remove. Leave the VM with SELinux
enforcing: **Linux Day 2 - Fix SELinux** does that at any time.
