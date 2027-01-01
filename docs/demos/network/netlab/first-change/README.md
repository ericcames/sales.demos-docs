# Demo: Your first network change with Ansible

**The next step after the [Network Lab](../README.md).** The first demo only
reads. This one makes a first, small change, then finds a change someone made by
hand and puts it back, after a person says yes.

| | |
|---|---|
| **Length** | 15 minutes |
| **Audience** | Network engineers and their managers who have seen, or could have seen, the read-only demo |
| **Reader** | The Ansible pre-sales engineer presenting it. You do not need to be a network person |
| **Needs a live environment?** | **Yes**, with the Network Lab running and Automation Orchestrator set up |
| **Status** | **Draft** ([#218](https://github.com/ericcames/sales.demos-docs/issues/218)). Not rehearsed |

---

## Why time servers

Every network device asks a **time server** what time it is. If one asks the wrong
server, its clock drifts, and its logs no longer line up with everyone else's.
It is easy to explain, it matters to auditors, and changing it does not stop any
traffic. That makes it a good first thing to repair automatically.

The standard here is one line: *ask the lab server for the time*.

---

## The four documents

| File | Read it when |
|---|---|
| [`run-sheet.md`](run-sheet.md) | **While presenting.** Minute markers, exact steps, recovery moves |
| [`talk-track.md`](talk-track.md) | **While rehearsing.** The actual words, beat by beat |
| [`architecture.md`](architecture.md) | **When asked "how does that work".** The moving parts |
| [`objections.md`](objections.md) | **Before you go in.** What this audience asks |

---

## The 60-second version

1. **`Network Lab Day 2 - Check Standards`** compares three devices with the
   standard. All pass.
2. Change the time server on the Cisco by hand.
3. Run the same check. It prints the exact commands that would fix it, and
   changes nothing.
4. **`Network Lab Day 2 - Set Banner`** makes a first, small change. Log in and
   see it.
5. **`Network Lab Day 2 - Fix Drift (as code)`**, in Automation Orchestrator,
   finds the change, opens a ServiceNow incident, asks you, fixes it, proves it,
   resolves the incident, and saves the result to git.

---

## Credits

The idea comes from Mark Lowcher's
[network_drift](https://github.com/mlowcher61/network_drift). The lab itself
stands on [other people's work](../README.md#credits) too. Please keep these
links if you reuse it.

---

## Related

- [Network Lab](../README.md): the read-only demo that comes first
- [Palo Alto](../../firewalls/panos/README.md): change requests with approval on a
  firewall
