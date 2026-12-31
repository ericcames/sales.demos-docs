---
marp: true
theme: aap
paginate: true
html: true
header: 'Firewall automation · read-only first'
---

<!-- _class: title -->
<!-- _paginate: false -->
<!-- _header: ' ' -->

# Automating your firewall,<br>starting with nothing<br>that changes it

Red Hat Ansible Automation Platform · Network security team session

<!--
Speaker: Set the tone in one sentence. "Nothing we run today can change your firewall. That's on purpose."
-->

---

## Who is in the room

<div class="cols">
<div>

### You don't care about

- Ansible syntax
- How fast a rule can be added
- Another dashboard

</div>
<div>

### You care intensely about

- **Who can change the firewall, and who said yes**
- **Rules that nobody can explain**
- Automation that blocks the wrong thing

</div>
</div>

<br>

<p class="big">So we start where nothing can go wrong.</p>

<!--
Speaker: Don't say firewall teams are slow. The queue is long because each request needs checking, and automation that only reads is how that checking gets faster.
-->

---

## Crawl, walk, run

<div class="steps">
<div class="step s1"><span class="youarehere">Today</span><h3>Crawl · Read</h3><p>Ask the firewall questions. Facts, checks, backups, what changed. Changes nothing.</p></div>
<div class="step s2"><h3>Walk · Change</h3><p>A change request: check, ask for approval, add one rule, prove it works.</p></div>
<div class="step s3"><h3>Run · Respond</h3><p>An alert arrives and the attacker is blocked in seconds. Hand changes are found and put back.</p></div>
</div>

<p class="small">Each stage earns the next one. Nobody skips a step.</p>

---

## Why read-only first

<div class="cols-3">
<div class="card now"><h3>Zero blast radius</h3>Every job today only <b>reads</b> the firewall. The worst case is a wrong answer, not an outage.</div>
<div class="card now"><h3>Real gear, real answers</h3>Rule hit counts, a backup and a change report on <b>your</b> firewall. Useful on day one.</div>
<div class="card now"><h3>Trust is built</h3>The team sees exactly what the tool does, every run, before anyone asks it to change a rule.</div>
</div>

<br>

> *"Automation should earn commit rights the same way a new engineer does."*

---

## How it connects

<div class="flow">
<div class="node"><b>You</b>click Launch</div>
<div class="arrow">→</div>
<div class="node aap"><b>Automation Platform</b>runs the job, keeps the log</div>
<div class="arrow">→</div>
<div class="node cred"><b>Credential</b>stored, never shown</div>
<div class="arrow">→</div>
<div class="node"><b>Firewall</b>PAN-OS API</div>
</div>

<div class="cols">
<div>

- **The person launching never sees the admin password**
- Role-based access: who can launch which job
- Every run recorded: who, when, what it said

</div>
<div>

- Jobs that change nothing carry a **`read-only` label** you can filter on
- Certified collection: `paloaltonetworks.panos`
- Nothing to install on the firewall

</div>
</div>

<!--
Speaker: Open AAP, filter templates by the read-only label. That list is today's whole session.
-->

---

<!-- _class: divider -->
<!-- _header: ' ' -->

<div class="kicker">Crawl</div>

# Five jobs that<br>change nothing

---

## Job 1 · What is this firewall letting through?

<p class="lede"><span class="badge ro">Read-only</span><b>Palo Alto Day 2 - Gather Facts</b> · model, version, sessions, every zone, and every rule <b>with how often it was used</b>.</p>

<figure class="screenshot">
<img src="../../../../../images/panos-security-rules.png" alt="The firewall's security rules">
<figcaption>The rules it reads, as the firewall shows them. A rule used 0 times is the one nobody can explain.</figcaption>
</figure>

```text
ok: access-8080-from-any: allow outside to inside, tcp-8080, used 0 times    ·    changed=0
```

<!--
Speaker: Point at changed=0, then at "used 0 times". That rule is a question for the room: who asked for it, and is it still needed?
Job output is illustrative; the screenshot is real (sandbox, 2026-12-25).
-->

---

## Job 2 · Is the firewall really in the path?

<div class="cols">
<div>
<div class="job">
<div class="bar"><span class="name">Palo Alto Day 1 - 6 Check</span><span class="badge ro">Read-only</span></div>
<div class="body">

Opens the app **from outside, the way a visitor does**. Then tries a port with no rule and proves it **does not** answer.

The web server has no public address. The only way in is through the firewall.

</div>
</div>
</div>
<figure class="screenshot">
<img src="../../../../../images/panos-app-page.png" alt="The app, reached through the firewall">
<figcaption>The app, reached through the firewall</figcaption>
</figure>
</div>

---

## Job 3 · Is this access already allowed?

<div class="cols">
<div>
<div class="job">
<div class="bar"><span class="name">Palo Alto Day 2 - 1 Check Request</span><span class="badge ro">Read-only</span></div>
<div class="body">

Asks the firewall the question every ticket starts with. If a rule already allows it, **names the rule and stops**.

No approval is requested for a change nobody needs.

</div>
</div>
</div>
<div>

```text
TASK [Stop if it is already allowed]
fatal: Nothing to change. The rule
  "web-app-80" already allows
  203.0.113.0/24 to reach port 80.
```

<p class="small">Red here is good news: the ticket closes without a change.</p>

</div>
</div>

<!--
Speaker: This step is the first node of the change-request workflow in the full demo. Today it runs on its own.
-->

---

## Job 4 · Back it up before anyone asks

<div class="cols">
<div>
<div class="job">
<div class="bar"><span class="name">Palo Alto Day 2 - Backup</span><span class="badge ro">Firewall untouched</span></div>
<div class="body">

Reads the running configuration and commits it to a **private Git repository**, with who and why.

Every backup is a commit, so history is a `git log`.

</div>
</div>
</div>
<div>

```text
TASK [Say what happened]
ok: "Saved a new backup."
```

<p class="small">It writes to the backup repository, never to the firewall.</p>

</div>
</div>

---

## Job 5 · What changed since the last backup?

<div class="cols">
<div>
<div class="job">
<div class="bar"><span class="name">Palo Alto Day 2 - Compare with Backup</span><span class="badge ro">Read-only</span></div>
<div class="body">

Compares the firewall with its last backup and says **what is different and who committed last**.

The answer to *"did somebody change it by hand?"*

</div>
</div>
</div>
<div>

```text
TASK [Show what changed since the last backup]
ok: "Nothing. The firewall matches its backup."
```

<p class="small">Launch it with <code>expect: none</code> here. Its default fails when nothing changed, because in the full demo that stops a workflow.</p>

</div>
</div>

---

## What your team just learned

<div class="cols">
<div>

- **Inventory** · what devices we manage
- **Credentials** · stored once, never shown
- **Job templates** · a button for a playbook
- **Labels** · `read-only` marks the safe ones
- **Job history** · who ran what, and what it said

</div>
<div class="card">
<h3>Same building blocks, every stage</h3>
Change jobs use exactly the same pieces. The new parts are an approval step and a rule you read before it is added.
</div>
</div>

---

## What's next · Walk, then run

<div class="cols-3">
<div class="card now"><h3>✓ Read</h3>Facts, check, check request, backup, compare</div>
<div class="card"><h3>Change requests</h3>Check, ask for approval, add one rule with the reason on it, prove it works.</div>
<div class="card"><h3>Respond</h3>An alert blocks the attacker in seconds. A hand change is found and the backup put back.</div>
</div>

<br>

<p class="small">Next session: the Palo Alto demo, on the same firewall.</p>

---

<!-- _class: title -->
<!-- _paginate: false -->
<!-- _header: ' ' -->

# Questions?

Start Monday: run **Gather Facts** and find your rules used 0 times.
