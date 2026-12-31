# Run sheet: Patch servers behind an F5

**This is the page you hold while presenting.** The narrative behind each beat is
in [`talk-track.md`](talk-track.md). Rehearse from that, present from this.

| | |
|---|---|
| **Length** | 20 minutes (15 + 5 for questions) |
| **Audience** | Network and load balancer teams, Linux sysadmins, change approvers |
| **Needs an environment?** | Yes: a set-up environment whose RHDP order includes AWS |
| **Assets** | The AAP UI, the BIG-IP admin page, and the app |

---

## Before you start (30 minutes ahead)

1. **Check the clock.** The demo is stopped at 6:10 PM Phoenix time, and on
   sandbox again at 10:10 PM.
2. **Bring it up.**

    - Already built and stopped overnight? Launch **`F5 Day 1 - Start`**. It takes
      about two and a half minutes. Then launch
      **`F5 Day 2 - Prepare for Patching`**, which takes about a minute, or four
      if there are many updates.
    - Otherwise launch **`F5 Day 1 - 0 Workflow`** and allow 20 minutes. It
      prepares the servers itself.

3. Put the BIG-IP password somewhere you can paste it from, off screen.

**Do not run the patching workflow before the meeting.** Each server has one update
waiting, and once it is installed the next run finds nothing. If you do, launch
**`F5 Day 2 - Prepare for Patching`** again. It can take the app down for a
minute, so never launch it in front of the customer.

**Tabs, in order:**

1. AAP → **Templates**, filtered to `F5`
2. The app. The address is at the end of the `F5 Day 1 - 9 Check` log
3. The BIG-IP admin page → **Local Traffic → Pools → `cool_app_pool` → Members**
4. This folder's [`architecture.md`](architecture.md#timing), for the numbers

Click through the browser warning on tabs 2 and 3 now. Both certificates are
self-signed. The admin page opens only from the address the build was given, by
default the laptop that last ran `config.yml`.

---

## The arc

| Time | Beat | On screen |
|---|---|---|
| 0–2 | The handover | The app; refresh it |
| 2–6 | The app as code | Remove, then Deploy |
| 6–8 | The approval | Rolling Patching, waiting |
| 8–14 | One at a time | Pool members, then the job log |
| 14–16 | The count | The end of the patch log |
| 16–18 | The honest bits | Nothing. Look at them |
| 18–20 | Close | One question |

---

## 0–2 · The handover

Refresh the app a few times. The server name changes.

> **"Two servers, one address. How many teams does it take you to patch these
> without anyone noticing?"**

---

## 2–6 · The app as code

Launch **`F5 Day 2 - Remove Web App`**. Refresh the app: it is gone. Refresh the
BIG-IP: no pool.

Launch **`F5 Day 2 - Deploy Web App`**. Show the workflow graph while it runs.

> **"Certificate, profiles, pool, virtual server. Nobody opened the BIG-IP."**

The last step opens the app 20 times and shows how many visits each server took.

---

## 6–8 · The approval

Launch **`F5 Day 2 - 0 Rolling Patching`**:

| Question | Pick |
|---|---|
| App name | `cool_app` |
| Reboot | `always` |

The first check passes, then it stops at **Rolling Patching Approval**.

> **"It's proved the app is healthy, and now it waits for a person."**

Approve it.

---

## 8–14 · One at a time

**Have the pool page open before you approve.** Both servers are done in under three
minutes.

Go to the BIG-IP pool members and refresh. One is disabled.

![The BIG-IP pool with one member disabled](../../../../images/f5-pool-member-disabled.png)

This is what it looks like (captured 2026-12-23): the black dot is out of the pool,
and the green one is carrying the app.

> **"New visitors go to the other server. The ones already here get to finish."**

Refresh the app. It answers every time, always from the same server. Then open
**`F5 Day 2 - 1 Rolling Patch`** and point at the task names:

- `Take it out of the pool`
- `Let its connections finish`
- `Update every package`
- `Reboot`
- `Wait for the BIG-IP's own health check to pass`
- `Put it back in the pool`

---

## 14–16 · The count

Scroll to `Report the requests`.

> **"That's how many times it opened the app while we rebooted both servers. And
> that's how many failed."**

Read out the number on the screen, not the one from this page.

---

## 16–18 · The honest bits

Say all three:

1. One BIG-IP, not a pair. This shows patching the servers, not the load
   balancer.
2. If an update breaks a server, it stays out of the pool. The job does not roll
   the update back.
3. The approver sees that the app is healthy, but not a list of the updates.

If they ask why there is only one update: you put `openssl` back a version before
the meeting, so they would not have to watch a long install.

---

## Landing it

> **"Two teams, one job, one approval, and a log that says nobody noticed."**

**Pick one** question:

- *"Who has to be on the call today when you patch behind the load balancer?"*
- *"What would you need to see before you approved this at two in the
  afternoon?"*

---

## Recovery moves

| Symptom | Move |
|---|---|
| Admin page will not load | You changed networks since the build. Show the pool from the job log instead |
| Patching stops and says a server is OUT of the pool | This is a feature. Refresh the app to show it is still up, then read them the message |
| Rolling Patching fails at its first check | A server is already out of the pool. Launch **`F5 Day 2 - 1 Rolling Patch`** on its own; it starts with that server |
| Patching is quick, with no updates | The servers were already patched. Reboot set to `always` still shows the pattern. Next time, launch **`F5 Day 2 - Prepare for Patching`** beforehand |
| The app does not answer at all | It was stopped overnight. Launch **`F5 Day 1 - Start`** |
| The build fails on the F5 terms | Open the link it prints, accept the terms in AWS, launch again |

### After the meeting

Launch **`F5 Day 1 - Stop`**, or **`F5 Day 1 - Teardown`** if you are done with it.
It costs money every hour it runs.

---

## Screenshots still worth capturing

- [ ] The patching workflow waiting for approval
- [ ] The end of the patch log, showing the request count
