# Juniper: Log In

The [Network Lab](../../netlab/README.md) must be running. It is stopped every
night, and `Network Lab Day 1 - Start` in AAP brings it back in about 4 minutes.

`lab_fqdn` is on any host in AAP's `Network Lab` inventory. The user is `admin`.
[Get the password](../../netlab/password.md) first.

```bash
ssh -o ServerAliveInterval=30 -p 2424 admin@<lab_fqdn>
```

| Type | It shows |
|---|---|
| `show version` | Model and software version |
| `show interfaces terse` | Every connection, its address, and whether it is up |
| `show ospf neighbor` | The Cisco device it shares routes with. `Full` is good |
| `exit` | Leaves |

![rtr3 answering show version](../../../../images/netlab-rtr3-show-version.png)

The commands look different from Cisco's and Arista's. **That difference is the
reason for the demo**: one playbook, whichever command line the device has.
