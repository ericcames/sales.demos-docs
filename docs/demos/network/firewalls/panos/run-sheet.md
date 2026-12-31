# Run sheet: Palo Alto firewall

**This is the page you hold while presenting.** The narrative behind each beat is
in [`talk-track.md`](talk-track.md). Rehearse from that, present from this.

| | |
|---|---|
| **Length** | 20 minutes (17 + 3 for questions) |
| **Audience** | Network security, security operations, change approvers |
| **Needs an environment?** | Yes: a set-up environment whose RHDP order includes AWS |
| **Assets** | The AAP UI, the firewall admin page, the app, and your phone |

---

## Before you start (40 minutes ahead)

1. **Bring the firewall up.** Already built and stopped overnight? Launch
   **`Palo Alto Day 1 - Start`**; it takes about three minutes. Otherwise launch
   **`Palo Alto Day 1 - 0 Workflow`** and allow 30.
2. **Close port 8080 if an earlier demo opened it.** Launch
   **`Palo Alto Day 2 - Remove Access`** with `any` and `8080`. Rules survive a
   stop.
3. **Check for leftovers.** Launch **`Palo Alto Day 2 - Compare with Backup`**.
   You want it **red**, saying "Nothing to undo". Green means someone changed the
   firewall by hand.
4. **Get your phone ready.** Wi-Fi off. Open the app, then
   [checkip.amazonaws.com](https://checkip.amazonaws.com), and note the address.
   If it is long with colons (IPv6), use the default address in Beat 3 instead.
5. Put the firewall password somewhere you can paste it from, off screen.

**Demo in the evening?** On sandbox the firewall is stopped at 6:05 PM and 10:05
PM Phoenix time. Turn off that schedule in AAP first.

**Tabs, in order:**

1. AAP → **Templates**, filtered to `Palo Alto`
2. The app, `http://<outside_host>`
3. The status page, `http://<outside_host>:8080`. It must **not** load yet
4. AAP → **Jobs**
5. The firewall admin page → **Policies → Security**

`outside_host` and `admin_url` are on the firewall's host in AAP. Click through
the warning on tab 5 now, because the certificate is self-signed. The admin page
opens only from the address the build was given, by default the laptop that last
ran `config.yml`.

**Clear the pop-ups now too.** Chrome may warn that tabs 2 and 3 are not secure,
because the demo app is plain `http`. The firewall opens with a welcome message
and a question about usage data.

---

## The arc

| Time | Beat | On screen |
|---|---|---|
| 0–2 | One rule at a time | The app loads; the status page does not |
| 2–7 | The change request | The workflow, the approval, the status page |
| 7–11 | The attacker | Your phone, then the Jobs list |
| 11–15 | The change nobody mentioned | The firewall, then the list of differences |
| 15–17 | The honest bits | Nothing. Look at them |
| 17–20 | Close | One question |

---

## 0–2 · One rule at a time

Show the app. Then show the status page spinning.

![The app, opened through the firewall](../../../../images/panos-app-page.png)

> **"Same server, two pages. One has a firewall rule and one doesn't. How long
> does it take to get the second one opened where you work?"**

---

## 2–7 · The change request

Launch **`Palo Alto Day 2 - 0 Firewall Change Request`** and keep the defaults:

| Question | Pick |
|---|---|
| Who needs access | `any` |
| Port | `8080` |
| Reason | `Monitoring team needs the status page` |

It stops at **Firewall Change Approval**.

![The change request waiting for a person, in AAP](../../../../images/panos-approval.png)

Open the first job's log and show who,
where, why, and the one rule it will add.

> **"It asked the firewall first. If a rule already allowed this, it would have
> named that rule and stopped, and nobody would have been bothered."**

Approve it. The rule takes about a minute and a half to go in. **Fill it** by
showing the workflow graph. Then refresh the status page.

![The status page, now that a rule allows it](../../../../images/panos-status-page.png)

On the firewall, refresh the rules and open the new one. Its description holds
the reason.

![The firewall's security rules, with the new one](../../../../images/panos-security-rules.png)

---

## 7–11 · The attacker

Hold up the phone and refresh the app. It loads.

Launch **`Palo Alto Day 2 - Raise an Attack Alert`** with the phone's address.
**Go straight to Jobs** and take your hands off the keyboard.

**`Palo Alto Day 2 - Block an Attacker`** appears by itself. Refresh the phone:
nothing loads.

> **"I sent an alert. I didn't launch that second job."**

On the firewall, open **Monitor → Logs → Traffic** and filter with
`( rule eq 'blocked-by-aap' )`. Every refresh of the phone is a dropped line.

> **"Don't take Ansible's word for it. Here's the firewall's."**

The times there are Pacific, because that is the firewall's clock.

Launch **`Palo Alto Day 2 - Unblock an Address`** with the same address, and
refresh the phone.

**No phone?** Keep the default address, which belongs to nobody. Show the block
job's last line: `The firewall now applies: blocked-by-aap`.

**Do not use your laptop's address.** The job refuses it, and shows as failed.
That is a good answer to "what if the alert is wrong?", if someone asks.

---

## 11–15 · The change nobody mentioned

On the firewall, **Policies → Security**: open `web-app-80`, set **Action** to
**Deny**, click **OK**, then **Commit**. The app stops loading.

> **"It's Friday, someone's troubleshooting, and they forget to put it back."**

Launch **`Palo Alto Day 2 - 0 Undo a Manual Change`**. Open the first job's log:
it lists the setting that changed, before and after.

Approve it. Putting the backup back takes just over two minutes. **Talk through
it** with the first honest bit. Then refresh the app.

---

## 15–17 · The honest bits

Say all three:

1. One firewall, not a pair, and no Panorama. This is the pattern, not your
   network.
2. The undo puts back everything. It does not let you pick which changes to keep.
3. The alert was mine. In production it comes from your own security tool.

---

## Landing it

> **"One change you asked for, one attack you didn't, and one change nobody told
> you about. Same platform, and all three left a record."**

**Pick one** question:

- *"How many firewall requests turn out to be open already?"*
- *"If someone changed a rule by hand last Friday, how would you know?"*

---

## Recovery moves

| Symptom | Move |
|---|---|
| The change request stops at its first step | Port 8080 is already open. Read out the rule it names: that is the check working. Then launch **`Palo Alto Day 2 - Remove Access`** |
| No block job after the alert | Give it 15 seconds. Then launch **`Palo Alto Day 2 - Block an Attacker`** by hand and say so |
| The block job is red | Read out why. It refuses private addresses, ranges, AAP's address and yours |
| The phone still loads the app | It is on Wi-Fi, or its address changed. Show the block job's last line instead |
| Undo a Manual Change stops at its first step | Nothing differs. You clicked OK but did not **Commit** |
| Admin page will not load | You changed networks since the build. Skip Beat 4 and show Beat 3 twice, once with each address |
| The build fails on the Palo Alto terms | Open the link it prints, accept the terms in AWS, launch again |

### After the meeting

Launch **`Palo Alto Day 1 - Stop`**, or **`Palo Alto Day 1 - Teardown`** if you
are done with it. It costs money every hour it runs.
