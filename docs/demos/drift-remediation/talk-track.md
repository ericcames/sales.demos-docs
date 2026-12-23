# Talk track — Drift Remediation

**Rehearse from this. Present from [`run-sheet.md`](run-sheet.md).**

The screenshots are from one real run on sandbox, 2026-12-23.

---

## Who is in the room

**You are the pre-sales engineer.** Every document in this folder is written to
you.

**They are automation leads and security people.** They run AAP or are looking
at it. Someone above them has asked for an AI plan, and they are the ones who
will be blamed if it changes production by itself.

| They do not care about | They care intensely about |
|---|---|
| Which model it is | What it can touch |
| How clever the answer is | Who approved, and whether that is recorded |
| A list of products | Whether it uses the jobs they already have |

**Two delivery notes:**

- **Don't say "self-healing".** It promises that nobody is needed, and this demo
  argues the opposite.
- **Don't oversell the AI.** It makes a small decision here. Say so before they
  do.

---

## Beat 1 · The question (0–2)

Open on the VM's facts page, with SELinux enforcing.

![The VM's facts page, SELinux enforcing](../../images/drift-facts-enforcing.png)

> **"Everyone is being asked to put AI into operations. The question I hear is:
> what is it allowed to do on its own? Here is one answer. This is a hardened
> Linux server, and SELinux is on, the way your security team wants it."**

**Why this beat exists.** It names their worry before you show any AI. The
approval later is the answer to it.

**Transition:** *"Let's do something people really do."*

---

## Beat 2 · Break it (2–3)

> **"Someone is troubleshooting at 2 AM. They switch off a security control to
> see if it helps, and they forget to switch it back on. I'm going to be that
> person."**

Run `sudo setenforce 0`. Say nothing else about it.

**Why this beat exists.** It is an honest mistake, not an attack. Everyone in
the room has seen it happen.

**Transition:** *"I haven't told anyone. Let's see who noticed."*

---

## Beat 3 · Nobody pressed a button (3–5)

> **"I didn't start this. The server's own audit log records that change, and
> the server passed it on. Event-Driven Ansible had it in about a second. Now
> AAP is collecting the facts, so the decision is made on what's true right
> now."**

The facts page now shows the change, marked for investigation:

![Facts page: SELinux was enforcing, now permissive](../../images/drift-facts-permissive.png)

**If they ask how the server knew:** auditd is already part of RHEL, and it
records every SELinux change. We added one short script that watches for that
record and calls Event-Driven Ansible. No polling. The details are in
[How the server notices](architecture.md#how-the-server-notices-and-tells-eda).

**Why this beat exists.** It covers the half minute before the approval. It
also shows that AI is not doing the detecting. The operating system is.

**Transition:** *"Now the AI gets its turn."*

---

## Beat 4 · The AI proposes, you approve (5–7)

This is the demo. Slow down.

> **"It gets the facts and our baseline. It answers with two things: a reason,
> in plain words, and the name of a job."**

This is the end of the `decide` step's output. `final_answer` is all the AI gives back:

![The AI's final answer: a reason and a template name](../../images/drift-ai-answer.png)

Open the approval and read the AI's sentence out loud. On 2026-12-23 it said:

> *The host's SELinux mode is 'permissive', but it should be 'enforcing'.
> Proposed fix: Linux Day 2 - Fix SELinux. Approve remediation?*

> **"It can't run anything. It can only put a name on a form. If that name isn't
> the one fix we've allowed, the run ends right here. And now it waits. It will
> wait a day for me, and if I don't answer, the answer is no."**

![The run paused, with the AI's reason in the approval](../../images/drift-run-awaiting-approval.png)

Pause with your hand off the mouse. Then approve.

**Why this beat exists.** The silence shows the control better than any
sentence can. Nothing happens until a person acts.

**Transition:** *"Now watch what actually does the work."*

---

## Beat 5 · The fix is yours (7–8)

> **"That's an ordinary job template. You could have launched it by hand
> yesterday. The AI didn't write it, and it didn't run it. Your permissions,
> your credentials, your job history."**

![The finished run, every step successful](../../images/drift-run-complete.png)

**Why this beat exists.** It moves the trust from the model, which they don't
know, to AAP, which they do.

**Transition:** *"Let me tell you what this doesn't do."*

---

## Beat 6 · The honest bits (8–9)

Pick two:

> **"It watches for one thing. The server reports SELinux going permissive, and
> nothing else. Each new kind of drift is something you decide to add."**

> **"You could make this decision with an if statement, and for one rule you
> should. The AI earns its place when there are many checks, and the person
> approving needs to know why."**

> **"The model matters. One we tried gave answers that didn't fit the form, so
> Orchestrator refused them. The run failed, and nothing on the server
> changed. That's the failure I want."**

---

## Beat 7 · Close (9–10)

Back to the facts page, refreshed.

> **"The AI proposed, a person decided, and AAP did the work. The next time
> someone asks for your AI plan, that's a sentence you can defend."**

Then **one** question from the [run sheet](run-sheet.md#landing-it).

---

## If you only get five minutes

Keep beats 2, 4 and 7. Break SELinux as you start talking, so the approval is
waiting by the time you reach it.

---

## Where the words come from

| Claim | Source |
|---|---|
| The server reports it from its own audit log | [`eda-drift-reporter.sh.j2`](https://github.com/ericcames/sales.demos/blob/main/playbooks/roles/linux_configure/templates/eda-drift-reporter.sh.j2) |
| Only SELinux going permissive is reported | The same script: it matches `MAC_STATUS` with `enforcing=0` |
| EDA had it in about a second | EDA rule audit against the AAP job that made the change, four runs, sandbox, 2026-12-23 |
| The AI returns a reason and a job name | `response_schema` in [`ao_workflows.yml`](https://github.com/ericcames/sales.demos/blob/main/inventory/group_vars/aap/ao_workflows.yml) |
| Any other job name ends the run | `drift_check` in the same file ([sales.demos#802](https://github.com/ericcames/sales.demos/issues/802)) |
| It waits a day, and no answer means no | `fallback_decision: reject` in the same file; the approval's `timeout_at` was 24 hours after it opened |
| The fix is an ordinary job template | `Linux Day 2 - Fix SELinux`, [`remediate_selinux.yml`](https://github.com/ericcames/sales.demos/blob/main/playbooks/remediate_selinux.yml) |
| One model's answers were refused, and nothing changed | `qwen3-235b`, two runs of two, sandbox, 2026-12-23 ([sales.demos#931](https://github.com/ericcames/sales.demos/pull/931)) |
