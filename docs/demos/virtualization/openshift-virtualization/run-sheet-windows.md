# Run sheet: OpenShift Virtualization for Windows administrators

**This is the page you hold while presenting to a Windows audience.** Thirty
minutes, on a live environment. For Linux administrators, or with no environment,
use the [Linux run sheet](run-sheet.md).

| | |
|---|---|
| **Length** | 30 minutes (25 + 5 for questions) |
| **Audience** | Windows administrators, and the platform and security teams they work with |
| **Needs an environment?** | **Yes.** The committed screenshots are all from Linux runs |
| **Status** | **Draft.** Every step has been run on sandbox, but nobody has presented it start to finish |

---

## Pick your path first

**A Windows build takes 12 to 28 minutes, so it can outlast your talk.** About five
minutes of it is Windows finishing its first boot. No automation shortens that.

| Path | Choose it when | What you do |
|---|---|---|
| **A: a server you built earlier** (safest) | You have 30 minutes or less, or have not tested today | Build the server beforehand, and show the finished run in AAP |
| **B: build it live** | You built one today and know how long it took | Launch before you say hello, and talk while it runs |

Both paths use a finished server for the break and fix at 14 minutes. **On path B,
have one ready in another role**, such as `app`, so nothing waits on the build.

---

## Before you start (an hour ahead)

1. Launch **`Windows Day 1 - 0 Workflow`**: hypervisor `ocpvirt`, size `large`, role
   `app`, one server. Let it finish.
2. Open its web page, then its compliance report at
   `<web page>/compliance/report.html`. The
   score should be 100%.
3. Run **`Windows Day 2 - 0 Break Fix`** once. It takes about a minute and a half.
4. If the server is a day old or something looks wrong, launch
   **`Windows Day 1 - Repair`** (about 7 minutes) instead of rebuilding.

**Check the time.** The nightly teardown removes demo servers at about 6 PM
(America/Phoenix).

**Tabs, in order:**

1. AAP → **Templates**, filtered to `Windows Day 1`
2. The finished workflow run, on its graph
3. The server's web page
4. Its compliance report
5. AAP → **Templates** → `Windows Day 2 - 0 Break Fix`

**Path B only:** launch `Windows Day 1 - 0 Workflow` again with role `web`, before
anyone joins.

---

## The arc

| Time | Beat | On screen |
|---|---|---|
| 0–3 | Cold open: the finished server | Web page |
| 3–6 | The problem, in their words | Nothing |
| 6–8 | The whole interface is a short form | The survey |
| 8–14 | What happens behind the button | The workflow graph |
| 14–21 | Break it, prove it, fix it, prove it | Break Fix run, compliance report |
| 21–25 | Why a Windows administrator should care | The repo |
| 25–28 | The honest bits | Nothing |
| 28–30 | Close | One question |

---

## 0–3 · Cold open

Show the web page. Point at the hostname and the size, and nothing else.

> **"This is a Windows Server 2022 machine running on OpenShift. Nobody opened a
> console, clicked through setup, or logged in to it. Let me show you what did
> happen."**

---

## 3–6 · The problem

No screen. Ask, then let them answer:

> **"Walk me through what happens today when someone asks you for a Windows
> server."**

Listen for: the template nobody has updated, the patching that happens "later", the
hardening guide that is a PDF, and who deletes the server afterwards.

---

## 6–8 · The form

Open the launch form for `Windows Day 1 - 0 Workflow`. Do not launch it.

| Question | Pick | Say |
|---|---|---|
| Hypervisors | `ocpvirt` | *"AWS and Azure are on the same list."* |
| VM size tier | `large` | *"A size, not a spec sheet."* |
| Workload role | `web` | |
| How many VMs | `1` | |
| Join AD | `no` | *"It can join the domain as part of the build."* |
| Remote Desktop from | leave empty | *"That one is for AWS and Azure."* |

> **"There is no question for which environment. That would be one wrong click away
> from building in the wrong place."**

---

## 8–14 · Behind the button

Show the finished graph (path A) or the running one (path B).

```
1 Provision → 2 Patch → 3 Configure → 4 Compliance Scan → 5 Check and Gather Facts
```

**Provision.** The server is a copy of an image that is already hardened.

> **"The machine exists in about half a minute. The rest is Windows finishing its
> first boot, then patching, IIS and checks."**

**Patch.** On Linux, step 2 registers the server with Red Hat. Windows has nothing
to register, so step 2 is Windows Update. It installs **one** update, to keep the
demo short. Say so.

**Configure.** Installs IIS and the page. Until then the address answers 503, and
that is correct: the server exists and has nothing to serve yet.

**Compliance Scan.** Lead into the next beat:

> **"The last thing it does before the final check is prove the hardening is still
> there. Let's test that."**

**On path B, do not wait for the build.** Move on when the clock says 14, and come
back to the graph at the close.

---

## 14–21 · Break it, prove it, fix it, prove it

This is the beat a Windows audience remembers.

1. Show the compliance report at 100%.
2. Launch **`Windows Day 2 - 0 Break Fix`**. Four steps: break, scan, fix, scan.
3. When the first scan finishes, reload the report. One control now fails: CIS
   2.3.6.6, which requires a strong session key.

    > **"Someone changed one registry value. Nothing crashed and nobody noticed.
    > The scan did."**

4. When the last scan finishes, reload again. It is back to 100%.

Measured on sandbox on 2026-12-24: 80 seconds for the whole workflow (workflow job
108), with the OpenShift server going from 96% to 100%.

!!! warning "It runs on every Windows demo server"
    Break Fix changes all of them, including the one you are building on path B. If
    that build is still running, launch **`Windows Day 2 - Break Compliance`** and
    then `Compliance Scan`, `Fix Compliance` and `Compliance Scan` again. Each asks
    for a **Limit** at launch: enter the finished server's name.

**Then show the exceptions on the same report.**

> **"Sixteen exceptions, and every one has a reason written next to it. Fifteen
> belong to the image: they would cut the connection doing the hardening. One is
> ours, so that automation can sign in."**

**Do not call the percentage an audit.** It covers the controls the report checks,
not the whole CIS benchmark, and the report says so.

---

## 21–25 · Why a Windows administrator should care

Land three things:

1. **Patching is part of the build**, not a ticket for later.
2. **The hardening can be checked at any time**, by the same job, on every server.
3. **There is nothing to install on the server.** AAP signs in over WinRM, the way
   they may already do with PowerShell.

---

## 25–28 · The honest bits

- **A full patch run takes far longer than this.** We install one update. All of
  them can take 45 minutes or more.
- **There is no OpenSCAP for Windows**, so step 4 reads settings back from the
  server. It is a check, not a certified scan.
- **No live migration here.** The lab is a single node.
- **On AWS and Azure the image is the vendor's**, not our hardened one, and scores
  much lower. See [AWS](../aws.md) and [Azure](../azure.md).

---

## 28–30 · Landing it

Path B: go back to the graph. If the build finished, open the new page.

> **"Everything you saw, from the build to the hardening checks, is code in a public
> repository."**

Ask **one** question:

- *"Which Windows server do you rebuild most often?"*
- *"How do you know today that a server is still hardened the way it was built?"*

---

## Recovery moves

| Symptom | Move |
|---|---|
| Patch runs long | Normal. It waits about five minutes for the first boot. Go to the break and fix |
| The page still answers 503 | Configure has not finished. Show the other server |
| Anything else stalls | Do not debug in front of them. Switch to the finished server |

More detail: [timings](timings.md), [objections](objections.md#does-this-do-windows),
and [how the Windows copy works](architecture.md#windows).

---

## Where the words come from

| Claim | Source |
|---|---|
| Build times and the first-boot wait | [`timings.md`](timings.md) |
| The survey questions and the five steps | [`controller_workflows.yml`](https://github.com/ericcames/sales.demos/blob/f6b4b791291365d547c1173489f391b69420d4ee/inventory/group_vars/aap/controller_workflows.yml) (`Windows Day 1 - 0 Workflow`) |
| What Break Fix changes | [`break_windows_compliance.yml`](https://github.com/ericcames/sales.demos/blob/f6b4b791291365d547c1173489f391b69420d4ee/playbooks/break_windows_compliance.yml) |
| 96% to 100% | [ericcames/sales.demos#975](https://github.com/ericcames/sales.demos/issues/975) |
| Sixteen exceptions, each with a reason | [`windows_compliance` defaults](https://github.com/ericcames/sales.demos/blob/f6b4b791291365d547c1173489f391b69420d4ee/playbooks/roles/windows_compliance/defaults/main.yml) |

---

## Still to do

A rehearsal and Windows screenshots, tracked in
[ericcames/sales.demos-docs#192](https://github.com/ericcames/sales.demos-docs/issues/192).
