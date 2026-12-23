# Architecture — Drift Remediation

Reference for the presenter. What exists, what starts what, and how long each
part takes.

---

## The flow

```mermaid
flowchart TD
    B["<b>setenforce 0</b><br/>on the Linux VM"] --> A["<b>auditd</b><br/>reporter script on the VM"]
    A -->|webhook| E["<b>Event-Driven Ansible</b><br/>Sales Demos - Drift Remediation"]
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
- **`gather` and `verify` don't notify EDA.** They used to, and one break
  started three runs
  ([sales.demos#804](https://github.com/ericcames/sales.demos/issues/804)).
- **`verify` reports, it doesn't judge.** It gathers the facts again so you can
  see the result. It doesn't fail the run if SELinux is still off.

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

Building the VM took **13 minutes**, including patches and a compliance scan.

---

## What does not work yet

| Limit | What it means |
|---|---|
| Only SELinux going permissive is reported | Other drift is found only when someone gathers facts |
| One fix is allowed | Adding another means changing the workflow, not only the prompt |
| The fix runs on the whole `linuxweb` group | The event names the server, but the workflow doesn't use it. The demo keeps one VM in the group |
| One named approver | It is the environment's AAP admin user. AAP groups are not mapped into AO |

---

## Cleanup

Nothing is created, so there is nothing to remove. Leave the VM with SELinux
enforcing: **Linux Day 2 - Fix SELinux** does that at any time.
