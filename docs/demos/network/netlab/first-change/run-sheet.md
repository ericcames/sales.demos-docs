# Run sheet: Your first network change

**This is the page you hold while presenting.** The words behind each beat are in
[`talk-track.md`](talk-track.md).

| | |
|---|---|
| **Length** | 15 minutes |
| **Needs an environment?** | Yes: the Network Lab running, and Automation Orchestrator |
| **Assets** | The AAP UI, Automation Orchestrator, a terminal, the backup repository |

---

## Before you start (20 minutes ahead)

1. **Wake the lab.** Launch **`Network Lab Day 1 - Start`** and wait for green.
   The devices start clean, so nothing is left over from the last demo.
2. **Log in to rtr1**, the way the [Network Lab run sheet](../run-sheet.md#before-you-start-20-minutes-ahead)
   shows. If it hangs, launch **`Network Lab Day 1 - Set Laptop Address`**.
3. **Launch `Network Lab Day 2 - Check Standards`.** The last line should say
   *Checked 3, 0 with drift*.
4. **Launch `Network Lab Day 2 - Backup` once.** The last beat compares with it.
5. **Check Automation Orchestrator.** Click **Log in with Ansible Automation
   Platform**. It signs you in as whoever is already signed in to AAP in that
   browser, and that must be an [approver](#who-can-approve). Open
   **`Network Lab Day 2 - Fix Drift (as code)`** and run it once.
   With no drift it stops after the check and asks nobody. That proves the
   connection works.

**Just before you start,** press Enter in the `rtr1` terminal. If it is frozen or
logged out, log in again. The router may drop you after ten quiet minutes.

**Tabs, in order:**

1. AAP → **Templates**, filtered to `Network Lab Day 2`
2. A terminal, logged in to `rtr1`
3. Automation Orchestrator, on the workflow
4. ServiceNow, on the incident list, newest first
5. The backup repository's commit list on GitHub

---

## The arc

| Time | Beat | On screen | Changes a device? |
|---|---|---|---|
| 0–3 | Is everything the way we agreed? | Check Standards | No |
| 3–4 | Someone fixes something | The Cisco | By hand |
| 4–7 | Show me before you touch it | Check Standards again | No |
| 7–9 | The first change | Set Banner, then a login | Yes, small |
| 9–15 | Find it, ask, fix it, prove it | Automation Orchestrator | Yes, after approval |

---

## 0–3 · Is everything the way we agreed?

Launch **`Network Lab Day 2 - Check Standards`**. Leave the limit as it is.
Scroll to the last line: *Checked 3, 0 with drift. Nothing was changed.*

> **"Three devices, two vendors, one agreed standard. All three match."**

Say that `rtr3`, the Juniper, is not covered yet. The job says so too.

---

## 3–4 · Someone fixes something

On `rtr1`, type:

```text
configure terminal
no ntp server vrf clab-mgmt 172.20.20.1
ntp server vrf clab-mgmt 203.0.113.9
end
```

> **"It's Friday. Someone points this router at a different time server, and goes
> home."**

---

## 4–7 · Show me before you touch it

Launch **`Network Lab Day 2 - Check Standards`** again. Open **Show each device**:

```text
rtr1: would be fixed with
ntp server vrf clab-mgmt 172.20.20.1
no ntp server vrf clab-mgmt 203.0.113.9
```

> **"It found it, and it tells me exactly what it would type. It hasn't typed
> anything."**

On `rtr1`, `show running-config | include ntp` proves nothing changed.

---

## 7–9 · The first change

Launch **`Network Lab Day 2 - Set Banner`** and keep the suggested text and the
limit, `rtr1`. Then open
a new terminal and log in to `rtr1`. The message says who may use the device,
shows your line, and says how to ask for a change:

```text
Network Lab

AUTHORIZED USERS ONLY
If you were not given access to this device, log out now.
Activity on this device may be recorded.

Managed by Ansible. Changes made by hand will be found.

Need a change? Ask the network team to run it from
Ansible Automation Platform.
```

> **"That's the first thing we've changed. Run it again and it does nothing,
> because it's already right."**

**Got a minute to spare?** Launch it again and change the limit from `rtr1` to
`network`. All four devices get the same message. Log in to `rtr3`, the Juniper,
to show it. To go one at a time, use one name as the limit: `rtr2`, `rtr3` or
`rtr4`. An empty limit means all four.

> **"Same message, three vendors, one job. I never typed a Juniper command."**

---

## 9–15 · Find it, ask, fix it, prove it

In Automation Orchestrator, run **`Network Lab Day 2 - Fix Drift (as code)`**.
Leave `target_host` as `rtr1`.

1. **Check** finds the change, and the condition sends it on.
2. **Open incident** creates a ticket. Refresh ServiceNow and open it: the device,
   the commands, and a link to the job.
3. **The approval** shows the device, the commands and the incident number. Read
   them aloud, then approve.
4. **Fix** sends those commands. **Prove** checks again, and would fail if the
   router still differed.
5. **Close incident** resolves the ticket. Refresh it and show the closing note.
6. **Backup** saves the result. Refresh the commit list and open the newest one.

![Fix Drift waiting for approval, with the device, the commands and the incident number](../../../../images/netlab-fix-drift-approval.png)

> **"Nobody typed on the router. A person still said yes. And there's a record of
> both."**

---

## Landing it

**Pick one** question:

- *"What's the one setting you wish was the same on every device?"*
- *"Who should be the person who says yes?"*

---

## Recovery moves

| Symptom | Move |
|---|---|
| A job stays **pending** | The lab is stopped. Launch **`Network Lab Day 1 - Start`** |
| An open terminal **freezes** | The idle connection dropped. Press Enter, type `~.`, and log in again |
| Check Standards finds nothing after your change | You did not type `end`, or you typed the standard address. Look at `show running-config \| include ntp` |
| The workflow stops after the check | There is no drift. Break it again, then rerun |
| **Approve** is grey | You used the local account. Sign out, and sign in with AAP as an [approver](#who-can-approve) |
| *Authentication failed* after the AAP button | You are signed in to AAP as a directory user, and this environment does not allow that yet. Use a private window, as the AAP `admin` |
| No incident opens | The repair goes on without it, and the approval says *No incident was opened*. Carry on, and say ServiceNow did not answer |
| Anything else in Automation Orchestrator | Launch **`Network Lab Day 2 - Fix Standards`** in AAP with the limit `rtr1`. Same fix, without the approval. Say that |

### Who can approve

The AAP `admin`, and the names in `ao_approvers` in
[`ao_workflows.yml`](https://github.com/ericcames/sales.demos/blob/main/inventory/group_vars/aap/ao_workflows.yml).
On a new environment, each person signs in to Automation Orchestrator once. Then
[`/sales-demos-orchestrator-workflow`](https://github.com/ericcames/sales.demos/blob/main/.claude/skills/sales-demos-orchestrator-workflow/SKILL.md)
loads the workflows again and adds them.

Directory users, such as those from IdM, can sign in only where AAP's
`ALLOW_OAUTH2_FOR_EXTERNAL_USERS` setting is on. Today that is sandbox.

### After the meeting

If you rejected a run, resolve its incident. The ServiceNow instance is shared.

Launch **`Network Lab Day 1 - Stop`**. The devices forget everything you did.
