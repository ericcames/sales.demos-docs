# Objections and questions: Patch servers behind an F5

Rules for using this:

- **Answer the question that was asked**, then stop.
- **If the answer is "it doesn't do that", say so first**, then say what it does
  do.
- Everything here is checkable in a public repository. If you are not sure, say
  "let me check" and check.

---

## "What happens if a server doesn't come back?"

> **"It stays out of the pool and the job stops. It never touches the next
> server, so the app keeps running on that one. Fix it, run the job again, and it
> starts with the server that was left out."**

Tested with a health check that fails on purpose. 265 requests, none failed.

---

## "Does it roll back a bad update?"

> **"No. It keeps the broken server away from your users, and a person decides
> what to do next. You could add a snapshot step before the update, but this demo
> doesn't have one."**

---

## "What about long-running connections?"

> **"New visitors stop going to that server straight away. It then waits up to two
> minutes for existing connections to finish. If they haven't, the job stops
> there, before it patches anything."**

---

## "Can you patch the BIG-IP itself?"

> **"Not in this demo. There's one BIG-IP, and upgrading it safely takes a pair.
> The F5 collection has modules for software images and failover, but I haven't
> got that running to show you."**

---

## "We don't let the server team touch the load balancer."

> **"They don't have to. They can launch this job without ever seeing the BIG-IP
> password. You own the playbook, so you decide what it does to your pool: take
> one member out, and put it back when it's healthy."**

---

## "Where are the credentials?"

> **"The BIG-IP password is in an AAP credential, encrypted, and passed to the job
> while it runs. It isn't in git. Terraform never sees it. It's set over SSH after the BIG-IP boots, so it
> isn't in Terraform's state either."**

---

## "Is it really idempotent?"

> **"The pool, profiles and virtual server are: run Deploy twice and you get the
> same app. Patching installs whatever is new that day, so a run next month will
> do something different."**

---

## "Who can launch this? Who can approve it?"

> **"Whoever AAP says. Launching and approving are separate permissions, so the
> person asking doesn't have to be the person saying yes. In this demo I'm an
> admin, so I can do both."**

---

## "Is no failed requests a guarantee?"

> **"No, it's a measurement. This app keeps nothing on the server between visits.
> If yours keeps sessions in memory, those users would have to log in again. That's
> why the job counts. You find out from the log, not from the help desk."**

---

## "What does this cost to run?"

> **"The three machines are about 42 cents an hour on AWS, plus F5's hourly
> licence. We stop it every evening, and then it's about 3 cents an hour for disks
> and addresses."**

Check the current F5 rate on AWS Marketplace before quoting one.

---

## "Can I have it?"

> **"Yes. It's public, all of it: the playbooks, the Terraform and the
> workflows."**

[github.com/ericcames/sales.demos](https://github.com/ericcames/sales.demos)

---

## Questions to ask *them*

**After the approval:**

- Who approves a patching window today, and what do they look at first?

**After the count:**

- How do you find out today that patching affected someone?

**Before the close:**

- If this existed, which team would own the playbook?

---

## Things not to say

- **"Zero downtime."** Say "no failed requests in that run", and point at the
  count.
- **Anything about F5 pricing** from memory.
- **"You won't need change windows."** That is their decision.
