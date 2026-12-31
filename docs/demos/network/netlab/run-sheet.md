# Run sheet: Network Lab

**This is the page you hold while presenting.** The narrative behind each beat is
in [`talk-track.md`](talk-track.md). Rehearse from that, present from this.

| | |
|---|---|
| **Length** | 15 minutes (12 + 3 for questions) |
| **Audience** | Network engineers and their managers |
| **Needs an environment?** | Yes: a set-up environment whose RHDP order includes Azure |
| **Assets** | The AAP UI, a terminal, the report page, the backup repository |

---

## Before you start (20 minutes ahead)

1. **Wake the lab.** Launch **`Network Lab Day 1 - Start`** and wait for green,
   about five minutes. The last job ends with the link to the report page. Not built yet? Launch **`Network Lab Day 1 - 0 Workflow`** instead and allow
   half an hour.
2. **Find the lab's address.** AAP → **Hosts** → `rtr1` → `lab_fqdn`.
3. **Log in to rtr1 now**, so a changed laptop address surprises you here and
   not on stage. If it hangs, launch **`Network Lab Day 1 - Set Laptop Address`**
   with the address [checkip.amazonaws.com](https://checkip.amazonaws.com) shows.
4. **Launch `Network Lab Day 2 - Backup` once.** This is the clean copy that Beat
   4 compares with.
5. [Copy the router password to your clipboard](password.md#copy-it-to-the-clipboard).
   It never shows on screen.

**Demo in the evening?** On sandbox the lab stops at 6:20 PM and 10:20 PM Phoenix
time. Turn off that schedule in AAP first.

**Tabs, in order:**

1. Two terminals, logged in to `rtr1` and `rtr3`
2. AAP → **Templates**, filtered to `Network Lab`
3. The backup repository's commit list on GitHub
4. AAP → **Topology View**

```bash
ssh -o ServerAliveInterval=30 -p 2322 admin@<lab_fqdn>    # rtr1, Cisco
ssh -o ServerAliveInterval=30 -p 2424 admin@<lab_fqdn>    # rtr3, Juniper
```

---

## The arc

| Time | Beat | On screen |
|---|---|---|
| 0–3 | Two vendors, two languages | The terminals |
| 3–5 | One question, four answers | Gather Facts |
| 5–7 | The picture nobody has to draw | The report page |
| 7–11 | The change nobody mentioned | Cisco, then the commit |
| 11–12 | The honest bits | Topology View |
| 12–15 | Close | One question |

---

## 0–3 · Two vendors, two languages

On `rtr1`: `show ip interface brief`. On `rtr3`: `show interfaces terse`.

> **"Same question. Two companies, two commands, two answers that look nothing
> alike. Who on your team knows both?"**

---

## 3–5 · One question, four answers

Launch **`Network Lab Day 2 - Gather Facts`**. It takes about 20 seconds. Scroll
to **Show the answers together**: three vendors, one table.

> **"One playbook, and it only reads. It can't break anything."**

---

## 5–7 · The picture nobody has to draw

Launch **`Network Lab Day 2 - Report`**. It takes about a minute. **Fill it** by
asking when their network diagram was last right. Then open the page its last
line names.

![The report page, listing each device's model, version, interfaces and routing](../../../images/netlab-report.png)

> **"This wasn't drawn. The devices were asked, a minute ago."**

---

## 7–11 · The change nobody mentioned

On `rtr1`, type:

```text
configure terminal
interface GigabitEthernet2
description changed on a Friday
end
```

Launch **`Network Lab Day 2 - Backup`**. Refresh the commit list on GitHub and
open the newest one. One line was added.

> **"Nobody opened a ticket for that. You still know what changed, on which
> device, and since when."**

---

## 11–12 · The honest bits

Show **Topology View**. Say all three:

1. The devices are virtual. Real hardware has more ports, not a different
   command line.
2. Nothing here changed a device from Ansible. That's
   [the next demo](first-change/README.md), and it asks for approval.
3. The jobs ran on a small server next to the devices, not on AAP itself. That is
   how you'd reach a branch office.

![AAP's Topology View: the controller, and the execution node beside the devices](../../../images/netlab-topology-view.png)

---

## Landing it

> **"One question, three vendors, one answer. And a history of every device you
> own."**

**Pick one** question:

- *"How do you find out today that someone changed a device by hand?"*
- *"Which of your vendors has only one person who really knows it?"*

---

## Recovery moves

| Symptom | Move |
|---|---|
| A job stays **pending** | The lab is stopped. Launch **`Network Lab Day 1 - Start`** and talk through the architecture |
| An open terminal **freezes** | The idle connection dropped. Press Enter, type `~.`, and log in again |
| A new login **hangs** | Your address changed. Launch **`Network Lab Day 1 - Set Laptop Address`** |
| The report page does not open | Launch **`Network Lab Day 2 - Report`** again. Its last line is the link |
| Backup says nothing has changed | You did not type `end`, or the change was already there. Change the wording and launch again |
| A device refuses the password | It is still starting. Cisco is slowest, at about four minutes |

### After the meeting

Launch **`Network Lab Day 1 - Stop`**. The devices forget your change, so the next
demo starts clean.
