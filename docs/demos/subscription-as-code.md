# Subscription as Code

AAP's subscription has an end date, and a node limit. When either one is passed, every
AAP page shows a red banner. Ansible can watch for that, and put it right.

This is a three-minute extra, not a full demo. It fits well after
[Private Automation Hub](private-automation-hub/README.md), which is also about
settings kept as code. For the wider idea, see
[Configuration as Code](../reference/configuration-as-code.md).

![A red banner in AAP: "Your subscription is out of compliance. 30 days grace period remaining."](../images/aap-subscription-before.png)

*Our sandbox on 2027-01-01, the morning after the subscription that came with it ended.*

---

## What Ansible does

```mermaid
flowchart LR
    A[Check the<br/>subscription] --> B{Ended, or under<br/>7 days left?}
    B -->|No| C[Report it,<br/>change nothing]
    B -->|Yes| D[Get a manifest from<br/>your Red Hat account]
    D --> E[Give it to AAP]
    E --> F[Check again]
```

| Step | When | What you see |
|---|---|---|
| **Check** | Every run of `config.yml`, and at the end of environment setup | The end date, and nodes used out of nodes allowed |
| **Warn** | Under 30 days left, already ended, or over the node limit | A warning. The run carries on |
| **Replace** | Ended, or under 7 days left, **and** you chose a subscription | A new end date |

A **manifest** is a small file from your Red Hat account that says what you are
entitled to. Nobody handles it: Ansible downloads it, gives it to AAP and deletes it.

A healthy subscription is never touched. If a replacement fails, AAP keeps the one it has.

![AAP's Subscription page: Compliant, 10 hosts automated, 225 days remaining](../images/aap-subscription-after.png)

*The same sandbox after Ansible replaced it.*

---

## Show it in three minutes

1. **Show the "before" picture** above.

    > "This is what an expired subscription looks like. Nobody did anything wrong.
    > A date went by."

2. **Run the configuration**, and stop at the subscription line. It comes near the
   start:

    ```bash
    ./utilities/run-playbook.sh playbooks/config.yml --limit sandbox -e target_env=sandbox
    ```

    ```text
    AAP subscription: <name>, ends 2027-08-14, 10 of 30 nodes used
    ```

    `run-playbook.sh` writes to a log file and prints its path. Follow it with
    `tail -f` in a second terminal.

3. **Open Settings > Subscription in AAP** and show the same numbers.

    > "We check this every time we apply our configuration. If it is about to end, the
    > same run replaces it."

With a healthy subscription you can show the check, not the replacement. Say so, and use
the two pictures.

---

## Set it up for yourself

You need a subscription in your Red Hat account that includes AAP, and the Automation Hub
token from [first-time setup](../reference/first-time-setup.md).

1. **Find the SKU.** Sign in to
   [access.redhat.com/management](https://access.redhat.com/management) and open your
   subscriptions. The SKU is the short code beside the name. The name may not mention
   Ansible: ours does not, and it includes AAP.

2. **Add two lines** to `inventory/group_vars/<env>/local.yml` in your `sales.demos`
   checkout:

    ```yaml
    aap_subscription_sku: "<your SKU>"
    aap_subscription_quantity: 30
    ```

    The quantity is how many nodes AAP will allow. It comes out of your account's total,
    so two environments have to share it.

3. **Run `config.yml`** as above, from your laptop. It uses a token that AAP does not have,
   so it cannot run as an AAP job.

It makes a manifest called `sales-demos-<env>-aap` in your account, and reuses it from then
on. All the settings are in
[`subscription.yml`](https://github.com/ericcames/sales.demos/blob/main/inventory/group_vars/aap/subscription.yml).

---

## Why the node count can surprise you

AAP counts every server it has automated, **including ones you have since deleted**. Demo
servers come and go, so the count only climbs.

On our sandbox AAP counted 35 nodes. Ten still existed. The other 25 were cloud servers we
had torn down days before, and they were enough to keep the banner red under a limit of 30.

To see who is counted, and to remove servers that are gone, open
**Automation Analytics > Host Metrics** in AAP. Remove only servers you no longer manage.
Ansible does not do this for you.

---

## Questions customers ask

**Does AAP stop when the subscription ends?**
Ours did not: jobs kept running that morning. There is a 30-day grace period, and the
banner counts it down. We have not run past the end of it. For what it means for support,
send them to their Red Hat account team.

**Where does the login live?**
On the laptop, in the same file that already holds the Automation Hub token. Nothing new is
stored, and nothing is in git.

**Can it use a file we download ourselves?**
Yes. Set `aap_subscription_manifest_file` to its path instead of a SKU. We have not tested
this one on a live AAP.

**Does it work with no internet access?**
Not the download, because it talks to Red Hat. Use a file, as above.

---

## How it is built

| Piece | What it does |
|---|---|
| [`check_subscription.yml`](https://github.com/ericcames/sales.demos/blob/main/playbooks/tasks/check_subscription.yml) | Reads the subscription from AAP and says what is wrong |
| [`attach_subscription.yml`](https://github.com/ericcames/sales.demos/blob/main/playbooks/tasks/attach_subscription.yml) | Gives AAP the manifest, checks the result, deletes the file |
| [`red_hat_manifest`](https://github.com/ericcames/sales.demos/tree/main/playbooks/roles/red_hat_manifest) | A role that makes, reuses and downloads the manifest |
| [`infra.aap_configuration`](https://github.com/redhat-cop/infra.aap_configuration) | The Red Hat Communities of Practice collection that talks to AAP |

Background: [sales.demos#1103](https://github.com/ericcames/sales.demos/issues/1103).
