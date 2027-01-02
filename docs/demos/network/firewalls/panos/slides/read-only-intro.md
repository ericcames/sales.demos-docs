# Intro: start with jobs that change nothing

A 30-minute introduction for a network security team that is wary of
automation touching its firewall. Every job in it only reads the firewall. The
team watches what automation does, run by run, before anyone asks it to change
a rule.

| | |
|---|---|
| **Length** | 30 minutes: about 15 of slides, then about 15 live in AAP |
| **Audience** | Network security engineers, and whoever approves firewall changes |
| **Reader** | The Ansible pre-sales engineer presenting it |
| **Needs a live environment?** | For the live half: the firewall from `Palo Alto Day 1 - 0 Workflow`. The slides stand alone |
| **Status** | **Draft** ([#204](https://github.com/ericcames/sales.demos-docs/issues/204)). All five jobs are built and the screenshots are real. The job output on the slides is illustrative, and the deck has not been rehearsed |

[Present the slides](read-only-intro.html){ .md-button .md-button--primary }
[Download for Google Slides](read-only-intro.pptx){ .md-button }

In the browser, press **F** for full screen and **P** for the presenter view
with speaker notes. In Google Slides, choose **File → Import slides** and pick
the downloaded file. Each slide arrives as an image, so change the deck by
editing its source, not in Slides.

<iframe src="/sales.demos-docs/demos/network/firewalls/panos/slides/read-only-intro.html" title="Palo Alto: start with jobs that change nothing — slides" style="width: 100%; aspect-ratio: 16 / 9; border: 1px solid #d2d2d2;" loading="lazy"></iframe>

---

## The five jobs

In AAP, filter the templates by the **`read-only`** label to show the room
exactly what today covers. Backup has no label because it writes to the backup
repository, but it never changes the firewall.

| Job template | What it reads |
|---|---|
| `Palo Alto Day 2 - Gather Facts` | Model, version, sessions, every zone, and every rule with how often it was used |
| `Palo Alto Day 1 - 6 Check` | The app answers from outside, and a port with no rule does not |
| `Palo Alto Day 2 - 1 Check Request` | Whether some access is already allowed, and by which rule |
| `Palo Alto Day 2 - Backup` | The running configuration, committed to the private backup repository |
| `Palo Alto Day 2 - Compare with Backup` | What changed since the last backup, and who committed last |

!!! warning "Launch Compare with Backup with `expect: none`"
    Its default is `expect: difference`, which **fails** when the firewall
    matches its backup. That is how it stops the drift workflow in the full
    demo. For this intro, add `expect: none` in the launch prompt's extra
    variables so a clean firewall shows green.

**Check Request** fails, on purpose, when the access is already allowed: it
names the rule and stops. Say so before you launch it.

**What the demo is actually about** is trust. Every job ends with
`changed=0` on the firewall, and the team sees that for itself before
automation asks for commit rights. The next step is the
[Palo Alto demo](../README.md): change requests with approval, then blocking an
attacker.

---

## Changing the slides

The deck's source is
[`read-only-intro.marp.md`](https://github.com/ericcames/sales.demos-docs/blob/main/docs/demos/network/firewalls/panos/slides/read-only-intro.marp.md),
styled by the shared AAP theme in
[`utilities/slides/aap.css`](https://github.com/ericcames/sales.demos-docs/blob/main/utilities/slides/aap.css).
After editing either, re-render and commit the results:

```bash
utilities/render-slides.sh docs/demos/network/firewalls/panos/slides/read-only-intro.marp.md
```
