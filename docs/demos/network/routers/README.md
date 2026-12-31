# Routers: Cisco

**A router joins networks together.** It's what sits between an office and the
internet, or between two offices, and decides where traffic goes next.

| | |
|---|---|
| **Device** | `rtr1`, a Cisco C8000V running IOS XE 17.13 |
| **Where** | The [Network Lab](../netlab/README.md) on Azure |
| **Who has these** | Almost everyone. Ask who runs their Cisco gear |

## Log in from your laptop

`lab_fqdn` is on any host in AAP's `Network Lab` inventory. The user is `admin`.

```bash
ssh -p 2322 admin@<lab_fqdn>
```

| Type | It shows |
|---|---|
| `show version` | Model, software version and how long it has been up |
| `show ip interface brief` | Every connection, its address, and whether it is up |
| `show ip ospf neighbor` | The Juniper device it shares routes with. `FULL` is good |
| `show ip bgp summary` | The Arista device it shares routes with. A number at the end of the line is good |
| `exit` | Leaves |

![rtr1 answering show version](../../../images/netlab-rtr1-show-version.png)

These commands only read. Anything that starts with `configure` changes the
router.

## How Ansible talks to it

Over SSH, with the certified
[`cisco.ios`](https://catalog.redhat.com/software/collection/cisco/ios)
collection. Nothing is installed on the router.

## Where its backups go

`routers/cisco/` in the private backup repository, one commit for each run that
found a change.
