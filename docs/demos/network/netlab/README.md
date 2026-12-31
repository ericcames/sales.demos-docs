# Demo: Three network vendors, one way of working

**Start here.** A customer watches one Ansible playbook ask Cisco, Arista and
Juniper devices the same questions and get answers in the same shape. Then AAP
draws a report of the network, saves every configuration to git, and shows a
change someone made by hand.

**Nothing in this demo changes a device through Ansible.** It is the first step
for a network team that is new to automation. The
[slides](slides/read-to-write.md) cover this demo and the next one.

| | |
|---|---|
| **Length** | 15 minutes (12 + 3 for questions) |
| **Audience** | Network engineers and their managers, especially with more than one vendor |
| **Reader** | The Ansible pre-sales engineer presenting it. You do not need to be a network person |
| **Needs a live environment?** | **Yes**, with an RHDP order that includes Azure |
| **Status** | **Draft** ([#207](https://github.com/ericcames/sales.demos-docs/issues/207)). Every job ran from AAP on sandbox on 2026-12-30. The spoken track has not been rehearsed |

---

## The devices, in plain words

| Name | Device | What it is |
|---|---|---|
| `rtr1` | Cisco C8000V | [A router](../routers/cisco/README.md): joins networks together |
| `rtr2`, `rtr4` | Arista vEOS | [Data center switches](../switches/arista/README.md), which can also route |
| `rtr3` | Juniper vSRX | [A firewall](../firewalls/juniper/README.md) that can also route, which is its job here |

They are the vendors' own software, running as virtual machines on one Azure
server.

---

## The four documents

| File | Read it when |
|---|---|
| [`run-sheet.md`](run-sheet.md) | **While presenting.** Minute markers, what is on screen, exact steps, recovery moves |
| [`talk-track.md`](talk-track.md) | **While rehearsing.** The narrative and the actual words, beat by beat |
| [`architecture.md`](architecture.md) | **When asked "how does that work".** The moving parts, the timing table |
| [`objections.md`](objections.md) | **Before you go in.** What this audience asks |

---

## The 60-second version

1. Before the meeting, **`Network Lab Day 1 - Start`** wakes the lab. If it was
   never built, **`Network Lab Day 1 - 0 Workflow`** builds it.
2. Log in to the Cisco and the Juniper by hand. The commands are different.
3. **`Network Lab Day 2 - Gather Facts`** asks all four at once. One table.
4. **`Network Lab Day 2 - Report`** turns the answers into a web page.
5. Change something by hand on the Cisco. **`Network Lab Day 2 - Backup`** saves
   every configuration, and git shows the change.

---

## If you want to run it live

1. Set up the environment
   ([`/sales-demos-setup`](https://github.com/ericcames/sales.demos/blob/main/.claude/skills/sales-demos-setup/SKILL.md)).
   The RHDP order must include Azure.
2. Follow
   [`/sales-demos-netlab`](https://github.com/ericcames/sales.demos/blob/672aeaef90152ef46fb4aabdabd6100011698fb8/.claude/skills/sales-demos-netlab/SKILL.md)
   to set the router password and launch the build.
3. **Stop it afterwards** with `Network Lab Day 1 - Stop`. It costs money every
   hour it runs. See [Cost and cleanup](architecture.md#cost-and-cleanup).

---

## Credits

This lab stands on other people's work. Please keep these links if you reuse it.

| Project | What we use |
|---|---|
| [redhatautomation/containerlab_azure](https://gitlab.com/redhatautomation/containerlab_azure) | The network's layout, the starting configurations and the device images. Downloaded when the lab is built |
| [network-automation/toolkit](https://github.com/network-automation/toolkit) (GPL-3.0) | The roles that read, back up and report on the devices. Downloaded from [our unchanged fork](https://github.com/ericcames/network-toolkit) when a job runs |
| [rhpds/zt-network-automation-workshop](https://github.com/rhpds/zt-network-automation-workshop) (MIT, © 2025 Sean Cavanaugh) | How the devices restart with their server, and the fix for slow Cisco starts |
| [containerlab](https://containerlab.dev) and [vrnetlab](https://github.com/hellt/vrnetlab) | What runs the devices |

---

## Next: your first change

[Your first network change with Ansible](first-change/README.md) uses the same lab.
It makes one small change, then finds a change made by hand and puts it back after
an approval.

---

## Related

- [Palo Alto](../firewalls/panos/README.md) and [F5](../load-balancers/f5/README.md):
  the next step, where Ansible changes a device and someone approves it
