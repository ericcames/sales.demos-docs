# Switches: Arista

**A switch connects machines inside one place**, such as the servers in a data
center. Big data center switches can also route, which is what these two do here.

| | |
|---|---|
| **Devices** | `rtr2` and `rtr4`, Arista vEOS running EOS 4.32 |
| **Where** | The [Network Lab](../../netlab/README.md) on Azure |
| **Who has these** | Data centers and cloud providers |

## Log in

[Log in from your laptop](log-in.md) to `rtr2` and `rtr4`, with a few commands to try.

## How Ansible talks to them

Over SSH, with the certified
[`arista.eos`](https://catalog.redhat.com/software/collection/arista/eos)
collection. Nothing is installed on the switches.

## Where their backups go

`switches/arista/` in the private backup repository, one commit for each run that
found a change.
