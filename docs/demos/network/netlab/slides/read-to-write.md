# Slides: from read to write

One deck for both network lab demos: the read-only [Network Lab](../README.md), then
[Your first network change](../first-change/README.md).

| | |
|---|---|
| **Length** | About 15 minutes of slides. Go live after each divider |
| **Audience** | Network engineers and their managers |
| **Reader** | The Ansible pre-sales engineer presenting it |
| **Needs a live environment?** | Only for the live parts. The slides stand alone |
| **Status** | **Draft** ([#218](https://github.com/ericcames/sales.demos-docs/issues/218)). Not rehearsed |

[Present the slides](read-to-write.html){ .md-button .md-button--primary }
[Download for Google Slides](read-to-write.pptx){ .md-button }

In the browser, press **F** for full screen and **P** for the presenter view
with speaker notes. In Google Slides, choose **File → Import slides** and pick
the downloaded file. Each slide arrives as an image, so change the deck by
editing its source, not in Slides.

<iframe src="/sales.demos-docs/demos/network/netlab/slides/read-to-write.html" title="Network automation: from read to write — slides" style="width: 100%; aspect-ratio: 16 / 9; border: 1px solid #d2d2d2;" loading="lazy"></iframe>

---

## Where to go live

| After | Show |
|---|---|
| **Crawl** | [Gather Facts, Report and Backup](../run-sheet.md) |
| **Walk** | [Check Standards and Set Banner](../first-change/run-sheet.md) |
| **Run** | [The Fix Drift workflow](../first-change/run-sheet.md#915-find-it-ask-fix-it-prove-it) |

---

## Changing the slides

Edit
[`read-to-write.marp.md`](https://github.com/ericcames/sales.demos-docs/blob/main/docs/demos/network/netlab/slides/read-to-write.marp.md),
then re-render and commit the results:

```bash
utilities/render-slides.sh docs/demos/network/netlab/slides/read-to-write.marp.md
```
