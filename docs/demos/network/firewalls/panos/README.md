# Demo: Firewall changes that ask first, and attackers blocked in seconds

**Start here.** A customer watches Ansible run a Palo Alto firewall. Someone asks
for access, and AAP checks, waits for approval, adds one rule and proves it works.
An alert arrives, and the attacker is blocked with nobody at the keyboard. Then
someone changes the firewall by hand, and AAP finds it and puts it back.

| | |
|---|---|
| **Length** | 20 minutes (17 + 3 for questions) |
| **Audience** | Network security teams, security operations, and whoever approves firewall changes |
| **Reader** | The Ansible pre-sales engineer presenting it |
| **Needs a live environment?** | **Yes, best live**, with an RHDP order that includes AWS. The screenshots and measured times here are the fallback |
| **Status** | **Draft** ([#156](https://github.com/ericcames/sales.demos-docs/issues/156)). Every step ran from AAP on sandbox on 2026-12-24 and 2026-12-25, including blocking a real phone. The spoken track has not been rehearsed |

The firewall playbooks build on Mark Lowcher's
[panos](https://gitlab.com/mlowcher/panos) examples and the original
Palo Alto daily demo, now retired.

---

## The four documents

| File | Read it when |
|---|---|
| [`run-sheet.md`](run-sheet.md) | **While presenting.** Minute markers, what is on screen, exact steps, recovery moves |
| [`talk-track.md`](talk-track.md) | **While rehearsing.** The narrative and the actual words, beat by beat |
| [`architecture.md`](architecture.md) | **When asked "how does that work".** The moving parts, the timing table |
| [`objections.md`](objections.md) | **Before you go in.** What this audience asks, answered from the code |

Present from the run sheet. Rehearse from the talk track. The other two are
reference.

### Slides

| Deck | Use it when |
|---|---|
| [Intro: read-only first](slides/read-only-intro.md) | **Before this demo, with a security team new to automation.** Five jobs that only read the firewall, then this demo as the next step |

---

## The 60-second version

1. Before the meeting, **`Palo Alto Day 1 - 0 Workflow`** builds a web server
   with no public address and a firewall in front of it, on AWS. It takes about
   25 minutes. If it was built earlier and stopped overnight,
   **`Palo Alto Day 1 - Start`** brings it back in about three.
2. **`Palo Alto Day 2 - 0 Firewall Change Request`** asks for port 8080. The
   firewall says no rule allows it, a person approves, and one rule goes in.
3. **`Palo Alto Day 2 - Raise an Attack Alert`** plays the security tool.
   Event-Driven Ansible hears it and launches the block.
4. Change a rule by hand on the firewall. **`Palo Alto Day 2 - 0 Undo a Manual
   Change`** shows exactly what changed, waits for approval, and undoes it.

![The app, opened through the firewall](../../../../images/panos-app-page.png)

*The app, opened through the firewall on 2026-12-25. The server behind it has no
public address.*

**What the demo is actually about** is that the same platform handles the change
you plan, the attack you don't, and the change nobody told you about. Each one
leaves a record.

---

## If you want to run it live

1. Set up the environment
   ([`/sales-demos-setup`](https://github.com/ericcames/sales.demos/blob/main/.claude/skills/sales-demos-setup/SKILL.md)).
   The RHDP order must include AWS, and that AWS account must have accepted the
   Palo Alto terms. The workflow checks, and prints the link if it has not.
2. Follow
   [`/sales-demos-panos`](https://github.com/ericcames/sales.demos/blob/0bd182ff8ef784597737480139435dad5ef806b0/.claude/skills/sales-demos-panos/SKILL.md)
   to set the firewall password and launch the build.
3. **Stop it afterwards** with `Palo Alto Day 1 - Stop`, or remove it with
   `Palo Alto Day 1 - Teardown`. It costs money every hour it runs. See
   [Cost and cleanup](architecture.md#cost-and-cleanup).

---

## Related

- [F5: patch servers with the app staying up](../../load-balancers/f5/README.md): the other
  network demo
- [Drift Remediation](../../../drift-remediation/README.md): the same idea on a Linux
  server, with AI proposing the fix
- [Terraform and Ansible, together](../../../virtualization/terraform/README.md): how the servers get
  built
