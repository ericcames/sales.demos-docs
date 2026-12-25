# Talk track: Palo Alto firewall

**Rehearse from this. Present from [`run-sheet.md`](run-sheet.md).**

---

## Who is in the room

**You are the pre-sales engineer.** Every document in this folder is written to
you.

**They are network security engineers**, often with someone from security
operations and someone who signs off changes. They have a queue of requests to
open ports, and an auditor who asks why a rule exists.

| They do not care about | They care intensely about |
|---|---|
| Ansible syntax | Who can change the firewall, and who said yes |
| How fast a rule can be added | Rules that nobody can explain |
| Another dashboard | Automation that blocks the wrong thing |

Two delivery notes:

- **Do not say firewall teams are slow.** The queue is long because each request
  needs checking. This demo does the checking.
- **Bring up the wrong block before they do.** A tool that blocks addresses by
  itself should worry them. Show them it refuses some.

---

## Beat 1 · One rule at a time (0–2)

> **"This web server has no public address. The only way in is through the
> firewall. This page has a rule, so it loads. This one doesn't, so it hangs. Same
> server. How long does it take to get the second one opened where you work?"**

**Why this beat exists.** It proves the firewall is really in the path before you
change anything on it.

**Transition:** *"Let's ask for it properly."*

---

## Beat 2 · The change request (2–7)

> **"Who needs it, which port, and why. Before it asks anyone to approve, it asks
> the firewall: does something already allow this? If the answer's yes, it stops
> and names the rule. Here the answer's no, so now it waits for a person."**

After approving:

> **"It adds one rule. The reason goes on the rule itself, so when the auditor
> asks in two years, the answer is on the firewall."**

When the page loads:

> **"And it's not done when the rule is in. It's done when the page opens."**

**Why this beat exists.** Most of the work in a firewall request is checking and
proving, not typing the rule.

**Transition:** *"That's the change you planned. Here's one you didn't."*

---

## Beat 3 · The attacker (7–11)

> **"This phone is on mobile data, so to the firewall it's a stranger. Your
> security tool has just decided it's an attacker. I'll send that alert. Now watch
> the jobs list. I'm not touching anything."**

When the block job appears:

> **"Event-Driven Ansible heard the alert and launched that. And the phone's
> out."**

Then, before anyone asks:

> **"The obvious worry is that it blocks the wrong thing. It refuses private
> addresses, whole ranges, its own address and mine. That check is in the
> playbook, so an alert can't talk its way past it."**

**Why this beat exists.** It is the only beat where nobody approves anything.
Saying why that is safe here matters more than the speed.

**If someone asks how it is so quick:** the rule that drops the traffic is already
there. Blocking puts a tag on an address, so there is no commit to wait for.

**Transition:** *"Both of those went through AAP. What about a change that
didn't?"*

---

## Beat 4 · The change nobody mentioned (11–15)

> **"I'm going to break the rules, literally. Straight on the firewall, no ticket.
> And the app's down."**

> **"Every time AAP changes this firewall, it saves the configuration to git with
> the reason. So anything that doesn't match the last copy was done by hand.
> There it is: that rule, allow, now deny."**

When the app is back:

> **"It put the backup back, then compared again to prove they match."**

**Why this beat exists.** Every firewall team has had this Friday. It also answers
"what if someone goes around the automation?"

---

## Beat 5 · The honest bits (15–17)

> **"Three things. This is one firewall, not a pair, and there's no Panorama. The
> undo is all or nothing: it puts back the whole backup, so if one of those manual
> changes was right, you'd accept it as the new backup or make it again properly.
> And I sent that alert myself. In your world it comes from the security tool you
> already have."**

---

## Beat 6 · Close (17–20)

> **"One change you asked for, one attack you didn't, and one change nobody told
> you about. Same platform, and all three left a record."**

Then one question from the [run sheet](run-sheet.md#landing-it).

---

## If you only get ten minutes

Keep Beats 1, 2 and 3. Launch the change request before you start talking, so it
is already waiting for approval when you finish Beat 1.

---

## Where the words come from

Links are pinned to commit `0bd182f` of `ericcames/sales.demos`.

| Claim | Source |
|---|---|
| The web server has no public address | [`firewall.tf`](https://github.com/ericcames/sales.demos/blob/0bd182ff8ef784597737480139435dad5ef806b0/terraform/aws/firewall.tf) (header) |
| It stops, and names the rule, if the access is already allowed | [`panos_access_request.yml`](https://github.com/ericcames/sales.demos/blob/0bd182ff8ef784597737480139435dad5ef806b0/playbooks/panos_access_request.yml) ("Stop if it is already allowed") |
| Nothing changes until someone approves | [`controller_workflows.yml`](https://github.com/ericcames/sales.demos/blob/0bd182ff8ef784597737480139435dad5ef806b0/inventory/group_vars/aap/controller_workflows.yml) (`Firewall Change Approval`) |
| The reason is kept on the rule | [`panos_access_rule.yml`](https://github.com/ericcames/sales.demos/blob/0bd182ff8ef784597737480139435dad5ef806b0/playbooks/panos_access_rule.yml) |
| It opens the page to prove the access | [`panos_access_check.yml`](https://github.com/ericcames/sales.demos/blob/0bd182ff8ef784597737480139435dad5ef806b0/playbooks/panos_access_check.yml) ("Open the page") |
| The alert launches the block, not the presenter | [`block_attacker.yml`](https://github.com/ericcames/sales.demos/blob/0bd182ff8ef784597737480139435dad5ef806b0/rulebooks/block_attacker.yml) |
| It refuses private addresses, ranges, AAP's address and the presenter's | [`panos_block_address.yml`](https://github.com/ericcames/sales.demos/blob/0bd182ff8ef784597737480139435dad5ef806b0/playbooks/panos_block_address.yml) ("Check the address", "Refuse to block either of them") |
| Blocking is a tag, so nothing is committed | [`panos_block_address.yml`](https://github.com/ericcames/sales.demos/blob/0bd182ff8ef784597737480139435dad5ef806b0/playbooks/panos_block_address.yml) ("Tag or untag the address") |
| Every AAP change is saved to git with its reason | [`panos_commit.yml`](https://github.com/ericcames/sales.demos/blob/0bd182ff8ef784597737480139435dad5ef806b0/playbooks/tasks/panos_commit.yml) |
| The undo proves the firewall matches its backup | [`controller_workflows.yml`](https://github.com/ericcames/sales.demos/blob/0bd182ff8ef784597737480139435dad5ef806b0/inventory/group_vars/aap/controller_workflows.yml) (`Palo Alto Day 2 - 0 Undo a Manual Change`, last step) |
| Every time quoted | Measured. See [architecture.md § Timing](architecture.md#timing) |
