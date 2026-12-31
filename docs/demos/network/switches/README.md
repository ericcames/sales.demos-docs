# Switches: Arista

**A switch connects machines inside one place**, such as the servers in a data
center. Big data center switches can also route, which is what these two do here.

| | |
|---|---|
| **Devices** | `rtr2` and `rtr4`, Arista vEOS running EOS 4.32 |
| **Where** | The [Network Lab](../netlab/README.md) on Azure |
| **Who has these** | Data centers and cloud providers |

## Log in from your laptop

`lab_fqdn` is on any host in AAP's `Network Lab` inventory. The user is `admin`.

```bash
ssh -p 2323 admin@<lab_fqdn>    # rtr2
ssh -p 2325 admin@<lab_fqdn>    # rtr4
```

| Type | It shows |
|---|---|
| `show version` | Model, software version and how long it has been up |
| `show ip interface brief` | Every connection, its address, and whether it is up |
| `show lldp neighbors` | What is plugged in at the other end |
| `exit` | Leaves |

Many of the commands match Cisco's. That is on purpose: Arista made its command
line familiar to people who already knew Cisco.

## How Ansible talks to them

Over SSH, with the certified
[`arista.eos`](https://catalog.redhat.com/software/collection/arista/eos)
collection. Nothing is installed on the switches.

## Where their backups go

`switches/arista/` in the private backup repository, one commit for each run that
found a change.
