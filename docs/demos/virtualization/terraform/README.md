# Demo: Terraform and Ansible, together

**Start here.** A customer picks OpenShift, AWS or Azure from a list in AAP and
watches one workflow build a server with Terraform, then register, configure,
scan and verify it with Ansible. The same button builds the same size
of machine on each platform. On AWS or Azure the whole thing takes about ten minutes.

| | |
|---|---|
| **Length** | 20 minutes (15 + 5 for questions) |
| **Audience** | Platform engineers, cloud and infrastructure teams who already use Terraform, and the automation leads who have to make Terraform and Ansible teams work together |
| **Reader** | The Ansible pre-sales engineer presenting it |
| **Needs a live environment?** | **Best live**, with an RHDP order that includes an AWS environment. Every beat also works from the code and the timing tables below |
| **Status** | **Draft** ([#142](https://github.com/ericcames/sales.demos-docs/issues/142)). The automation runs end to end on sandbox on all three platforms, measured 2026-12-22 to 2026-12-26. The spoken track has not been rehearsed |

---

## The four documents

| File | Read it when |
|---|---|
| [`run-sheet.md`](run-sheet.md) | **While presenting.** Minute markers, what is on screen, exact commands, recovery moves |
| [`talk-track.md`](talk-track.md) | **While rehearsing.** The narrative and the actual words, beat by beat |
| [`architecture.md`](architecture.md) | **When asked "how does that work".** The moving parts, the timing table |
| [`objections.md`](objections.md) | **Before you go in.** What this audience asks, answered from the code |

Present from the run sheet. Rehearse from the talk track. The other two are
reference.

---

## The 60-second version

1. In AAP, launch **`Linux Day 1 - 0 Workflow`**. The survey asks four things:
   hypervisors (`ocpvirt`, `aws`, `azure`, one or more), size (`small` / `medium` / `large`), role
   (`web` / `db` / `app`) and how many.
2. The first node, **`Linux Day 1 - 1 Provision`**, runs `terraform apply`
   inside AAP's execution environment. On OpenShift it creates a KubeVirt VM; on
   AWS it creates a VPC, a security group and an EC2 instance; on Azure, a
   network, a security group and a VM. It takes about a minute, or two on Azure.
3. The same job reads Terraform's outputs and adds the new server to an AAP
   inventory. Terraform never has to know Ansible exists.
4. The rest of the workflow is ordinary Ansible: register, configure the web
   server, scan for compliance, verify the page serves.
5. Terraform's state is a Secret in the OpenShift cluster. No S3 bucket and no
   Terraform Cloud account were needed, and a laptop run and an AAP run use the
   same state.
6. Pick two hypervisors and one launch builds on both at the same time. You get
   the same name pattern, the same size and the same Ansible content.

**What the demo is actually about** is that "Terraform or Ansible?" is the wrong
question. Each tool does the job it is good at. The useful question is who
runs them, with whose credentials, and who can see what happened. AAP answers
that for both tools: a survey instead of a `tfvars` file, RBAC on the
template, credentials the user never sees, and one job log for the whole build.

---

## Why it works without a cluster

Everything a live run would show is backed by something you can open:

- **The modules are public.**
  [`terraform/ocpvirt`](https://github.com/ericcames/sales.demos/tree/main/terraform/ocpvirt)
  and [`terraform/aws`](https://github.com/ericcames/sales.demos/tree/main/terraform/aws).
  [`terraform/azure`](https://github.com/ericcames/sales.demos/tree/main/terraform/azure)
  is the third. The `tiers.yaml` files fit on one screen side by side.
- **The AAP objects are code.** The Provision template, its survey and the
  workflow are in
  [`controller_templates.yml`](https://github.com/ericcames/sales.demos/blob/main/inventory/group_vars/aap/controller_templates.yml)
  and
  [`controller_workflows.yml`](https://github.com/ericcames/sales.demos/blob/main/inventory/group_vars/aap/controller_workflows.yml).
- **The timings are measured**, from real runs on sandbox. They are in
  [`architecture.md`](architecture.md#timing).

The honest caveat: without a live run there is no job log to scroll through.
The log is the most convincing thing on screen in this demo, so run it live if
you can.

---

## If you want to run it live

1. The environment must be set up
   ([`/sales-demos-setup`](https://github.com/ericcames/sales.demos/blob/main/.claude/skills/sales-demos-setup/SKILL.md)),
   and the RHDP order must include an AWS environment whose keys are in the
   vault. `config.yml` copies them into the **`Sales Demos - AWS`** credential.
2. Prove both platforms before the meeting. Launch the workflow once with
   **Hypervisors** set to `aws` and let it finish. Its Provision step should end in about a
   minute.
3. During the meeting, launch once with both `ocpvirt` and `aws` picked, and talk
   over the two Provision steps running side by side.
4. Afterwards, **tear down the AWS server**: `Linux Day 1 - Teardown` with
   `hypervisor=aws`. It costs money until it is gone. See
   [Cleanup](architecture.md#cleanup).

---

## Related

- [AWS](../aws.md) and [Azure](../azure.md): what each one needs, signing in, and
  teardown
- [OpenShift Virtualization](../openshift-virtualization/README.md): the full
  demo this Provision step belongs to
- [Drift Remediation: OpenShift or AWS](../../drift-remediation/architecture.md#openshift-or-aws):
  the same servers used in another demo
- [Execution Environment](../../../reference/execution-environment.md): why a
  custom EE exists at all (it carries the terraform binary)
- [`ocpvirt-demo-plan`](../../../plan/ocpvirt-demo-plan.md): why the automation is
  built this way
