# Routers: Cisco

**A router joins networks together.** It's what sits between an office and the
internet, or between two offices, and decides where traffic goes next.

| | |
|---|---|
| **Device** | `rtr1`, a Cisco C8000V running IOS XE 17.13 |
| **Where** | The [Network Lab](../../netlab/README.md) on Azure |
| **Who has these** | Almost everyone. Ask who runs their Cisco gear |

## Log in

[Log in from your laptop](log-in.md) to `rtr1`, with a few commands to try.

## How Ansible talks to it

Over SSH, with the certified
[`cisco.ios`](https://catalog.redhat.com/software/collection/cisco/ios)
collection. Nothing is installed on the router.

## Where its backups go

`routers/cisco/` in the private backup repository, one commit for each run that
found a change.
