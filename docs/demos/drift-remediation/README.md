# Demo: Drift Remediation

**Start here.** A customer watches someone switch off SELinux on a Linux
server. The server reports it, an AI model reads the facts and proposes a fix,
a named person approves, and AAP puts it right. The fix is an ordinary job
template that already existed.

| | |
|---|---|
| **Length** | 15 minutes (10 + 5 for questions) |
| **Audience** | Automation leads and security teams who are being asked to use AI in operations |
| **Reader** | The Ansible pre-sales engineer presenting it |
| **Needs a live environment?** | **Yes** — a Linux demo VM, Event-Driven Ansible, Automation Orchestrator (AO) and a model |
| **Status** | **Draft** — the automation is rehearsed end to end on sandbox, 2026-12-23; the spoken track is not |

---

## The four documents

| File | Read it when |
|---|---|
| [`run-sheet.md`](run-sheet.md) | **While presenting.** Minute markers, what is on screen, exact commands, recovery moves |
| [`talk-track.md`](talk-track.md) | **While rehearsing.** The narrative and the actual words, beat by beat |
| [`architecture.md`](architecture.md) | **When asked "how does that work".** The moving parts, the timing table |
| [`objections.md`](objections.md) | **Before you go in.** What this audience asks, answered from the code |

Present from the run sheet. Rehearse from the talk track. The other two are
reference.

---

## The 60-second version

1. Someone runs `setenforce 0` on a Linux server. SELinux stops enforcing.
2. The server's own audit service reports it, and Event-Driven Ansible reacts
   in about a second.
3. An AO workflow gathers the server's facts through AAP.
4. An AI model compares them with the baseline, and answers with a reason and
   the name of one job template.
5. The run stops. A named person reads the reason, then approves or rejects.
6. AAP runs **Linux Day 2 - Fix SELinux**, then gathers the facts again.

The approval is on screen **32 to 44 seconds** after the break. Once approved,
the fix and the second look at the facts take about **30 seconds** more.

**What the demo is actually about** is where AI belongs in operations. It
proposes. A person decides. The platform they already trust does the work, with
a job they already wrote.

![The run paused at its approval, with the AI's reason](../../images/drift-run-awaiting-approval.png)

---

## Why it needs a cluster

Every beat is a live run, and the approval is the point of the demo, so it has
to be real. The [talk track](talk-track.md) has a screenshot for each beat, so
you can rehearse anywhere, and carry on if a live run stalls.

---

## If you want to run it live

On an environment that has been through
[`/sales-demos-setup`](https://github.com/ericcames/sales.demos/blob/main/.claude/skills/sales-demos-setup/SKILL.md):

1. Build a Linux VM: launch **Linux Day 1 - 0 Workflow** in AAP. Allow about
   **15 minutes**. It can run on OpenShift or on AWS.
   [What differs](architecture.md#openshift-or-aws).
2. Load the workflow:
   [`/sales-demos-orchestrator-workflow`](https://github.com/ericcames/sales.demos/blob/main/.claude/skills/sales-demos-orchestrator-workflow/SKILL.md).
3. Prove every link, changing nothing:
   [`/sales-demos-orchestrator-rehearse-drift`](https://github.com/ericcames/sales.demos/blob/main/.claude/skills/sales-demos-orchestrator-rehearse-drift/SKILL.md).

---

## Related

- [Automation Orchestrator demo](../automation-orchestrator/README.md) — building a workflow on the canvas. A good demo to give first
- [Facts and drift](../../reference/facts-and-drift.md) — how drift is measured, and which fields count
- [sales.demos#722](https://github.com/ericcames/sales.demos/issues/722) — the rehearsal skill and its test results
- [`ROADMAP.md`](https://github.com/ericcames/sales.demos/blob/main/ROADMAP.md) — what is done and what is not
