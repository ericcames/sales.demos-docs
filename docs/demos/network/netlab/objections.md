# Objections and questions: Network Lab

Rules for using this:

- **Answer the question that was asked**, then stop.
- **If the answer is "it doesn't do that", say so first**, then say what it does
  do.
- If a network question is over your head, say so and offer to bring someone.
  This audience respects that more than a guess.

---

## "We already have a vendor tool for this."

> **"Keep it. It probably knows that vendor better than anything else will. What
> it can't do is ask the other two. This puts all of them in one place, next to
> your servers and your approvals."**

---

## "Are these real devices?"

> **"It's the vendors' real software, running as virtual machines. The commands
> and the collections are the same as for hardware. What you can't see here is
> speed or cabling."**

---

## "I don't want automation touching my network."

> **"Then start here. Nothing I showed you changes a device. Read, report, back
> up. If that's all you ever use, you've still got a history you didn't have."**

---

## "Do you need an agent on the device?"

> **"No. It logs in over SSH, the same way you do."**

---

## "Can it put a backup back?"

> **"Not in this demo. The Palo Alto one does, with an approval in the middle.
> Here the backup is a record of what changed."**

---

## "How does this reach our branch offices?"

> **"The way it reached this lab. A small execution node sits near the devices,
> and AAP connects out to it. The devices only ever talk to the node next to
> them."**

---

## "Is the config in git a security problem?"

> **"It would be in a public one. This repository is private, and the one
> password that Cisco stores in plain text is blanked before it's saved. The rest
> are hashes, so treat it like a password store anyway."**

---

## "Does it watch for changes all the time?"

> **"Not in this demo. I launched it. Put the backup on a schedule and it saves a
> commit only when something really changed."**

---

## "Can I have it?"

> **"Yes. The playbooks are public, and so are the projects they build on."**

See the [credits](README.md#credits).

---

## Things not to say

- **"Router"** for all four. Two are switches and one is a firewall. Say
  "devices".
- **"Zero touch."** You launched every job.
- **"It supports every vendor."** Say which three you showed, and offer to check
  theirs.
