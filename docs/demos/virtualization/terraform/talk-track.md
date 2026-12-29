# Talk track: Terraform and Ansible, together

**Rehearse from this. Present from [`run-sheet.md`](run-sheet.md).**

Every claim below points at a file in a public repository, so the whole track
works with no cluster. A live run adds the job log, which is the best visual
this demo has.

---

## Who is in the room

**You are the pre-sales engineer.** Every document in this folder is written to
you.

**They are platform and cloud engineers who already use Terraform.** Some of
them are proud of their modules, and some have been told Ansible is "the other
team's tool". Often someone has run `terraform apply` from their laptop with
admin keys in `~/.aws`. That person knows it is a problem and has not had time
to fix it.

| They do not care about | They care intensely about |
|---|---|
| Being told Ansible can replace Terraform | Not throwing away modules they already trust |
| A feature checklist of AAP | Who holds the cloud keys, and where the state lives |
| Speed claims | What happens when an apply fails halfway |
| A second state backend to manage | Letting other teams build servers without giving them Terraform |

Three delivery notes:

- **Never position Ansible against Terraform.** The demo's whole argument is
  that the comparison is wrong. If you start a feature duel, you have lost the
  room and the argument together.
- **Let them read the Terraform.** It is ordinary HCL. A Terraform user who
  sees a normal module, not a wrapper or a fork, relaxes.
- **Do not oversell the cross-cloud part.** Each platform has its own module.
  What is shared is the *contract* (sizes and names), not the code. Say so
  before they spot it.

---

## Beat 1 · The wrong question (0–3)

On screen: the AAP template list, filtered to `Linux Day 1`.

> **"The question we hear most is 'Terraform or Ansible?'. I'd like to show you
> why that's the wrong question. Terraform is very good at creating things and
> remembering what it created. Ansible is very good at what happens on a
> machine once it exists. The real question is who gets to run them, with
> whose keys, and where the record is."**

**Why this beat exists.** It defuses the turf war before it starts, and it moves
the conversation onto the ground AAP owns: governance, not syntax.

**Transition:** *"So let me build a server, and you tell me which tool did
which part."*

---

## Beat 2 · Terraform inside AAP (3–8)

On screen: launch **`Linux Day 1 - 0 Workflow`**. Pause on the survey.

> **"Four questions: where, how big, what for, how many. There's no tfvars
> file, and nobody needs Terraform installed. These answers become Terraform
> variables."**

Launch with only `aws` picked under **Hypervisors**. Open the **`Linux Day 1 - 1 Provision`** job as
it runs.

> **"Those task names are `terraform init` and `terraform apply`, running in
> a container AAP controls. The apply output is hidden on purpose, because the
> command carries a password, and AAP keeps it out of the log. We built that container image ourselves, and it carries a
> pinned, checksummed Terraform binary. The AWS keys come from an AAP
> credential. The person who clicked Launch never sees them, and they are not
> in a file on anyone's laptop."**

Point at:

- The **credentials** on the job: `Sales Demos - AWS` injects
  `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY` as environment variables.
- The **job log**: who launched it, when, with which answers. That is the audit
  record for the infrastructure change.
- What happens **after apply**: the same job reads `terraform output -json` and
  adds the new server to the `Sales Demo VMs` inventory. Nobody copies an
  address from one tool to the other.

**Why this beat exists.** It answers the laptop-with-admin-keys problem without
saying it out loud. Everyone in the room will think of it anyway.

**Transition:** *"Terraform is done in about a minute. Everything from here is
Ansible."*

---

## Beat 3 · Better together (8–11)

On screen: the workflow graph. Register → Configure → Compliance Scan → Check.

> **"Terraform made the machine. Now Ansible registers it, installs and
> configures the web server, scans it for compliance, and checks that the page
> actually serves. That's five nodes and one button. If any node fails, the
> workflow stops and the log says which one and why."**

Point at the Provision node's place in the graph. It is one node of five.

> **"This is the part a Terraform-only pipeline usually does with a
> `user_data` script, or with a provisioner block the Terraform docs
> themselves call a last resort. Here, each tool stops at the boundary where it
> is no longer the right tool."**

**Why this beat exists.** It names the specific pain (config management stuffed
into Terraform) that Ansible removes, without criticising Terraform.

**Transition:** *"Now let me do something a little unfair to this workflow."*

---

## Beat 4 · One catalog, any platform (11–14)

On screen: launch the same workflow again with only `ocpvirt` picked. While it
runs, open the two `tiers.yaml` files side by side.

> **"Same button, different answer to 'where'. This one builds a virtual
> machine on OpenShift. 'Large' means four CPUs and sixteen gig on both
> platforms. That's written down once per platform, and the names line up. The
> server comes out as `web-lnx-1` on both, and the same Ansible content runs
> on it. Azure is the third choice on that list, and it works the same way."**

Be first to the caveat:

> **"To be clear, this is one Terraform module per platform. I'm not
> claiming one module runs everywhere. What's shared is the contract: the
> sizes, the names, the survey. That's what lets the rest of the workflow not
> care where the machine is."**

**Why this beat exists.** This is the platform-engineering argument: a stable
interface in front of interchangeable back ends. It is also where an honest
caveat earns the most trust.

**Transition:** *"There's one more thing every Terraform user asks about, and
that's state."*

---

## Beat 5 · State with no extra infrastructure (14–16)

On screen: the `sales-demos-tfstate` namespace in the OpenShift console, showing
the `tfstate-default-*` Secrets.

> **"Terraform's state lives here, as a Secret in the cluster, using
> Terraform's own `kubernetes` backend. It locks with a Kubernetes Lease, so
> two runs can't trample each other. We didn't create an S3 bucket or a
> DynamoDB table, and there's no Terraform Cloud account. A run from my laptop
> and a run from AAP read the same state."**

Point at the names: `sandbox-linux-web` is the OpenShift build and
`sandbox-aws-linux-web` is the AWS one. Every environment, OS and role gets
its own state, so a `db` build cannot touch a running `web` server.

**Why this beat exists.** State is the first operational worry of any Terraform
team. Showing a working answer that needs nothing new is the strongest
technical moment in the demo.

**Transition:** *"Before you ask, let me tell you where this falls short."*

---

## Beat 6 · The honest bits (16–18)

> **"Three things. First, the AWS and Azure state lives in the OpenShift
> cluster. If the cluster disappears before the servers do, the state goes with it, and
> you clean up by hand. Every resource is tagged so you can find it. Second,
> AAP runs the Terraform CLI directly. It is not using Terraform Cloud's
> workspaces or policy features, so if you depend on those, that's a different
> integration. Third, on AWS and Azure we use the vendors' own
> images, not the hardened golden images we use on OpenShift. Same size, same
> name, not the same baseline yet."**

Do not cut this for time.

---

## Beat 7 · Close (18–20)

> **"So: keep your Terraform. Let AAP decide who runs it, hold the keys, keep
> the record, and hand the machine to Ansible when Terraform's job is done."**

Then **one** question, chosen from what you heard:

- If they talked about modules: *"Which of your Terraform modules would you
  want a non-Terraform team to be able to launch?"*
- If they talked about keys or audit: *"Where do your cloud credentials live
  today when someone runs `terraform apply`?"*

---

## If you only get ten minutes

Keep Beat 1 (the reframe), Beat 2 (the survey and the job log), and Beat 6 (the
honest bits). Mention state in one sentence. Skip the second launch.

---

## Where the words come from

Links are pinned to commit `8f6b405` of `ericcames/sales.demos`.

| Claim | Source |
|---|---|
| The survey asks hypervisor, size, role and count | [`controller_workflows.yml`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/inventory/group_vars/aap/controller_workflows.yml) (`Linux Day 1 - 0 Workflow`) |
| Provision runs `terraform init` / `apply` through the CLI | [`tasks/terraform_aws.yml`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/playbooks/tasks/terraform_aws.yml), [`tasks/terraform_ocpvirt.yml`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/playbooks/tasks/terraform_ocpvirt.yml) |
| The EE carries a pinned, checksummed Terraform binary | [`execution-environment.yml`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/execution-environment.yml) (`append_final`, terraform 1.15.8) |
| AWS keys come from an AAP credential and `~/.aws` is shut out | [`tasks/aws_terraform_init.yml`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/playbooks/tasks/aws_terraform_init.yml) |
| Terraform outputs become AAP inventory hosts | [`tasks/terraform_aws.yml`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/playbooks/tasks/terraform_aws.yml) ("Read the Terraform outputs"), [`tasks/register_hosts.yml`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/playbooks/tasks/register_hosts.yml) |
| "Large" is 4 vCPU / 16 GiB on both platforms | [`terraform/aws/tiers.yaml`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/terraform/aws/tiers.yaml), [`terraform/ocpvirt/tiers.yaml`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/terraform/ocpvirt/tiers.yaml) |
| The name formula matches across modules | [`terraform/aws/main.tf`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/terraform/aws/main.tf) (`vm_names`, "matching terraform/ocpvirt/locals.tf") |
| State is a Secret in the cluster, locked with a Lease | [`terraform/ocpvirt/backend.tf`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/terraform/ocpvirt/backend.tf), [`terraform/aws/backend.tf`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/terraform/aws/backend.tf) |
| State is keyed by environment, (provider,) OS and role | [`tasks/terraform_ocpvirt.yml`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/playbooks/tasks/terraform_ocpvirt.yml) (ericcames/sales.demos#301, ericcames/sales.demos#389), [`tasks/aws_terraform_init.yml`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/playbooks/tasks/aws_terraform_init.yml) |
| Losing the cluster loses the AWS state; resources are tagged | [`terraform/aws/backend.tf`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/terraform/aws/backend.tf), [`terraform/aws/providers.tf`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/terraform/aws/providers.tf) |
| AWS images are stock Red Hat / Microsoft, not CIS hardened | [`terraform/aws/main.tf`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/terraform/aws/main.tf) (the `image` local and the comment under it) |
| Azure is a third choice, with the same sizes and names | [`terraform/azure`](https://github.com/ericcames/sales.demos/tree/f6b4b791291365d547c1173489f391b69420d4ee/terraform/azure), [`controller_workflows.yml`](https://github.com/ericcames/sales.demos/blob/f6b4b791291365d547c1173489f391b69420d4ee/inventory/group_vars/aap/controller_workflows.yml) |
| Terraform finishes in about a minute on OpenShift and AWS | Measured. See [architecture.md § Timing](architecture.md#timing) |
