# Configuration as Code

You can keep AAP's own settings in files, in git, and let Ansible apply them. Job
templates, workflows, credentials, inventories, schedules and sign-in settings can all
be handled this way. If an AAP is lost, you build a new one and apply the same files.

Our AAP is set up like this. About 120 job templates and 18 workflows come from files in
[`inventory/group_vars/aap/`](https://github.com/ericcames/sales.demos/tree/main/inventory/group_vars/aap),
and one playbook,
[`config.yml`](https://github.com/ericcames/sales.demos/blob/main/playbooks/config.yml),
applies them.

```mermaid
flowchart LR
    A[Edit a file] --> B[Pull request]
    B --> C[Merge]
    C --> D[Run config.yml]
    D --> E[AAP is updated]
```

---

## Where to go next

The tools come from the Red Hat Communities of Practice, and their guides are the place
to learn them.

| You want to | Go to |
|---|---|
| Learn the basics | [Getting started guide](https://github.com/redhat-cop/infra.aap_configuration/blob/devel/docs/GETTING_STARTED.md) for `infra.aap_configuration`, the collection we use |
| Start your own repo | [`aap_configuration_template`](https://github.com/redhat-cop/aap_configuration_template), with dev, qa and prod already laid out |
| Export an AAP you already have | [`filetree_create`](https://github.com/redhat-cop/aap_configuration_extended/tree/devel/roles/filetree_create), a role that writes your AAP's settings to files |
| Convert files written for AAP 2.4 or earlier | [Conversion guide](https://github.com/redhat-cop/infra.aap_configuration/blob/devel/docs/CONVERSION_GUIDE.md), and the [`upgrade_config`](https://github.com/redhat-cop/aap_configuration_extended/tree/devel/roles/upgrade_config) role |
| Find what is in AAP but not in git | [`object_diff`](https://github.com/redhat-cop/aap_configuration_extended/tree/devel/roles/object_diff), a role that compares the two and can delete the extras |
| Ask a question | [Ansible Forum](https://forum.ansible.com/tag/infra-config-as-code) |

We use `infra.aap_configuration` every day. We have not used the export, conversion or
comparison roles here, so follow their guides and try them on a test AAP first.

---

## How ours differs from production

Our environments are short-lived, and usually one person looks after each one. That
makes some shortcuts reasonable here that would not be in production.

| | Here | In production | Why we do it this way |
|---|---|---|---|
| **Who applies it** | A person, from a laptop | AAP or a pipeline, after a merge | A new environment has an empty AAP, so something outside it has to go first |
| **Approval** | A pull request and automatic checks. Nobody else has to approve | A second person approves | A small team, and no customer depends on it |
| **Environments** | Sandbox and demo are set up separately | A change moves from dev to qa to prod | Either one can be rebuilt from scratch |
| **Secrets** | One encrypted file on each person's laptop | A shared secrets manager | Each person has their own environments and passwords |
| **AAP login** | The `admin` account | An account made for this job, with only the access it needs | The environment comes with `admin` |
| **Certificates** | Not checked | Checked | The environments are temporary |
| **Changes made by hand** | Put back at the next run, if the setting is in our files. Nothing looks for extras | A regular comparison with git | We rebuild often, so extras do not last |

**What is the same:** the collection, changes made through pull requests, pinned
collection versions, and one set of shared files with small differences for each
environment.

---

## Related

- [Running playbooks](running-playbooks.md): how to preview and apply our configuration
- [Reusing this repo](reusing-this-repo.md): point our files at your own AAP
- [Subscription as Code](../demos/subscription-as-code.md): a three-minute example to show
- [Private Automation Hub](../demos/private-automation-hub/README.md): a full demo that
  compares clicking with code
