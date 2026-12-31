# Demo: Patch servers behind an F5, with the app staying up

**Start here.** A customer watches Ansible patch and reboot two web servers
behind an F5 BIG-IP, one at a time, while a counter opens the app the whole time.
In our test it made 259 requests in under three minutes, and none failed.

| | |
|---|---|
| **Length** | 20 minutes (15 + 5 for questions) |
| **Audience** | Network and load balancer teams, Linux sysadmins, and whoever approves their changes |
| **Reader** | The Ansible pre-sales engineer presenting it |
| **Needs a live environment?** | **Yes, best live**, with an RHDP order that includes AWS. The code and the measured results below are the fallback |
| **Status** | **Draft** ([#147](https://github.com/ericcames/sales.demos-docs/issues/147)). The build, app removal, app deploy, patching, stop, start and teardown all ran on sandbox by 2026-12-25. The spoken track has not been rehearsed |

The F5 playbooks are ported from Mark Lowcher's
[F5_examples](https://gitlab.com/mlowcher/F5_examples) and the original
F5 daily demo, now retired.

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
| [Intro: read-only first](slides/read-only-intro.md) | **Before this demo, with a network team new to automation.** Four jobs that only read the BIG-IP, then this demo as the next step |

---

## The 60-second version

1. Before the meeting, **`F5 Day 1 - 0 Workflow`** builds two web servers and a
   BIG-IP on AWS, then publishes the app on HTTPS. It took 18 minutes in our
   last run. If it was built earlier and stopped overnight,
   **`F5 Day 1 - Start`** brings it back in about two and a half.
2. In the meeting, **`F5 Day 2 - Remove Web App`** takes the app off the BIG-IP
   and **`F5 Day 2 - Deploy Web App`** puts it back. Each takes about a minute.
3. **`F5 Day 2 - 0 Rolling Patching`** checks the app, then waits for someone to
   approve.
4. After approval, one server leaves the pool. Its connections finish, it gets
   every update, and it reboots. The build leaves exactly one update waiting, so
   this is quick.
5. It returns only after passing its own health check and the BIG-IP's. Then the
   second server takes its turn.
6. The job log ends with how many requests were sent and how many failed.

![The app behind the BIG-IP. The page names the server that answered](../../../../images/f5-app-page.png)

*The app, opened through the BIG-IP on 2026-12-23. The name under the red line is
the server that answered, so refreshing shows the load balancer at work.*

**What the demo is actually about** is that two teams' work becomes one job. The
network team owns the pool and the server team owns the patching. The outage
usually happens in the handover between them.

---

## If you want to run it live

1. Set up the environment
   ([`/sales-demos-setup`](https://github.com/ericcames/sales.demos/blob/main/.claude/skills/sales-demos-setup/SKILL.md)).
   The RHDP order must include AWS, and that AWS account must have accepted the F5
   terms. The workflow checks, and prints the link if it has not.
2. Follow
   [`/sales-demos-f5`](https://github.com/ericcames/sales.demos/blob/06257a42f14d4821270289e655e810fa41ac5b1c/.claude/skills/sales-demos-f5/SKILL.md)
   to set the BIG-IP password and launch the build.
3. **Stop it afterwards** with `F5 Day 1 - Stop`, or remove it with
   `F5 Day 1 - Teardown`. It costs money every hour it runs. See
   [Cost and cleanup](architecture.md#cost-and-cleanup).

---

## Related

- [F5 Daily Demo notes](https://docs.google.com/document/d/19b-xM5MQUJJrZdHrcdb0mbUHfa5e77OP-ulEi56pHkY/edit?tab=t.0)
  (Google Doc, **Red Hat employees only**)
- [Terraform and Ansible, together](../../../virtualization/terraform/README.md): how the servers get
  built
- [Policy as Code](../../../policy-as-code/README.md): rules on who can change what,
  and when
