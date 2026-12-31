# Cisco: Log In

The [Network Lab](../../netlab/README.md) must be running. It is stopped every
night, and `Network Lab Day 1 - Start` in AAP brings it back in about 4 minutes.

`lab_fqdn` is on any host in AAP's `Network Lab` inventory. The user is `admin`.
[Get the password](../../netlab/password.md) first.

```bash
ssh -o ServerAliveInterval=30 -p 2322 admin@<lab_fqdn>
```

| Type | It shows |
|---|---|
| `show version` | Model, software version and how long it has been up |
| `show ip interface brief` | Every connection, its address, and whether it is up |
| `show ip ospf neighbor` | The Juniper device it shares routes with. `FULL` is good |
| `show ip bgp summary` | The Arista device it shares routes with. A number at the end of the line is good |
| `exit` | Leaves |

![rtr1 answering show version](../../../../images/netlab-rtr1-show-version.png)

These commands only read. Anything that starts with `configure` changes the
router.
