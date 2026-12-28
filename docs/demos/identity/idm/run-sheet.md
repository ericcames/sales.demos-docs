# Run sheet: Identity with IdM and Active Directory

**This is the page you hold while presenting.** The narrative behind each beat is
in [`talk-track.md`](talk-track.md). Rehearse from that, present from this.

| | |
|---|---|
| **Length** | 20 minutes (17 + 3 for questions) |
| **Audience** | Linux sysadmins, identity teams, security or audit |
| **Needs an environment?** | Yes, on OpenShift Virtualization |
| **Assets** | The AAP UI, two terminals, a private browser window |

---

## Before you start (30 minutes ahead)

1. **Is there a joined web server?** The nightly teardown removes it. Launch
   **`Linux Day 1 - 0 Workflow`** with **Join IdM** set to `yes`.
2. **Launch `AD Day 1 - 3 Trust`.** It takes about a minute and checks the whole
   chain: AD, the trust, and what the web server allows. Green means Beats 1 and 3
   will work.
3. **Clean up the last demo.** Launch **`IdM - Manage User`** with `newhire` and
   `absent`.
4. **Copy the demo password** (`idm_user_password` in the vault) somewhere you can
   paste it from, off screen. Every demo user has it.
5. **Paste this into the terminal you will use**, with your environment's name,
   then try one sign-in:

   ```bash
   signin() { virtctl ssh -n sales-demos-<env> -t '-o PubkeyAuthentication=no' \
     -t '-o NumberOfPasswordPrompts=1' --username "$1" vm/web-lnx-1; }

   signin webops
   ```

   It turns your own SSH keys off. The server allows four attempts and counts
   each key, so without this a refusal can say "Too many authentication failures",
   or you never get a password prompt.

**Tabs, in order:**

1. Terminal 1, large font
2. AAP → **Templates**, filtered to `IdM`
3. The AAP sign-in page, in a private window
4. The IdM web UI, `idm_ui` in `env-urls.yml`, signed in as `admin`

---

## The arc

| Time | Beat | On screen |
|---|---|---|
| 0–3 | What one person may do | Terminal: `webops` |
| 3–8 | The new hire | The form, then the terminal, twice |
| 8–12 | Someone from Active Directory | Terminal: `ad-admin`, then `ad-user` |
| 12–15 | The same people in AAP | The private window |
| 15–17 | The honest bits | Nothing. Look at them |
| 17–20 | Close | One question |

---

## 0–3 · What one person may do

Run `signin webops`, then:

```bash
sudo systemctl restart httpd     # works
sudo cat /etc/shadow             # refused
```

> **"Nobody created this account on this server. And nobody edited sudoers."**

---

## 3–8 · The new hire

Launch **`IdM - Manage User`**:

| Question | Pick |
|---|---|
| Username | `newhire` |
| First name, last name | `New`, `Hire` |
| State | `present` |
| Groups | `web-operators` |

It takes about 20 seconds. Then sign in as `newhire`:

```bash
signin newhire
```

> **"One form. That's every web server they need, and nothing else."**

Sign out. Launch it again with `newhire` and `disabled`. Try the same sign-in: it
is refused.

> **"Eight seconds. How long is it today, for every server they could reach?"**

---

## 8–12 · Someone from Active Directory

```bash
signin ad-admin@ad.lab
id
```

Point at two names on that line: `domain admins@ad.lab` and `linux-admins`.

> **"The first one is Active Directory's. The second one is ours. That's the whole
> integration."**

If you show `sudo`, it asks for the same password again.

Sign out, and run `signin ad-user@ad.lab` with the same password. It says
`Permission denied`.

> **"Right password, real account, wrong group."**

---

## 12–15 · The same people in AAP

In the private window, pick **IdM (idm.lab)** and sign in as `auditor`. Open
**Templates** and search for `Day 1`. Every template is listed, and every launch
button is greyed out.

![What the auditor sees: every template, with the launch buttons greyed out](../../../images/idm-auditor-templates.png)

> **"Same directory. They can see every job that ran, and they can't run one."**

Sign out, and sign in as `ad-jr-dev`, a junior developer who exists only in Active
Directory. Open **Access Management** → **Teams**: they are in
`Sales Demos - Developers`.

> **"This one is in Active Directory. AAP asked it directly, and the group decided
> the team."**

---

## 15–17 · The honest bits

Say all three:

1. One IdM server and one domain controller. In production you would have replicas
   of both.
2. The trust is one way. AD users can use the Linux servers; IdM users cannot sign
   in to Windows.
3. The demo users share a password, and there is no second factor here.

---

## Landing it

> **"One place says who gets in. Git says why. And the server is the one that
> tells you it's true."**

**Pick one** question:

- *"When someone leaves, how do you know you got every server?"*
- *"Who can tell me, today, what your admins are allowed to run with sudo?"*

---

## Recovery moves

| Symptom | Move |
|---|---|
| `webops` cannot sign in | The web server did not join IdM. Show `Linux Day 1 - 6 Join IdM`'s log from an earlier run, and move to Beat 4 |
| `ad-admin@ad.lab` is not known | Launch **`AD Day 1 - 3 Trust`**. It refreshes the server and checks it |
| `IdM - Manage User` fails at once | Read out its message. It refuses names that git defines, which is worth showing |
| AAP does not offer **IdM (idm.lab)** | Launch **`IdM Day 2 - Link AAP Login`** |
| AAP refuses `ad-jr-dev` | Launch **`AD Day 1 - 4 Link AAP Login`**. It takes about a minute |
| Everything is down | Open `idm_objects.yml` on GitHub and talk through the two sudo rules |

---

## Afterwards

Launch **`IdM - Manage User`** with `newhire` and `absent`. Leave the identity
servers up.
