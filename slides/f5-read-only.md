---
marp: true
theme: aap
paginate: true
html: true
header: 'F5 automation · read-only first'
---

<!-- _class: title -->
<!-- _paginate: false -->
<!-- _header: ' ' -->

# Automating your F5,<br>starting with nothing<br>that changes it

Red Hat Ansible Automation Platform · Network team session

<!--
Speaker: Set the tone in one sentence. "Nothing we run today can change your BIG-IP. That's on purpose."
-->

---

## Who is in the room

<div class="cols">
<div>

### You don't care about

- Ansible syntax
- Yet another console
- Speed claims

</div>
<div>

### You care intensely about

- **Who can touch the load balancer**
- **What happens when something goes wrong**
- Whether the change record is honest

</div>
</div>

<br>

<p class="big">So we start where nothing can go wrong.</p>

<!--
Speaker: Name their worries before they do. Don't tell the network team they're the bottleneck.
-->

---

## Crawl, walk, run

<div class="steps">
<div class="step s1"><span class="youarehere">Today</span><h3>Crawl · Read</h3><p>Ask the BIG-IP questions. Facts, health, backups, audits. Changes nothing.</p></div>
<div class="step s2"><h3>Walk · Change</h3><p>Small, reviewed changes: a pool member, a profile, a whole app as code.</p></div>
<div class="step s3"><h3>Run · Self-service</h3><p>Rolling patching, change windows, events that trigger the fix.</p></div>
</div>

<p class="small">Each stage earns the next one. Nobody skips a step.</p>

---

## Why read-only first

<div class="cols-3">
<div class="card now"><h3>Zero blast radius</h3>Every job today only <b>reads</b>. The worst case is a wrong answer, not an outage.</div>
<div class="card now"><h3>Real gear, real answers</h3>Learn on <b>your</b> BIG-IP, not a lab toy. The output is useful on day one.</div>
<div class="card now"><h3>Trust is built</h3>The team sees exactly what the tool does, every run, before anyone asks it to change something.</div>
</div>

<br>

> *"Automation should earn write access the same way a new engineer does."*

---

## How it connects

<div class="flow">
<div class="node"><b>You</b>click Launch</div>
<div class="arrow">→</div>
<div class="node aap"><b>Automation Platform</b>runs the job, keeps the log</div>
<div class="arrow">→</div>
<div class="node cred"><b>Credential</b>stored, never shown</div>
<div class="arrow">→</div>
<div class="node"><b>BIG-IP</b>iControl REST API</div>
</div>

<div class="cols">
<div>

- **The person launching never sees the admin password**
- Role-based access: who can launch which job
- Every run recorded: who, when, what it said

</div>
<div>

- Same playbook from a laptop or the platform
- Certified F5 collection: `f5networks.f5_modules`
- Nothing to install on the BIG-IP

</div>
</div>

---

<!-- _class: divider -->
<!-- _header: ' ' -->

<div class="kicker">Crawl</div>

# Four jobs that<br>change nothing

---

## Job 1 · What is this BIG-IP?

<div class="cols">
<div>
<div class="job">
<div class="bar"><span class="name">F5 Day 2 - Gather Facts</span><span class="badge ro">Read-only</span></div>
<div class="body">

Reads version, platform, serial, every virtual server, and every pool member's health.

Answers *"is that member in the pool, and is it healthy?"* separately.

</div>
</div>
</div>
<div>

```text
TASK [Show the BIG-IP]
ok: [bigip01] => {
  "Version:       17.1.x",
  "Platform:      BIG-IP Virtual Edition",
  "Serial number: <serial>"
}
TASK [Show the virtual servers]
ok: app_vs: 10.0.1.10:443, available, pool app_pool
TASK [Show the servers in each pool]
ok: web1: up, in the pool
ok: web2: up, in the pool

PLAY RECAP  bigip01  ok=4  changed=0
```

</div>
</div>

<!--
Speaker: Point at changed=0. That number is the whole session.
Output is illustrative; replace with a screenshot at the next F5 build.
-->

---

## Job 2 · Is the app really load-balanced?

<div class="cols">
<div>
<div class="job">
<div class="bar"><span class="name">F5 Day 1 - 9 Check</span><span class="badge ro">Read-only</span></div>
<div class="body">

Opens the app **20 times, the way a visitor does**, counts which server answered, and confirms HTTP redirects to HTTPS.

Fails loudly if any server took zero visits.

</div>
</div>
</div>
<div class="shot">
<b>Screenshot: Check job output</b>
Visits per server: web1 = 10, web2 = 10<br>
<span class="small">capture at the next F5 build</span>
</div>
</div>

---

## Job 3 · Back it up before anyone asks

<div class="cols">
<div>
<div class="job">
<div class="bar"><span class="name">F5 Day 2 - Backup Config</span><span><span class="badge ro">Read-only</span><span class="badge new">Proposed</span></span></div>
<div class="body">

Reads the running configuration and keeps a copy with a fingerprint.

Run it nightly: *"did anything change since last week?"* becomes a one-line answer.

</div>
</div>
</div>
<div class="shot">
<b>Screenshot: Backup job output</b>
config saved · sha256 fingerprint<br>
<span class="small">job not built yet</span>
</div>
</div>

---

## Job 4 · Does it meet our standard?

<div class="cols">
<div>
<div class="job">
<div class="bar"><span class="name">F5 Day 2 - Audit</span><span><span class="badge ro">Read-only</span><span class="badge new">Proposed</span></span></div>
<div class="body">

Compares the BIG-IP to **your** standard and reports pass or fail:

- NTP and syslog servers
- Login banner
- Software version
- Certificates expiring soon

</div>
</div>
</div>
<div class="shot">
<b>Screenshot: Audit report</b>
5 checks · 4 pass · 1 fail<br>
<span class="small">job not built yet</span>
</div>
</div>

<!--
Speaker: The failed check is the hook for "walk". Fixing it is a write job, and they've now seen exactly how jobs behave.
-->

---

## What your team just learned

<div class="cols">
<div>

- **Inventory** · what devices we manage
- **Credentials** · stored once, never shown
- **Job templates** · a button for a playbook
- **Job history** · who ran what, and what it said
- **Access control** · who may press which button

</div>
<div class="card">
<h3>Same building blocks, every stage</h3>
Write jobs use exactly the same pieces. The only new thing is what the playbook does, and you'll read it before it runs.
</div>
</div>

---

## What's next · Walk, then run

<div class="cols-3">
<div class="card now"><h3>✓ Read</h3>Facts, check, backup, audit</div>
<div class="card"><h3>App as code</h3>Certificate, profiles, pool, virtual server built and removed by a job. Nobody needs the admin password.</div>
<div class="card"><h3>Rolling patching</h3>Take a server out, patch, reboot, check, put it back. One at a time, app stays up.</div>
</div>

<br>

<p class="small">Next session: the F5 patching demo, on the same BIG-IP.</p>

---

<!-- _class: title -->
<!-- _paginate: false -->
<!-- _header: ' ' -->

# Questions?

Start Monday: run **Gather Facts** against one BIG-IP.
