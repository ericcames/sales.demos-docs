# Architecture: Network Lab

Reference for the presenter: what exists, what runs where, and how long each part
takes.

Links are pinned to commit `672aeae` of `ericcames/sales.demos`.

---

## Where everything is

```mermaid
flowchart LR
    subgraph OCP["OpenShift"]
      A["<b>AAP</b>"]
    end
    L["<b>Your laptop</b>"]
    subgraph AZ["Azure"]
      N["<b>netlab-node</b><br/><i>AAP execution node</i>"]
      subgraph LAB["netlab, one server"]
        R["<b>The four devices</b>"]
      end
    end
    A -->|sends jobs| N -->|private network| R
    L --> R
```

What is not obvious from the picture:

- **AAP connects out to Azure**, never the other way round, so nothing was opened
  on OpenShift.
- **Only two addresses are allowed in**: AAP's reaches the execution node, and
  your laptop's reaches both servers
  ([`main.tf`](https://github.com/ericcames/sales.demos/blob/672aeaef90152ef46fb4aabdabd6100011698fb8/terraform/netlab/main.tf)).
- **The execution node exists because of a disk.** The image with the network
  collections is 3.6 GB, too big for the demo cluster. It also shows how AAP
  reaches a remote site.

![The execution node in AAP](../../../images/netlab-execution-node.png)

---

## How the devices are connected

```mermaid
flowchart LR
    R3["<b>rtr3</b><br/><i>Juniper</i>"] ---|OSPF| R1["<b>rtr1</b><br/><i>Cisco</i>"] ---|BGP| R2["<b>rtr2</b><br/><i>Arista</i>"] --- R4["<b>rtr4</b><br/><i>Arista</i>"]
```

**OSPF** is how routers inside one company tell each other the way. **BGP** is how
separate networks do it, and it runs the internet. The build ends by proving that
both work.

---

## What the build does

```mermaid
flowchart LR
    P["<b>1 Provision</b><br/><i>two Azure servers</i>"] --> J["<b>2 Join</b><br/><i>execution node</i>"] --> S["<b>3 Start</b><br/><i>the four devices</i>"] --> C["<b>4 Check</b><br/><i>log in, see neighbors</i>"]
```

---

## Inputs

| Question | Variable | Default |
|---|---|---|
| Your laptop's address | `laptop_address` | The laptop that last ran `config.yml`. Empty keeps the current one |
| Remove the lab? (Teardown only) | `netlab_teardown_confirm` | `no` |

---

## What gets created

| Resource | Purpose |
|---|---|
| `netlab`, RHEL 9 on Azure (`Standard_D8s_v5`, 128 GB) | Runs the devices with [containerlab](https://containerlab.dev) |
| `netlab-node`, RHEL 9 on Azure (`Standard_D2s_v5`, 64 GB) | AAP execution node |
| Two fixed public addresses | So nothing changes after a stop |

---

## What AAP holds

| Type | Name |
|---|---|
| Workflows | `Network Lab Day 1 - 0 Workflow`, `Network Lab Day 1 - Start` |
| Job templates, demo | `Network Lab Day 2 - Gather Facts`, `- Report`, `- Backup` |
| Job templates, running it | `Network Lab Day 1 - Set Laptop Address`, `- Stop`, `- Teardown` |
| Inventory, instance group | `Network Lab`, `Network Lab` |
| Execution environment | `Network Lab EE`. Only for templates in the `Network Lab` instance group |
| Credentials | `Sales Demos - Network Lab`, `Sales Demos - Network Backups` |
| Label | `network` |

---

## Where backups go

One private git repository, laid out like these docs: `routers/cisco`,
`switches/arista`, `firewalls/juniper`. One commit for each run that found a
change.

---

## Timing

Measured on sandbox, 2026-12-30.

| Step | Time |
|---|---|
| Build from nothing | 18 minutes 27 seconds |
| Provision both servers | 1 minute 31 seconds |
| Join the execution node | 9 minutes 51 seconds |
| Install and start the devices | 3 minutes 55 seconds |
| Wait for all four, and check | 3 minutes 9 seconds |
| Start after a stop, until all four answer | 3 minutes 57 seconds |
| Stop | 27 seconds |
| Gather Facts | 20 seconds |
| Report | About a minute |
| Backup | 22 to 37 seconds |
| Teardown | 1 minute 46 seconds |

Arista starts in under two minutes, Juniper in about two and a half, and Cisco in
about four.

---

## What does not work yet

- **Nothing in this demo changes a device.** For that, and for the approval, use
  [Your first network change](first-change/README.md).
- **A backup cannot be put back.**
- **Changes do not survive a stop.** The devices always start from their original
  configurations.
- **Juniper shows less detail on the report page** than the others. The module
  that reads it fails on this version, and the report falls back to the basics.
- **The report page does not survive a stop.** Start rebuilds it and ends with its
  link.

---

## Cost and cleanup

| | While it runs | Stopped |
|---|---|---|
| Both servers | About 60 cents an hour (estimate) | Nothing |
| Disks and two addresses | A few cents an hour (estimate) | The same |

**`Network Lab Day 1 - Stop`** runs every evening: 6:20 PM and 10:20 PM Phoenix
time on sandbox, 6:20 PM on demo. Nothing starts it again but
**`Network Lab Day 1 - Start`**. The addresses do not change.

The nightly teardown leaves this lab alone. **`Network Lab Day 1 - Teardown`**
removes it all. **Run it before the OpenShift cluster expires**, because the
cluster holds the only record of what to remove.
