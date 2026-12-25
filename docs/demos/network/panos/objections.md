# Objections and questions: Palo Alto firewall

Rules for using this:

- **Answer the question that was asked**, then stop.
- **If the answer is "it doesn't do that", say so first**, then say what it does
  do.
- Everything here is checkable in a public repository. If you are not sure, say
  "let me check" and check.

---

## "What if it blocks the wrong address?"

> **"It refuses private addresses, whole ranges, its own address and mine, and it
> does that whoever sends the alert. Beyond that, it blocks what it's told to. If
> it's wrong, unblocking takes one job and about ten seconds. If you'd rather have
> a person approve each block, add an approval, like the one on the change
> request."**

---

## "We already have Panorama."

> **"Keep it. This demo talks to one firewall directly, and I haven't got Panorama
> running to show you. The Palo Alto collection supports it. What Ansible adds is
> the part around the firewall: the request, the approval, the proof, and the
> other systems in the same change."**

---

## "Our security tool already blocks things."

> **"Good. Then let it raise the alert, and let AAP do the parts that reach
> further, like opening a ticket or checking the server that was hit. This demo
> only does the block."**

---

## "Can people still change the firewall by hand?"

> **"Yes. This doesn't lock anyone out. It tells you what they changed and puts it
> back once someone approves."**

---

## "Does it watch for manual changes all the time?"

> **"Not in this demo. I launched that comparison. You could put it on a schedule,
> and it changes nothing until somebody approves."**

---

## "Can I undo just one of the changes?"

> **"Not with this job. It puts back the whole backup. If one of the changes was
> right, accept the firewall as it is, or make that change again as a request."**

---

## "Where are the backups, and what's in them?"

> **"In a private git repository. They hold the full configuration, password
> hashes included, so treat that repository like a password store. The job log
> only shows the settings that changed, with hashes and keys hidden."**

---

## "Where is the firewall password?"

> **"In an AAP credential, encrypted. It isn't in git. Terraform never sees it.
> It's set over SSH after the firewall boots."**

---

## "Who can launch this? Who can approve it?"

> **"Whoever AAP says. Launching and approving are separate permissions, so the
> person asking doesn't have to be the person saying yes. In this demo I'm an
> admin, so I can do both."**

---

## "What does this cost to run?"

> **"The two servers are about 30 cents an hour on AWS, plus Palo Alto's hourly
> licence. We stop it every evening."**

Check the current Palo Alto rate on AWS Marketplace before quoting one.

---

## "Can I have it?"

> **"Yes. It's public: the playbooks, the Terraform and the workflows. Only the
> backups are private."**

[github.com/ericcames/sales.demos](https://github.com/ericcames/sales.demos)

---

## Questions to ask *them*

**After the change request:**

- How many of your open requests are for access that already exists?

**After the attacker:**

- What would you let it block without asking? What would you never let it touch?

**Before the close:**

- If this existed, who would own the playbook: networking or security?

---

## Things not to say

- **"Instant."** Say how long it took on the screen.
- **"Self-healing."** A person approves the undo.
- **Anything about Palo Alto pricing** from memory.
- **"You won't need your firewall team."** They write the playbook.
