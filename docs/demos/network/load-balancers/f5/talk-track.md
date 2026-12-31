# Talk track: Patch servers behind an F5

**Rehearse from this. Present from [`run-sheet.md`](run-sheet.md).**

---

## Who is in the room

**You are the pre-sales engineer.** Every document in this folder is written to
you.

**They are network engineers and Linux sysadmins**, often from two teams that
meet mainly during change windows. The network side has been asked to "just
disable that member" at midnight. The Linux side has rebooted a server that was
still in the pool.

| They do not care about | They care intensely about |
|---|---|
| Ansible syntax | Whether users notice |
| Yet another console | Who can touch the load balancer |
| Speed claims | What happens when a server does not come back |

Two delivery notes:

- **Do not tell the network team they are the bottleneck.** The handover is the
  problem. Their checks are what this job runs.
- **Let them watch the pool.** They trust the BIG-IP's own page more than a job
  log. Keep it open.

---

## Beat 1 · The handover (0–2)

![The app, naming the server that answered](../../../../images/f5-app-page.png)

*Captured through the BIG-IP on 2026-12-23.*

> **"Here's an app on two servers behind an F5. Both need patching, and both need
> a reboot. Technically that's easy: take one out, patch it, put it back, do the
> other. So why is it a two-team call at midnight?"**

**Why this beat exists.** Everyone in the room already knows the procedure. The
question puts the attention on coordination, which is what the demo solves.

**Transition:** *"Let's start with the part the network team owns."*

---

## Beat 2 · The app as code (2–6)

> **"I'm going to delete this app from the load balancer. Certificate, profiles,
> pool, virtual server, all of it. And now I'll put it back. The person who
> clicked that button never had the BIG-IP password."**

**Why this beat exists.** It earns the network team's trust before you ask to
automate their pool. Removal also shows the job cleans up after itself.

**Transition:** *"That's building it. Now the thing you do every month."*

---

## Beat 3 · The approval (6–8)

> **"Before anyone is asked anything, it opens the app and proves both servers are
> answering. Then it stops. Nothing changes until a person says yes, and AAP
> records who that was."**

**Why this beat exists.** It answers "so anyone can reboot production?" before it
is asked.

---

## Beat 4 · One at a time (8–14)

> **"One server just left the pool. The BIG-IP stopped sending it new visitors,
> and the ones already there get to finish. Now it's taking every update and
> rebooting. The app is still up, on the other server."**

When it comes back:

> **"It doesn't go back in because the reboot finished. It goes back in because
> the page works, and because the BIG-IP agrees that it works."**

**Why this beat exists.** This is the demo. Give it room, and refresh the app
while you talk.

If someone asks what happens when a server does not come back:

> **"It stays out, and the job stops. It never touches the second server, so your
> app is still running on it."**

We tested exactly that. The run stopped at the first server, the app kept
answering from the second, and the next run brought the first one back.

---

## Beat 5 · The count (14–16)

> **"All this time the job has been opening the app, two or three times a second,
> as a new visitor each time. It never retries. If a single one had failed, this
> job would be red."**

**Why this beat exists.** "No downtime" is a claim. A count is evidence.

---

## Beat 6 · The honest bits (16–18)

> **"Three things. There's one BIG-IP here, not a pair, so I've shown you patching
> behind it and not patching it. If an update breaks a server, the job protects
> your users by keeping that server out, but it doesn't undo the update. And the
> approver can see the app is healthy, but doesn't get a list of the updates
> yet."**

---

## Beat 7 · Close (18–20)

> **"Two teams, one job, one approval, and a log that says nobody noticed."**

Then one question from the [run sheet](run-sheet.md#landing-it).

---

## If you only get ten minutes

Keep Beats 1, 3, 4 and 5. Start the patching before you start talking: approve it
as you finish Beat 1. Patching both servers took 2 min 40 s.

---

## Where the words come from

Links are pinned to commit `18e2df3` of `ericcames/sales.demos`.

| Claim | Source |
|---|---|
| One at a time; a server leaves only if another is up | [`f5_rolling_patch.yml`](https://github.com/ericcames/sales.demos/blob/18e2df39bcfccb8d50f78fe6da50075a6035e692/playbooks/f5_rolling_patch.yml) (`serial: 1`, "Assert another server can carry the app") |
| Connections get to finish before patching | [`f5_rolling_patch.yml`](https://github.com/ericcames/sales.demos/blob/18e2df39bcfccb8d50f78fe6da50075a6035e692/playbooks/f5_rolling_patch.yml) ("Let its connections finish") |
| Every update, not a selection | [`f5_rolling_patch.yml`](https://github.com/ericcames/sales.demos/blob/18e2df39bcfccb8d50f78fe6da50075a6035e692/playbooks/f5_rolling_patch.yml) ("Update every package") |
| Back in the pool only after two health checks | [`f5_rolling_patch.yml`](https://github.com/ericcames/sales.demos/blob/18e2df39bcfccb8d50f78fe6da50075a6035e692/playbooks/f5_rolling_patch.yml) ("Check its health on the server itself", "Wait for the BIG-IP's own health check to pass") |
| An unhealthy server stays out and the run stops | [`f5_rolling_patch.yml`](https://github.com/ericcames/sales.demos/blob/18e2df39bcfccb8d50f78fe6da50075a6035e692/playbooks/f5_rolling_patch.yml) (`rescue`); tested in ericcames/sales.demos#959 |
| Two or three requests a second, no retries, one failure fails the job | [`watch_app.py`](https://github.com/ericcames/sales.demos/blob/18e2df39bcfccb8d50f78fe6da50075a6035e692/playbooks/files/watch_app.py), [`f5_rolling_patch.yml`](https://github.com/ericcames/sales.demos/blob/18e2df39bcfccb8d50f78fe6da50075a6035e692/playbooks/f5_rolling_patch.yml) ("Assert no request failed") |
| Check, approval, patch, check | [`controller_workflows.yml`](https://github.com/ericcames/sales.demos/blob/18e2df39bcfccb8d50f78fe6da50075a6035e692/inventory/group_vars/aap/controller_workflows.yml) (`F5 Day 2 - 0 Rolling Patching`) |
| The user never holds the BIG-IP password | [`controller_credentials.yml`](https://github.com/ericcames/sales.demos/blob/18e2df39bcfccb8d50f78fe6da50075a6035e692/inventory/group_vars/aap/controller_credentials.yml) (`Sales Demos - BIG-IP`) |
| Removal takes off the certificate, profiles, pool and virtual server | [`controller_workflows.yml`](https://github.com/ericcames/sales.demos/blob/18e2df39bcfccb8d50f78fe6da50075a6035e692/inventory/group_vars/aap/controller_workflows.yml) (`F5 Day 2 - Remove Web App`) |
| One small update per server, so patching is quick | [`f5_prepare_patching.yml`](https://github.com/ericcames/sales.demos/blob/06257a42f14d4821270289e655e810fa41ac5b1c/playbooks/f5_prepare_patching.yml) |
| 259 requests, none failed | Measured. See [architecture.md § Timing](architecture.md#timing) |
