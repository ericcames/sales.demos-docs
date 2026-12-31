# Run sheet — Drift Remediation

**This is the page you hold while presenting.** The narrative behind each beat,
with the actual words, is in [`talk-track.md`](talk-track.md) — rehearse from
that, present from this.

| | |
|---|---|
| **Length** | 15 minutes (10 + 5 for questions) |
| **Audience** | Automation leads and security teams |
| **Needs an environment?** | **Yes** — a Linux demo VM, EDA, AO and a model |
| **Assets** | The VM's facts page, a terminal, AO. Backup screenshots are in the [talk track](talk-track.md) |
| **Rehearsed** | The automation, end to end on sandbox, 2026-12-23. **Not yet delivered out loud** |

---

## Before you start (20 minutes)

1. **Have a Linux VM.** If there isn't one, launch **Linux Day 1 - 0 Workflow**
   and allow 15 minutes. Pick AWS or OpenShift there; the demo is the same.
   VMs are removed at **6 PM and 10 PM Phoenix time**, and AWS ones at
   **6:30 PM and 10:30 PM**.
2. **Prove every link.** This takes about 30 seconds and changes nothing:

    ```bash
    ./utilities/run-playbook.sh playbooks/ao_rehearse_drift.yml \
      --limit sandbox -e target_env=sandbox
    ```

    It must say **PASSED**. If it doesn't, its message names the fix. With more
    than one Linux VM running, it lists them. Pick one by adding
    `-e ao_rehearse_drift_host=<name>`.

3. **Get the SSH command** from the output of the **Linux Day 1 - 1 Provision**
   job. Log in, and leave the terminal ready.
4. Open these in tabs:
    1. The VM's page, at `/facts.html`
    2. AO, signed in through AAP, on the **Linux Day 2 - Drift Remediation (as code)** workflow's executions
    3. AAP → **Jobs**
5. **Don't break anything yet.** The break starts the demo.

---

## The arc

| Time | Beat | On screen |
|---|---|---|
| 0–2 | The question | Facts page: SELinux `enforcing` |
| 2–3 | Break it | Terminal: `sudo setenforce 0` |
| 3–5 | Nobody pressed a button | AO: the run has started by itself |
| 5–7 | The AI proposes, you approve | AO: the `decide` answer, then the approval |
| 7–8 | The fix is yours | AO finishing, then the AAP job |
| 8–9 | The honest bits | (conversation, no screen) |
| 9–10 | Close | Facts page: SELinux `enforcing` again |

---

## 0–2 · The question

**Facts page.** Point at **SELinux: enforcing**.

> **"Everyone is being asked to put AI into operations. The question I hear is:
> what is it allowed to do on its own? Here is one answer."**

---

## 2–3 · Break it

**Terminal.** Run it **once**:

```bash
sudo setenforce 0
```

> **"Someone is troubleshooting at 2 AM. They switch off a security control to
> see if it helps, and they forget to switch it back on."**

---

## 3–5 · Nobody pressed a button

**AO.** Open the new run. It appears about 10 seconds after the break.

> **"I didn't start this. The server reported it."**

**Optional, for a technical room.** Show how the server knew, in the terminal:

```bash
sudo grep MAC_STATUS /var/log/audit/audit.log | tail -1
```

> **"That's the server's own audit record. One small script passes it on."**

Point at `gather`: an ordinary AAP job, collecting facts. Talk here for
**about 30 seconds** while it reaches the approval.

---

## 5–7 · The AI proposes, you approve

1. Click **decide**. Show the two things it returned: a **reason** and a
   **template name**.
2. **Review approval.** Read the AI's sentence out loud.

> **"It can't run anything. It can only put a name on a form. If that name isn't
> the one fix we've allowed, the run ends right here."**

3. **Stop talking for a moment.** Then **Approve** → **Submit decision**.

---

## 7–8 · The fix is yours

**AO:** `remediate` (12 s), then `verify` (17 s). Open the job in AAP.

> **"That's an ordinary job template. You could have launched it by hand
> yesterday. The AI didn't write it, and it didn't run it."**

---

## 8–9 · The honest bits

No screen. Pick **two**:

1. **It watches for one thing:** SELinux being switched to permissive.
2. **An `if` statement could make this decision.** The AI earns its place when
   the list of checks grows and people need the reason in plain words.
3. **The model matters.** One model we tried returned answers AO refused. The
   run failed, and nothing on the server was changed.

---

## Landing it

**Facts page**, refreshed: SELinux `enforcing`, and the change is on the
record.

> **"The AI proposed, a person decided, and AAP did the work."**

Pick **one** question:

- *"Which fix would you let AI propose first?"* — automation leads
- *"Who should be the person approving?"* — security teams

---

## Running it live

Every beat above **is** live.

- **Break it once.** A second `setenforce 0` starts a second run.
- **Never launch `Linux Day 2 - Trigger AO Remediation` yourself.** EDA does
  that. Launching it as well gives you two runs.
- **To rehearse without a terminal,** add `-e ao_rehearse_drift_run=true` to
  the preflight command. It breaks SELinux once and waits for the approval.

**Keep the [talk track](talk-track.md) open in a tab.** It has a screenshot for
each beat. If a run stalls, don't debug in front of them. Switch to the tab and
carry on.

### Recovery moves

| Symptom | Move |
|---|---|
| No run appears within 30 s | In AAP → **Jobs**, look for `Linux Day 2 - Trigger AO Remediation`. If it isn't there, open the workflow in AO and choose **Run**. Say EDA normally does this |
| `decide` fails | Say so: *"the AI's answer was refused, and nothing ran"*. Launch **Linux Day 2 - Fix SELinux** in AAP. Afterwards run the preflight, which names the model problem |
| The run ends without asking | The server was already compliant. Check that `getenforce` says `Permissive` |
| Two runs appear | SELinux was switched off twice. Approve one and reject the other |
| You can't approve | Only a named approver can. Sign in through AAP as one of [these people](../network/netlab/first-change/run-sheet.md#who-can-approve) |

More causes and fixes:
[Orchestrator troubleshooting](../automation-orchestrator/troubleshooting.md).

### Afterwards

Check that `getenforce` says `Enforcing`. If you rejected the run or never
approved it, launch **Linux Day 2 - Fix SELinux**.
