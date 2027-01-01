# Talk track: Your first network change

**Rehearse from this. Present from [`run-sheet.md`](run-sheet.md).**

---

## Who is in the room

The same people as in the [Network Lab demo](../talk-track.md#who-is-in-the-room):
network engineers, often with their manager. They now know it can read. The
question in the room is **"what happens the day it writes?"**

Two delivery notes:

- **Show the commands every time.** This audience trusts what it can read.
- **Do not rush the approval.** The pause is the point.

---

## Beat 1 · Is everything the way we agreed? (0–3)

> **"You have a standard for time servers. Probably in a document. When did
> anybody last check it against the devices? ... This just did. Three devices,
> about as long as it took me to ask."**

**Why this beat exists.** A standard nobody checks is a wish. They know it.

**Transition:** *"Let's make it wrong."*

---

## Beat 2 · Someone fixes something (3–4)

> **"It's Friday, and someone has a good reason. They point this router at another
> time server, it works, they go home. Nothing breaks. That's the trouble: nothing
> breaks until you need the logs."**

**Transition:** *"Same check as before."*

---

## Beat 3 · Show me before you touch it (4–7)

> **"It found it. And here are the two lines it would type, in Cisco's own
> commands. You could check them. You could type them yourself. It hasn't."**

**Why this beat exists.** Here the tool's work becomes something a network
engineer can review. That is where trust starts.

**Transition:** *"So let's let it change something. Something small."*

---

## Beat 4 · The first change (7–9)

> **"A login message. It carries no traffic, so if I've got it wrong, nobody
> notices. That's how I'd start on your network too. ... There it is. And if I run
> it again, nothing happens, because it's already right."**

**Why this beat exists.** The first write should be boring.

**Transition:** *"Now the real one. And this time I'm not the one who decides."*

---

## Beat 5 · Find it, ask, fix it, prove it (9–15)

> **"It checked, it found the Friday change, and now it's stopped. It's waiting for
> a person. Here's the device, here are the commands. Same two lines you just
> read. And it's already opened the ticket."**

Approve. While it runs:

> **"It sends those commands and nothing else. Then it checks again, because
> 'the job was green' isn't proof. The router matching the standard is proof."**

Open the incident, then the commit:

> **"The ticket's resolved, and nobody typed it. It closed because the router
> matched, not because somebody was tired of looking at it. And here's the change
> itself: what it was, what it is now, and when."**

If someone asks what happens when you say no:

> **"Nothing is sent, and the ticket stays open with a note. The router's still
> wrong, so somebody still owns it."**

**Why this beat exists.** It answers the question they came with.

---

## The honest bits

Say these before anyone asks:

- **It covers time servers on the Cisco and Arista devices.** The Juniper is next.
- **The ticket is an incident, not a change request.** Many teams would want a
  change request here. The approval is in Automation Orchestrator.
- **I started the workflow.** Starting it from the change itself comes later.

---

## If you only get five minutes

Beats 2 and 3. Break it before the meeting and start with the check.

---

## Where the words come from

Links are pinned to commits of `ericcames/sales.demos`.

| Claim | Source |
|---|---|
| The check changes nothing, and names the commands | [`netlab_standards.yml`](https://github.com/ericcames/sales.demos/blob/456e1329c1472d6b7d0750dce4cdbbe1fd5aaf6f/playbooks/netlab_standards.yml) (`check_mode`, "Show each device") |
| The fix sends the commands the check showed | [`netlab_standards.yml`](https://github.com/ericcames/sales.demos/blob/456e1329c1472d6b7d0750dce4cdbbe1fd5aaf6f/playbooks/netlab_standards.yml) (one task does both) |
| The standard is written once | [`group_vars/network/main.yml`](https://github.com/ericcames/sales.demos/blob/456e1329c1472d6b7d0750dce4cdbbe1fd5aaf6f/playbooks/group_vars/network/main.yml) (`netlab_standard_ntp`) |
| A second banner run changes nothing | [`netlab_banner.yml`](https://github.com/ericcames/sales.demos/blob/bf8a6e4e18d3e1b3da25794412bf29a269796a45/playbooks/netlab_banner.yml) |
| No drift, no approval, and a rejection changes nothing | [`ao_workflows.yml`](https://github.com/ericcames/sales.demos/blob/456e1329c1472d6b7d0750dce4cdbbe1fd5aaf6f/inventory/group_vars/aap/ao_workflows.yml) (`Network Lab Day 2 - Fix Drift (as code)`) |
| Prove fails if the router still differs | [`netlab_standards.yml`](https://github.com/ericcames/sales.demos/blob/456e1329c1472d6b7d0750dce4cdbbe1fd5aaf6f/playbooks/netlab_standards.yml) ("Stop if a device still differs") |
| The incident opens with the commands, and is resolved only after the proof. A rejection leaves it open | [`netlab_incident.yml`](https://github.com/ericcames/sales.demos/blob/4968e2f8b2daf0e0f50f3afcf84a33da314a1da7/playbooks/netlab_incident.yml) |
