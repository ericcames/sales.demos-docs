# Arista: Log In

The [Network Lab](../../netlab/README.md) must be running. It is stopped every
night, and `Network Lab Day 1 - Start` in AAP brings it back in about 4 minutes.

`lab_fqdn` is on any host in AAP's `Network Lab` inventory. The user is `admin`.
[Get the password](../../netlab/password.md) first.

```bash
ssh -o ServerAliveInterval=30 -p 2323 admin@<lab_fqdn>    # rtr2
ssh -o ServerAliveInterval=30 -p 2325 admin@<lab_fqdn>    # rtr4
```

| Type | It shows |
|---|---|
| `show version` | Model, software version and how long it has been up |
| `show ip interface brief` | Every connection, its address, and whether it is up |
| `show lldp neighbors` | What is plugged in at the other end |
| `exit` | Leaves |

![rtr2 answering show version](../../../../images/netlab-rtr2-show-version.png)

Many of the commands match Cisco's. That is on purpose: Arista made its command
line familiar to people who already knew Cisco.
