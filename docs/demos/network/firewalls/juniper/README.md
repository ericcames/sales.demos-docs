# Firewalls: Juniper

**A firewall decides what is allowed through.** This one can route as well, and
routing is the job it has in the lab.

| | |
|---|---|
| **Device** | `rtr3`, a Juniper vSRX running Junos 23.2 |
| **Where** | The [Network Lab](../../netlab/README.md) on Azure |
| **Who has these** | Service providers, and companies that chose Juniper for their network |

For a demo about firewall *rules*, use
[Palo Alto](../panos/README.md). Nothing here changes a Juniper security policy.

## Log in

[Log in from your laptop](log-in.md) to `rtr3`, with a few commands to try.

## How Ansible talks to it

Over SSH and NETCONF, a standard way to manage network devices, with the
certified
[`junipernetworks.junos`](https://catalog.redhat.com/software/collection/junipernetworks/junos)
collection. Nothing is installed on the device.

## Where its backups go

`firewalls/juniper/` in the private backup repository, one commit for each run
that found a change.
