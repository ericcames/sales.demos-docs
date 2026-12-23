# Objections and questions — Drift Remediation

Rules for using this:

- **Answer the question that was asked**, then stop. A long answer to a short
  question reads as evasion.
- **If the answer is "it doesn't do that", say so first**, then say what it does
  do. Never lead with the workaround.
- Everything here is checkable in a public repository. If you are not sure, say
  "let me check" and check — you can, live, in front of them.

---

## "You don't need AI for that. It's an `if` statement."

**Agree first.**

> **"For one rule, you're right, and I'd use the if statement. What you saw is
> the pattern: facts in, a reason and a job name out, a person in between. It
> pays off when there are many checks, and the person approving needs to know
> why."**

---

## "What if the AI gets it wrong?"

> **"Then one of two things happens. If it names anything except the fix we
> allowed, the run ends. If it names that fix when it isn't needed, a person
> still has to approve it, and the job changes nothing on a server that's
> already right."**

If they ask whether you've seen it fail: **yes**. One model returned answers AO
refused, twice out of two. Both runs stopped at that step, and nothing on the
server changed. The rehearsal now checks the model before you present.

---

## "Could it run without the approval?"

**Say what the demo does, then what is possible.**

> **"This one always asks. The workflow is yours, so you could remove that step
> for a low-risk fix. I'd start with it in, and take it out when the approvals
> get boring."**

---

## "Does our data go to the AI?"

**Yes. Say that first.**

> **"Yes, a short summary of the server's facts: host name, OS version, network
> addresses, SELinux mode. In this demo the model runs on a shared Red Hat demo
> service, outside this cluster. Where yours runs is your choice, including a
> model inside your own network."**

---

## "How does the server know? Is there an agent?"

> **"No new agent. RHEL's own audit service records every SELinux change, and
> hands it to one short script, which calls Event-Driven Ansible. Nothing polls
> the server."**

If they press on reliability: it sends once. If EDA is down at that moment, the
event is lost, though the audit log still has the record. More:
[How the server notices](architecture.md#how-the-server-notices-and-tells-eda).

---

## "What else does it detect?"

**Say no first.**

> **"In real time, only this: SELinux being switched to permissive. The
> facts job shows other changes whenever it runs, but this workflow only knows
> how to fix SELinux. Each new fix is one you decide to add."**

---

## "Does it know who did it?"

**Not in this demo.**

> **"The Linux audit log records which login made the change. The demo doesn't
> pass that on to the approver. It would be a sensible thing to add."**

---

## "Can someone fake the event?"

> **"From outside the cluster, no: it needs a token. Inside the cluster there's
> no password, but a fake event can only start a look at a server we already
> manage. The facts are gathered fresh, so if nothing is wrong, the run ends."**

---

## "Isn't SELinux switched back on at reboot anyway?"

> **"Often, yes. `setenforce` lasts until the next restart. How long is that on
> your servers? Until then the control is off, and nobody knows."**

---

## "Is it really idempotent?"

> **"The fix is: on a server that's already enforcing, it changes nothing. The
> trigger isn't. Switch SELinux off twice and you get two runs, and two
> approvals."**

---

## "What happens when it breaks?"

> **"It stops, and the server stays as it was. If the AI step fails, the fix
> doesn't run. If nobody approves within a day, the answer is no. The cost is
> that SELinux stays off until someone acts, so watch for failed runs."**

---

## "Isn't this just AAP? Why Orchestrator?"

> **"AAP can do this with its own workflows, and we have a version that does.
> Orchestrator adds the AI step, the approval with the AI's reason in it, and
> one picture of the whole run."**

More on this:
[Orchestrator objections](../automation-orchestrator/objections.md).

---

## Questions to ask *them*

- *"Which fix would you let AI propose first?"*
- *"Who should be the person approving, and would they answer at 2 AM?"*
- *"How long would SELinux be off on one of your servers before someone
  noticed?"*

---

## Things not to say

- **"Self-healing."** A person approves every fix.
- **"The AI detected it."** The operating system did.
- **"The AI fixed it."** AAP did, with a job written by a person.
- **"It catches any drift."** It reports one kind.
- **"Five products"** without care: Event-Driven Ansible is part of AAP.
- **"It verified the fix."** It gathers the facts again, and you read them.
