# Objections and questions: Terraform and Ansible, together

Rules for using this:

- **Answer the question that was asked**, then stop. A long answer to a short
  question reads as evasion.
- **If the answer is "it doesn't do that", say so first**, then say what it does
  do. Never lead with the workaround.
- Everything here is checkable in a public repository. If you are not sure, say
  "let me check" and check. You can do that live, in front of them.

---

## "We already use Terraform. Why would we need AAP?"

Do not argue for replacing anything. The demo's Terraform is ordinary modules.

> **"You wouldn't replace your Terraform. You'd stop running it from laptops.
> AAP gives your modules a survey instead of a tfvars file, RBAC on who can
> launch them, credentials nobody has to hold, a log of every run, and a way
> to hand the finished machine straight to configuration. Your HCL doesn't
> change."**

---

## "Why not just use Terraform Cloud / Terraform Enterprise?"

**Say what this demo does not do first.**

> **"This demo doesn't use them. AAP runs the Terraform CLI directly and keeps
> state in the cluster. If you already rely on Terraform Cloud for state,
> workspaces or Sentinel policy, keep it. The question becomes how AAP calls
> it, and that's a different integration from the one I've shown you."**

Do not improvise details of an HCP Terraform integration this repo does not
build.

---

## "Why shell out to `terraform` instead of using the `cloud.terraform` collection?"

> **"Because the binary is the real dependency, and the command gives full
> control of init and apply. `cloud.terraform` is installed and pinned in the
> execution environment, but it's not on the path a provision run takes."**

Source:
[`collections/requirements.yml`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/collections/requirements.yml)
(the comment above `cloud.terraform`),
[`execution-environment.yml`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/execution-environment.yml).

---

## "Can't Ansible create the VM itself? Why have two tools?"

> **"It can. The `amazon.aws` and `redhat.openshift_virtualization` collections
> create instances fine. The
> reason to use Terraform is state: it remembers what it built, plans the
> difference, and destroys exactly that. If your teams already think in
> Terraform, that's a strength to keep, not a problem to solve."**

---

## "Where are the credentials?"

Be specific. This is the question that decides whether they trust everything
else.

> **"In AAP credentials. The AWS keys are in `Sales Demos - AWS`, which puts them
> into the job's environment at run time. The launcher never sees them. The
> playbook also deliberately ignores `~/.aws`, so a laptop run can't fall back
> to whatever account a developer happens to be logged into. The source of
> truth is a vault-encrypted file that is never committed."**

Source:
[`tasks/aws_terraform_init.yml`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/playbooks/tasks/aws_terraform_init.yml).

---

## "Where does the state live? What if the cluster goes away?"

> **"It's a Secret in the OpenShift cluster, using Terraform's own kubernetes
> backend, locked with a Lease. For the OpenShift VMs that's ideal: the state
> lives and dies with what it describes. For AWS it's a real trade-off. If the
> cluster is lost before the AWS servers, the state goes with it, and you
> remove the servers by hand. Every resource is tagged
> `sales-demos:managed-by=terraform` so you can find them. A production setup
> would put AWS state somewhere longer-lived."**

---

## "Is it really idempotent?"

> **"Terraform is: run the same build twice and the second apply changes
> nothing. And each environment, OS and role has its own state, so building a
> database server can't touch a running web server."**

Volunteer the caveat before they find it:

> **"The one sharp edge is teardown. It has to be given the same role the
> server was built with. Give it a different role and it opens an empty state
> and destroys nothing, which is safe, but not what you meant."**

---

## "What happens when an apply fails halfway?"

> **"Anything Terraform created is already in the state, so re-running converges
> it and teardown removes it. On AWS the job's failure message says exactly
> that, because half-built resources cost money. If a run dies while holding
> the lock, the job detects the stale lock and prints the exact unlock command
> rather than leaving you to work it out."**

Source:
[`tasks/terraform_aws.yml`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/playbooks/tasks/terraform_aws.yml)
("Fail if Terraform apply failed"),
[`tasks/terraform_lock_check.yml`](https://github.com/ericcames/sales.demos/blob/8f6b4051d049dc0e531df9758d0b3634abaf28c2/playbooks/tasks/terraform_lock_check.yml).

---

## "Is this one Terraform module that runs on every cloud?"

**No, and say so first.**

> **"No, it's one module per platform. What they share is the contract:
> the same three sizes, the same naming scheme, the same outputs. That's what
> lets one survey and one Ansible workflow sit in front of all three."**

---

## "Are the AWS and Azure servers hardened like the OpenShift ones?"

**No.**

> **"Not yet. On OpenShift we boot CIS L1 golden images from our own image
> factory. On AWS and Azure we use the vendors' stock images. Same size and
> name, but not the same baseline. We picked the AWS region Red Hat's Image
> Builder publishes to, so a hardened AMI could be launched without copying
> it. That's the plan, and it isn't done."**

Do not give a date.

---

## "Who can launch this?"

> **"Whoever has execute permission on the template, and only with the answers
> the survey allows. There's no environment dropdown: each template is pinned
> to its own environment, so nobody can build in the customer-facing
> environment by mis-clicking. The OS isn't a choice either, because that
> dropdown once planned the running VM for destruction."**

---

## "What does this cost to run?"

> **"On OpenShift, nothing extra: the VMs use cluster capacity you already have,
> and a memory budget is checked before anything is built. On AWS, a large
> server is a `t3.xlarge` plus a small disk; on Azure, a `Standard_B4ms`. Both are
> billed while they exist. Teardown is one job template, and a nightly sweep
> catches anything left behind."**

---

## "Can I have it?"

> **"Yes. It's a public repository: the modules, the playbooks and the AAP
> configuration as code. I'll send you the link."**

[github.com/ericcames/sales.demos](https://github.com/ericcames/sales.demos)

---

## Questions to ask *them*

**After beat 2 (Terraform inside AAP):**

- "Who runs `terraform apply` today, and from where?"

**After beat 5 (state):**

- "Where does your Terraform state live, and who can read it?"

**Before the close:**

- "If another team needed a server built from your modules tomorrow, what would
  they have to ask you for?" The answer tells you whether the next meeting is
  about tooling or about process.

---

## Things not to say

- "Ansible replaces Terraform." It doesn't, and the room will stop listening.
- "AWS is faster." The end-to-end gap comes from steps after Terraform. See
  [the timing table](architecture.md#timing).
- "It's one multi-cloud module." It's a module per platform behind one contract.
- Any date for hardened AWS or Azure images or a Terraform Cloud integration.
