# Azure

The Day 1 workflows build Linux and Windows servers on Azure as well as on OpenShift
Virtualization. Pick `azure` in the survey. The Ansible steps after the build are the
same ones.

To present this, use [Terraform and Ansible, together](terraform/README.md). This
page is what to know before you pick `azure`.

---

## What gets built

| | Linux | Windows |
|---|---|---|
| **Image** | Red Hat's RHEL 9 Marketplace image | Microsoft's Windows Server 2022 |
| **`small`** | `Standard_B2s`, 2 vCPU / 4 GiB, 64 GiB disk | the same, 128 GiB disk |
| **`medium`** | `Standard_B2ms`, 2 vCPU / 8 GiB, 64 GiB disk | the same, 128 GiB disk |
| **`large`** | `Standard_B4ms`, 4 vCPU / 16 GiB, 64 GiB disk | the same, 128 GiB disk |

Each role (`web`, `db` or `app`) and operating system gets its own network. It is
all built inside the resource group that came with the RHDP order, in that group's
region. A teardown removes everything that build made and leaves the group in place.

!!! warning "These images are not hardened"
    On OpenShift we use our own CIS Level 1 images. On Azure we use the vendor's, so
    expect a much lower compliance score. After the
    Windows break/fix demo, a server scored 35% on AWS and Azure and 100% on
    OpenShift
    ([measured 2026-12-24](https://github.com/ericcames/sales.demos/issues/975)).

---

## Before you start

1. **An RHDP order that includes an Azure environment.**
2. **Its keys in the vault.** Run this from a `sales.demos` checkout, and answer the
   Azure questions with the values on the RHDP page:

    ```bash
    bash utilities/set-env-passwords.sh <env>
    ```

    RHDP does not show the Azure tenant ID. The script looks it up for you.

3. **The keys in AAP.** Run
   [`/sales-demos-config`](https://github.com/ericcames/sales.demos/blob/main/.claude/skills/sales-demos-config/SKILL.md), which copies them into
   the `Sales Demos - Azure` credential.

---

## Build a server

In AAP, launch **`Linux Day 1 - 0 Workflow`** or **`Windows Day 1 - 0 Workflow`**
and pick `azure` under **Hypervisors**. Pick more than one and they build side by side.

- **Windows is built from AAP only.** Its remote management port opens to AAP's
  address and nothing else, so a build from a laptop stops with a message.
- **For Remote Desktop, fill in "Remote Desktop from"** with your own address, from
  <https://checkip.amazonaws.com>. Left empty, Remote Desktop stays closed. To change
  it later, launch `Windows Day 1 - 1 Provision` again with the new address. The
  server is not rebuilt.

### How long it takes

Measured on sandbox, one `large` server, 2026-12-24:

| | Linux | Windows |
|---|---|---|
| **Terraform step** | 1m 57s (job 81) | 3m 59s, 4m 08s (jobs 83, 56) |
| **Whole workflow** | 10m 02s, 11m 08s (jobs 40, 68) | 10m 11s, 11m 45s (jobs 55, 72) |

The Windows build step takes longer than on AWS or OpenShift. A `small` one on
2026-12-26 took 5m 06s (job 587).

---

## Sign in

The server's name is its public Azure name, and AAP uses the same one.

| | How | Sign in as |
|---|---|---|
| **Web page** | `http://<server name>` | no sign-in |
| **Linux** | SSH, with the demo key only. No password is set | `cloud-user` |
| **Windows** | Remote Desktop, from the address in "Remote Desktop from" | `cloud-user`, with the environment's `windows_admin_password` |

The page is plain `http`, and there is no Cockpit link. Both are different from
OpenShift.

---

## Tear it down

**Azure servers cost money while they exist.** Launch `Linux Day 1 - Teardown` or
`Windows Day 1 - Teardown` with these variables, using the role you built with:

```yaml
hypervisor: azure
vm_role: web
```

!!! danger "Do not leave out `hypervisor`"
    Without it, the same template removes the **OpenShift** server and leaves the
    Azure one running. With the wrong role it removes nothing and still ends green.

A nightly schedule is the backstop, at 7:00 PM for Linux and 7:15 PM for Windows
(America/Phoenix). It has removed real servers on its own, on 2026-12-25 (jobs
655 and 658).

**Tear Azure down before the OpenShift cluster expires.** Terraform's record of what it
built is stored in the cluster. If that goes first, find the leftovers by the tag
`sales-demos:managed-by=terraform` and remove them by hand.

---

## Known limits

- Servers on Azure cannot join IdM or Active Directory. That is OpenShift only
  ([ericcames/sales.demos#1047](https://github.com/ericcames/sales.demos/issues/1047)).
- One or two servers per launch.
- The RHDP subscription allows 10 vCPUs in this family of sizes (measured
  2026-12-24), so two `large` servers fit and three do not.
- RHDP adds a `cost-center` tag, and Azure adds a `NetworkWatcherRG` group. Neither
  is a mistake, and neither is ours to remove.

---

## Where this comes from

| Fact | Source |
|---|---|
| Images, network and open ports | [`terraform/azure/main.tf`](https://github.com/ericcames/sales.demos/blob/f6b4b791291365d547c1173489f391b69420d4ee/terraform/azure/main.tf) |
| Sizes | [`terraform/azure/tiers.yaml`](https://github.com/ericcames/sales.demos/blob/f6b4b791291365d547c1173489f391b69420d4ee/terraform/azure/tiers.yaml) |
| Windows is built from AAP only | [`find_aap_address.yml`](https://github.com/ericcames/sales.demos/blob/f6b4b791291365d547c1173489f391b69420d4ee/playbooks/tasks/find_aap_address.yml) |
| Teardown needs the hypervisor and role | [`controller_templates.yml`](https://github.com/ericcames/sales.demos/blob/f6b4b791291365d547c1173489f391b69420d4ee/inventory/group_vars/aap/controller_templates.yml) (`Linux Day 1 - Teardown`) |
| Nightly schedule | [`controller_schedules.yml`](https://github.com/ericcames/sales.demos/blob/f6b4b791291365d547c1173489f391b69420d4ee/inventory/group_vars/sandbox/controller_schedules.yml) |
