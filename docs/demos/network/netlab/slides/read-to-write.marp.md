---
marp: true
theme: aap
paginate: true
html: true
header: 'Network automation · from read to write'
---

<!-- _class: title -->
<!-- _paginate: false -->
<!-- _header: ' ' -->

# Automating your network,<br>one small step<br>at a time

Red Hat Ansible Automation Platform · Network team session

<!--
Speaker: "We start with jobs that only read. We end with one change, and a person approves it. You'll see every command before it's sent."
-->

---

## Who is in the room

<div class="cols">
<div>

### You don't care about

- YAML
- How servers are patched
- One more vendor's dashboard

</div>
<div>

### You care intensely about

- **Whether this can take the network down**
- **Who changed what, and when**
- The device only one person understands

</div>
</div>

<br>

<p class="big">So nothing changes until you've seen the commands.</p>

---

## Crawl, walk, run

<div class="steps">
<div class="step s1"><span class="youarehere">Start here</span><h3>Crawl · Read</h3><p>One question to every vendor. A report, a backup, a history. Changes nothing.</p></div>
<div class="step s2"><h3>Walk · First change</h3><p>Compare with your standard. See the commands. Make one small, harmless change.</p></div>
<div class="step s3"><h3>Run · Repair</h3><p>A change made by hand is found. A person approves the fix. The fix is proven.</p></div>
</div>

<p class="small">Each stage earns the next one. Stop at any of them and you still have something useful.</p>

---

## The lab: three vendors, four devices

<div class="flow">
<div class="node"><b>rtr3</b>Juniper</div>
<div class="arrow">–</div>
<div class="node"><b>rtr1</b>Cisco</div>
<div class="arrow">–</div>
<div class="node"><b>rtr2</b>Arista</div>
<div class="arrow">–</div>
<div class="node"><b>rtr4</b>Arista</div>
</div>

<br>

- The vendors' **own software**, running as virtual machines
- The same commands and collections as for hardware
- They really route to each other: OSPF and BGP are up

<!--
Speaker: Say "devices", not "routers". Two are switches and one is a firewall.
-->

---

## How it connects

<div class="flow">
<div class="node"><b>You</b>click Launch</div>
<div class="arrow">→</div>
<div class="node aap"><b>Automation Platform</b>runs the job, keeps the log</div>
<div class="arrow">→</div>
<div class="node cred"><b>Execution node</b>a small server beside the devices</div>
<div class="arrow">→</div>
<div class="node"><b>Devices</b>over SSH</div>
</div>

<div class="cols">
<div>

- **The person launching never sees the password**
- Role-based access: who can launch which job
- Every run recorded: who, when, what it said

</div>
<div>

- Nothing to install on a device
- A branch office works the same way: one node, near the devices
- Safe jobs carry a **`read-only` label**

</div>
</div>

---

<!-- _class: divider -->
<!-- _header: ' ' -->

<div class="kicker">Crawl</div>

# Three jobs that<br>change nothing

---

## One question, three vendors

<div class="cols">
<div>
<div class="job">
<div class="bar"><span class="name">Network Lab Day 2 - Report</span><span class="badge ro">Read-only</span></div>
<div class="body">

One playbook asks **every device, from every vendor**, and draws what it finds.

Model, version, serial number, interfaces, neighbors and routing.

</div>
</div>
</div>
<figure class="screenshot">
<img src="../../../../images/netlab-report.png" alt="The report page, listing each device's model, version, interfaces and routing">
<figcaption>Nobody drew this. The devices were asked, a minute ago.</figcaption>
</figure>
</div>

<!--
Speaker: "When was your network diagram last right?" Screenshot is real (sandbox, 2026-12-30).
-->

---

## The change nobody mentioned

<div class="cols">
<div>
<div class="job">
<div class="bar"><span class="name">Network Lab Day 2 - Backup</span><span class="badge ro">Devices untouched</span></div>
<div class="body">

Reads every configuration and commits it to a **private Git repository**.

One commit for each run that found a change.

</div>
</div>
</div>
<div>

```text
 interface GigabitEthernet2
+ description changed on a Friday
```

<p class="small">You know what changed, on which device, and since when. Illustrative commit.</p>

</div>
</div>

---

<!-- _class: divider -->
<!-- _header: ' ' -->

<div class="kicker">Walk</div>

# Your first change

---

## Is everything the way we agreed?

<div class="cols">
<div>
<div class="job">
<div class="bar"><span class="name">Network Lab Day 2 - Check Standards</span><span class="badge ro">Read-only</span></div>
<div class="body">

Compares each device with **one written standard**: which server it asks for the time.

If a device differs, it shows **the exact commands** that would fix it, and sends nothing.

</div>
</div>
</div>
<div>

```text
rtr1: would be fixed with
  ntp server vrf clab-mgmt 172.20.20.1
  no ntp server vrf clab-mgmt 203.0.113.9

Checked 3, 1 with drift.
Nothing was changed.
```

<p class="small">Real output. The vendor's own commands, ready for you to review.</p>

</div>
</div>

<!--
Speaker: Why time servers? Wrong time means logs that don't line up, and fixing it stops no traffic.
-->

---

## The first change should be boring

<div class="cols">
<div>
<div class="job">
<div class="bar"><span class="name">Network Lab Day 2 - Set Banner</span></div>
<div class="body">

Sets the message people see when they log in. It carries **no traffic**.

Run it twice and the second run does nothing, because it's already right.

Start with one router. Then **all four devices, three vendors**, from the same job.

</div>
</div>
</div>
<div>

```text
Network Lab

AUTHORIZED USERS ONLY
If you were not given access to this
device, log out now.

Managed by Ansible. Changes made by
hand will be found.
```

<p class="small">What the next person to log in sees (shortened).</p>

</div>
</div>

---

<!-- _class: divider -->
<!-- _header: ' ' -->

<div class="kicker">Run</div>

# Find it, ask,<br>fix it, prove it

---

## One workflow, one person in charge

<div class="flow">
<div class="node"><b>Check</b>does it differ?</div>
<div class="arrow">→</div>
<div class="node cred"><b>Approve</b>a person decides</div>
<div class="arrow">→</div>
<div class="node aap"><b>Fix</b>only those commands</div>
<div class="arrow">→</div>
<div class="node"><b>Prove</b>check again</div>
<div class="arrow">→</div>
<div class="node"><b>Back up</b>a commit in git</div>
</div>

<br>

<div class="cols">
<div>

- **No drift?** It stops, and nobody is asked
- **Rejected?** Nothing is sent, and the ticket stays open

</div>
<div>

- **Fix didn't work?** The run fails and says so
- **ServiceNow** gets an incident first, and it closes only after the proof

</div>
</div>

<!--
Speaker: Automation Orchestrator runs this workflow. It is an incident, not a change request. Say so if asked.
-->

---

## What the approver sees

<br>

> **Network lead: rtr1 differs from the time server standard. Approve sending these commands to it? (Incident INC0011705)**
>
> `ntp server vrf clab-mgmt 172.20.20.1`
> `no ntp server vrf clab-mgmt 203.0.113.9`

<br>

<p class="big">Not "trust me". The device, the exact commands, and the ticket.</p>

---

## What your team just learned

<div class="cols">
<div>

- **One playbook** · three vendors
- **A standard as data** · written once, checked any time
- **Show, then do** · the commands before the change
- **Approval** · a person, not a script
- **Proof** · matching the standard, not a green job

</div>
<div class="card">
<h3>The same pieces for the next standard</h3>
Logging, access lists and interfaces work the same way. Only the standard changes.
</div>
</div>

---

## What's next

<div class="cols-3">
<div class="card now"><h3>✓ Read</h3>Facts, report, backup</div>
<div class="card now"><h3>✓ Change</h3>Check a standard, fix it after approval, prove it</div>
<div class="card"><h3>Grow</h3>Your devices, your standards, your approvers. Then let a change start the check itself.</div>
</div>

<br>

<p class="small">Built on open projects: redhatautomation/containerlab_azure, network-automation/toolkit, rhpds/zt-network-automation-workshop, containerlab and vrnetlab. Drift idea: Mark Lowcher's network_drift.</p>

---

<!-- _class: title -->
<!-- _paginate: false -->
<!-- _header: ' ' -->

# Questions?

Start Monday: pick one standard, and check it.
