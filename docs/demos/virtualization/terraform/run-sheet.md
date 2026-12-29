# Run sheet: Terraform and Ansible, together

**This is the page you hold while presenting.** The narrative behind each beat,
with the actual words, is in [`talk-track.md`](talk-track.md). Rehearse from
that, present from this.

| | |
|---|---|
| **Length** | 20 minutes (15 + 5 for questions) |
| **Audience** | Platform and cloud engineers who use Terraform; automation leads |
| **Needs an environment?** | Best live: a set-up environment whose RHDP order includes AWS or Azure. Works from the code if not |
| **Assets** | The AAP UI, the OpenShift console, and two GitHub tabs |

---

## Before you start (the day before, then 5 minutes)

**The day before:** launch `Linux Day 1 - 0 Workflow` with only `aws` picked and
let it finish. Its Provision job should end in about a minute. Then tear it
down (`Linux Day 1 - Teardown`, `hypervisor=aws`). If this fails, present
OpenShift-only and mention AWS from the code. Azure works the same way with
`azure`, but its Provision step takes about two minutes.

**Tabs, in order:**

1. AAP → **Templates**, filtered to `Linux Day 1`
2. [`terraform/aws/tiers.yaml`](https://github.com/ericcames/sales.demos/blob/main/terraform/aws/tiers.yaml)
   and
   [`terraform/ocpvirt/tiers.yaml`](https://github.com/ericcames/sales.demos/blob/main/terraform/ocpvirt/tiers.yaml),
   side by side
3. OpenShift console → **Workloads → Secrets**, namespace `sales-demos-tfstate`
4. This folder's [`architecture.md`](architecture.md#timing), as a fallback for
   numbers

---

## The arc

| Time | Beat | On screen |
|---|---|---|
| 0–3 | The wrong question | Template list |
| 3–8 | Terraform inside AAP | Survey, then the Provision job log (AWS) |
| 8–11 | Better together | Workflow graph |
| 11–14 | One catalog, any platform | Second launch (`ocpvirt`), the two `tiers.yaml` |
| 14–16 | State with no extra infra | `sales-demos-tfstate` Secrets and Leases |
| 16–18 | The honest bits | Nothing. Look at them |
| 18–20 | Close | One question |

---

## 0–3 · The wrong question

Template list on screen. No clicks.

> **"'Terraform or Ansible?' is the wrong question. The right one is who runs
> them, with whose keys, and where the record is."**

---

## 3–8 · Terraform inside AAP

Launch **`Linux Day 1 - 0 Workflow`**. Pause on the survey:

| Question | Pick |
|---|---|
| Hypervisor | `aws` |
| VM size tier | `large` |
| Workload role | `web` |
| How many VMs | `1` |

> **"Four questions. No tfvars file, and nobody needs Terraform installed."**

Open the **`Linux Day 1 - 1 Provision`** job. Point at:

- **Credentials tab**: `Sales Demos - AWS`. *"The person who clicked never sees
  the keys."*
- **Output**: the task names tell the story. `Initialize Terraform against the
  kubernetes backend`, then `Apply Terraform (create or converge the VMs)`,
  then `Read the Terraform outputs`. The apply text itself shows as
  *censored*. *"That's on purpose: the command carries a password, so the log
  hides it."*
- **Details**: who launched it, when, and with which answers. *"That's the
  audit record."*

---

## 8–11 · Better together

Back to the workflow job and its graph.

> **"Terraform made the machine in about a minute. Every node after this one is
> Ansible: register, configure, scan, check."**

Point at the Provision node, then the four after it.

---

## 11–14 · One catalog, any platform

Relaunch the workflow with only **`ocpvirt`** picked, same other answers. (Or pick
both in the first launch and open the second Provision job here.)

Switch to the two `tiers.yaml` tabs:

> **"'Large' is four CPUs and sixteen gig on both. Same names too: `web-lnx-1`
> on both platforms. Azure is the third choice on that list, and it works the same
> way."**

Say the caveat yourself:

> **"One module per platform, not one for all. What's shared is the contract."**

---

## 14–16 · State with no extra infra

OpenShift console, namespace `sales-demos-tfstate`.

- **Secrets**: `tfstate-default-sandbox-aws-linux-web`,
  `tfstate-default-sandbox-linux-web`. *"That's Terraform's state, using
  Terraform's own kubernetes backend."*
- **Leases** (Home → Search → `Lease`): while the OpenShift build is still in
  Provision, `lock-tfstate-default-sandbox-linux-web` has a **holder**.
  *"That's the lock."*

> **"No S3 bucket, no DynamoDB table, no Terraform Cloud account. Laptop and
> AAP read the same state."**

**Do not open a Secret's data.** It holds the Terraform state, which can include
the Windows admin password.

---

## 16–18 · The honest bits

Say all three:

1. AWS and Azure state lives in the cluster. Lose the cluster first and you clean them up
   by hand (everything is tagged).
2. AAP runs the Terraform CLI. It does not use Terraform Cloud workspaces or
   policy.
3. AWS and Azure images are stock, not the hardened golden images.

---

## Landing it

> **"Keep your Terraform. Let AAP decide who runs it, hold the keys, keep the
> record, and hand the machine to Ansible."**

**Pick one** question:

- *"Which of your Terraform modules would you want a non-Terraform team to
  launch?"*
- *"Where do your cloud credentials live today when someone runs `terraform
  apply`?"*

---

## Running it live

| Beat | Live version |
|---|---|
| Terraform inside AAP | Real Provision job log, about a minute |
| Better together | Real workflow graph; leave it running |
| One catalog, any platform | A second launch on `ocpvirt`. Its Provision step overlaps beat 5, which is when the Lease has a holder |
| State | Real Secrets and Leases |

The whole AWS workflow takes about 9½ minutes and the OpenShift one about 13,
so neither finishes during the talk. Show the graph progressing. Do not wait for
it.

**Keep the offline tabs open regardless.** If a run stalls, do not debug in
front of them. Cut to the code tabs and carry on.

### Recovery moves

| Symptom | Move |
|---|---|
| Provision fails with `No usable AWS keys` | The AWS environment has expired or its keys are not in AAP. Relaunch with `ocpvirt` and present AWS from the code |
| Provision fails with a **state lock** error | The job prints the exact `force-unlock` command (`terraform_lock_check.yml`). Do not run it live. Switch to the other hypervisor, which uses a different state |
| Provision succeeds, Register hangs | The guest is still booting. Register waits for SSH on its own. Move to the next beat |
| Workflow refuses to start: memory budget | Too many VMs on the cluster. Use `aws`, which has no cluster budget |

### After the meeting

**Tear down AWS:** `Linux Day 1 - Teardown` with `hypervisor=aws` and the same
`vm_role`. It costs money until it is gone. The nightly sweep is a backstop, not the
plan. See [Tear it down](../aws.md#tear-it-down).

---

## Screenshots still worth capturing

- [ ] The Provision job output, showing the init, apply (censored) and outputs tasks
- [ ] The workflow graph mid-run
- [ ] A Lease with a holder during an apply
