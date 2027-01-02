# Intro: start with jobs that change nothing

**Start here.** A 30-minute introduction for a network team that is wary of
automation touching its load balancer. Every job in it only reads the BIG-IP.
The team watches what automation does, run by run, before anyone asks it to
change anything.

| | |
|---|---|
| **Length** | 30 minutes: about 15 of slides, then about 15 live in AAP |
| **Audience** | Network and load balancer engineers |
| **Reader** | The Ansible pre-sales engineer presenting it |
| **Needs a live environment?** | For the live half. The slides stand alone |
| **Status** | **Draft** ([#198](https://github.com/ericcames/sales.demos-docs/issues/198)). Screenshots are placeholders, and two of the four jobs are proposed, not built |

[Present the slides](read-only-intro.html){ .md-button .md-button--primary }
[Download for Google Slides](read-only-intro.pptx){ .md-button }

In the browser, press **F** for full screen and **P** for the presenter view
with speaker notes. In Google Slides, choose **File → Import slides** and pick
the downloaded file. Each slide arrives as an image, so change the deck by
editing its source, not in Slides.

<iframe src="/sales.demos-docs/demos/network/load-balancers/f5/slides/read-only-intro.html" title="F5: start with jobs that change nothing — slides" style="width: 100%; aspect-ratio: 16 / 9; border: 1px solid #d2d2d2;" loading="lazy"></iframe>

---

## The 60-second version

1. **Name the worry.** Who can touch the load balancer, and what happens when
   something goes wrong.
2. **Crawl, walk, run.** Reading comes first, then small reviewed changes, then
   self-service. Each stage earns the next.
3. **How it connects.** The person who launches a job never sees the BIG-IP
   password, and every run is recorded.
4. **Four jobs that change nothing:**

    | Job template | What it reads | State |
    |---|---|---|
    | `F5 Day 2 - Gather Facts` | Version, virtual servers, pool member health | Built |
    | `F5 Day 1 - 9 Check` | The app, 20 times through the VIP; both servers must answer | Built |
    | `F5 Day 2 - Backup Config` | The running configuration, with a fingerprint | Proposed |
    | `F5 Day 2 - Audit` | NTP, syslog, banner, version and certificates against a standard | Proposed |

5. **What's next.** App as code and rolling patching, in the
   [F5 patching demo](../README.md).

**What the demo is actually about** is trust. Every job ends with
`changed=0`, and the team sees that for itself before automation ever asks for
write access.

---

## Changing the slides

The deck's source is
[`read-only-intro.marp.md`](https://github.com/ericcames/sales.demos-docs/blob/main/docs/demos/network/load-balancers/f5/slides/read-only-intro.marp.md),
styled by the shared AAP theme in
[`utilities/slides/aap.css`](https://github.com/ericcames/sales.demos-docs/blob/main/utilities/slides/aap.css).
After editing either, re-render and commit the results:

```bash
utilities/render-slides.sh docs/demos/network/load-balancers/f5/slides/read-only-intro.marp.md
```
