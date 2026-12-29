# Architecture: Terraform and Ansible, together

Reference for the presenter: what exists, what builds what, and how long each
part takes.

This describes the demo as it is *shown*. For **why** it is built this way, read
the [`ocpvirt-demo-plan`](../../../plan/ocpvirt-demo-plan.md) and the comments at
the top of each `backend.tf`. Those comments are unusually thorough.

Links are pinned to commit `8f6b405` of `ericcames/sales.demos`.

---

## The flow

```mermaid
flowchart TD
    S["<b>Survey</b><br/>Linux Day 1 - 0 Workflow<br/><i>hypervisors · size · role · count</i>"] --> D{"<b>Linux Day 1 - 1 Provision</b><br/>one per hypervisor, side by side<br/><i>in the Sales Demos EE</i>"}
    D -->|ocpvirt| O["<b>terraform/ocpvirt</b><br/>KubeVirt VM, Services, Routes"]
    D -->|aws| A["<b>terraform/aws</b><br/>VPC, subnet, security group, EC2"]
    D -->|azure| Z["<b>terraform/azure</b><br/>network, security group, VM"]
    O --> ST[("<b>State</b><br/>Secret in sales-demos-tfstate<br/><i>Lease lock</i>")]
    A --> ST
    Z --> ST
    O --> R["<b>terraform output -json</b><br/>→ hosts in AAP inventory<br/>Sales Demo VMs"]
    A --> R
    Z --> R
    R --> M["<b>Provision Summary</b><br/><i>what was built, and where</i>"]
    M --> G["<b>Register</b><br/><i>Red Hat CDN; skipped on AWS and Azure</i>"]
    G --> C["<b>Configure</b><br/><i>web server and demo page</i>"]
    C --> X["<b>Compliance Scan</b>"]
    X --> K["<b>Check and Gather Facts</b><br/><i>the page really serves</i>"]
```

What is not obvious from the graph:

- **The Provision steps do not wait for each other, and one failing does not stop
  the rest.** The ones you did not pick end in seconds. The summary lists what was
  built where, and the later steps run on those servers only. If a hypervisor
  failed, the workflow still ends as failed
  ([#1034](https://github.com/ericcames/sales.demos/issues/1034)).
- **Terraform is only the first step.** Everything after the Provision steps is
  ordinary Ansible against an inventory host. None of it knows which
  hypervisor built the machine, except where it has to (the next point).
- **Register is skipped on AWS and Azure.** Both use Red Hat's hourly
  image. Its repositories come from Red Hat Update Infrastructure
  (RHUI) and it has no subscription to attach
  ([`register_linux_vm.yml`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/playbooks/register_linux_vm.yml)).
  Most of the end-to-end time difference comes from this and the steps after
  it, not from Terraform. See [Timing](#timing).
- **`apply` finishing does not mean the guest is up.** On OpenShift the disk
  clones only when the VM first schedules. The Register node waits for SSH
  itself rather than trusting the Provision recap.
- **Terraform never talks to AAP.** The playbook reads `terraform output -json`
  and creates the inventory hosts. Terraform stays an ordinary module that you
  could run without AAP at all.
- **The playbook predicts the VM names before Terraform runs** and asserts that
  they match afterwards
  ([`provision_vm.yml`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/playbooks/provision_vm.yml)).
  It needs the names for the memory-budget check before anything is built.

---

## Inputs

| Question | Variable | Choices | Default |
|---|---|---|---|
| Hypervisors | `hypervisors` | one or more of `ocpvirt`, `aws`, `azure` | `ocpvirt` |
| VM size tier | `vm_size_tier` | `small`, `medium`, `large` | `large` |
| Workload role | `vm_role` | `web`, `db`, `app` | `web` |
| How many VMs, on each hypervisor | `vm_count` | 1–2 | 1 |
| Remote Desktop from (AWS and Azure only) | `rdp_from` | an IP address, or empty | empty (RDP closed) |

Deliberately **absent**:

- **The environment.** It is pinned with the template's `limit` and
  `target_env`, both templated from the AAP's own environment name. A dropdown
  would be one mis-click away from building in the customer-facing
  environment.
- **The OS.** Each template family builds one OS (`os_type: linux` is pinned).
  It used to be a dropdown, and picking `windows` planned the running Linux VM
  for destruction (ericcames/sales.demos#300). Splitting state per OS fixed the
  cause (ericcames/sales.demos#301).

Source:
[`controller_templates.yml`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/inventory/group_vars/aap/controller_templates.yml),
[`controller_workflows.yml`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/inventory/group_vars/aap/controller_workflows.yml).

---

## The modules side by side

OpenShift and AWS in detail. `terraform/azure` follows the AWS pattern: its own
network, a public address, the vendor's image, and the state key
`<env>-azure-<os>-<role>`. What differs is on the [Azure page](../azure.md).

| | `terraform/ocpvirt` | `terraform/aws` |
|---|---|---|
| **Creates** | KubeVirt `VirtualMachine`, headless Service, web Route, Cockpit Route (Linux) | Its own VPC, internet gateway, subnet, route table, security group, EC2 instance |
| **Why its own network** | n/a | An RHDP AWS open environment has no default VPC. One VPC per state, so a teardown removes everything it made |
| **Image** | CIS L1 golden images from [the image factory](../../../image-factory/README.md) | Red Hat RHEL 9 hourly (`Hourly2`) AMI; Amazon's Windows Server 2022. **Not** CIS hardened |
| **Network exposure** | Inside the cluster; only Routes are exposed | Public address. Linux: SSH key-only, no password, Cockpit closed. Windows: WinRM only from AAP's address, RDP only from `rdp_from` |
| **Providers** | `hashicorp/kubernetes` (`kubernetes_manifest`) | `hashicorp/aws` |
| **State key** (`secret_suffix`) | `<env>-<os>-<role>` | `<env>-aws-<os>-<role>` |
| **Credentials** | The OpenShift API token | `Sales Demos - AWS` (keys), plus the OpenShift token for the state |

**What is shared is the contract, not the code.**

| Shared | Where |
|---|---|
| Sizes: `large` is 4 vCPU / 16 GiB on both, and Windows is floored at 60 GiB of disk on both | [`ocpvirt/tiers.yaml`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/terraform/ocpvirt/tiers.yaml), [`aws/tiers.yaml`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/terraform/aws/tiers.yaml) |
| Names: `<role>-<lnx\|win>-<n>`, e.g. `web-lnx-1` | [`ocpvirt/locals.tf`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/terraform/ocpvirt/locals.tf), [`aws/main.tf`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/terraform/aws/main.tf) |
| Outputs: both produce `linux_inventory`, `windows_inventory`, `web_urls` and the other facts the shared tasks read | [`tasks/terraform_aws.yml`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/playbooks/tasks/terraform_aws.yml) (header) |

| Tier | OpenShift (`sd1.*`) | AWS | Azure |
|---|---|---|---|
| `small` | 2 vCPU / 4 GiB, 30 GiB | `t3.medium`, 30 GiB | `Standard_B2s`, 64 GiB |
| `medium` | 2 vCPU / 8 GiB, 30 GiB | `t3.large`, 30 GiB | `Standard_B2ms`, 64 GiB |
| `large` | 4 vCPU / 16 GiB, 50 GiB | `t3.xlarge`, 50 GiB | `Standard_B4ms`, 64 GiB |

---

## State

| Property | Value |
|---|---|
| Backend | Terraform's built-in `kubernetes` backend |
| Where | A Secret named `tfstate-default-<suffix>` in the `sales-demos-tfstate` namespace |
| Locking | A `coordination.k8s.io/v1` Lease, `lock-tfstate-default-<suffix>`. It has a holder only while a run is in progress |
| Configuration | A *partial* backend block. The values arrive at `terraform init -backend-config=...`, because a backend block cannot read variables |
| Why that namespace | State must outlive the VMs it describes. Deleting the VM namespace to "clean up" must not delete the state that tracks them |
| Why not S3 or NooBaa | It would need a bucket per RHDP account, S3 credentials in the vault, and (for NooBaa) ODF present. The cluster is already authenticated to |

Live on sandbox, 2026-12-23:

```text
lock-tfstate-default-sandbox-aws-linux-web
lock-tfstate-default-sandbox-linux-web
lock-tfstate-default-sandbox-windows-web
```

Source:
[`ocpvirt/backend.tf`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/terraform/ocpvirt/backend.tf),
[`aws/backend.tf`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/terraform/aws/backend.tf).

---

## What AAP holds

| Type | Name |
|---|---|
| Workflow | `Linux Day 1 - 0 Workflow`, `Windows Day 1 - 0 Workflow` |
| Job template (Terraform) | `Linux Day 1 - 1 Provision`, `Windows Day 1 - 1 Provision` |
| Job template (Terraform destroy) | `Linux Day 1 - Teardown`, `Windows Day 1 - Teardown` |
| Execution environment | `Sales Demos - OCP Virt EE`. It carries terraform `1.15.8`, downloaded from HashiCorp and checked against its SHA-256 |
| Credentials | `Sales Demos - AWS`, `Sales Demos - Azure`, `Sales Demos - Env Secrets` |
| Inventory | `Sales Demo VMs` (Terraform's outputs land here), `Sales Demo VMs - Control` (teardown runs here) |
| Schedules | `Linux/Windows Day 1 - Nightly teardown` `Nightly AWS teardown` and `Nightly Azure teardown`, in the early evening with a later safety net on sandbox (America/Phoenix) |

---

## Timing

Measured on sandbox, 2026-12-22/23. Large tier, one VM, role `web`. Times are
AAP's `elapsed` for each job.

**The Terraform step: `Day 1 - 1 Provision`**

| OS | OpenShift Virtualization | AWS |
|---|---|---|
| Linux | 50s, 54s, 55s (jobs 119, 67, 40) | 50s, 53s, 76s, 78s (jobs 37, 150, 110, 32) |
| Windows | 57s (job 174) | 58s, 82s (jobs 186, 167) |

The AWS runs fall into two groups, about 50s and about 77s. The data does not
say why: the apply output is hidden (`no_log`, because it carries a password).
A reasonable guess is a first build that creates the VPC versus a converge, but
it is unproven. Quote "about a minute" and not a specific number.

**The whole workflow: `Day 1 - 0 Workflow`**

| OS | OpenShift Virtualization | AWS |
|---|---|---|
| Linux | 13m 14s, 13m 35s | 9m 24s, 9m 27s |
| Windows | 15m 31s | 9m 09s |

**Azure**, measured 2026-12-24: the Terraform step took 1m 57s for Linux and about
4 minutes for Windows. The whole workflow took 10 to 12 minutes for either. Job
numbers are on the [Azure page](../azure.md#how-long-it-takes).

**The difference is not Terraform.** Provision takes about a minute on OpenShift and AWS.
The end-to-end gap comes from the steps after it, such as the Red Hat CDN
registration that AWS skips. Do not present this as "AWS is faster".

**Teardown** (manual runs): OpenShift Linux 63s (job 45). AWS Linux 225s
(job 47), AWS Windows 77s (job 199). The 225s run is a single sample.

---

## What does not work yet

- **One AWS teardown failed** (job 38) before a later one succeeded. A failed
  run can leave paid resources behind until it is re-run.
- **AWS and Azure images are not the golden images.** See the module table above.
- **State depends on the cluster.** If the RHDP OpenShift environment expires
  before the AWS or Azure one, the state goes with it. Find the leftovers by the tag
  `sales-demos:managed-by=terraform` and remove them by hand.

---

## Cleanup

`Linux Day 1 - Teardown` / `Windows Day 1 - Teardown`, with the **same
`hypervisor` and `vm_role`** the server was built with. A teardown given a
different role initialises an empty state and destroys nothing.

| Destroyed | Preserved |
|---|---|
| The servers, and on AWS or Azure the network built for them | The `sales-demos-tfstate` namespace and its state Secrets |
| The hosts in `Sales Demo VMs` | The job templates, workflow, credentials and EE |
| | Other roles' servers: each role has its own state |
