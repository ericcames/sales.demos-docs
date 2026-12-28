# Demo: One place to say who gets in

**Start here.** A customer watches one directory decide who can sign in to a
Linux server, what they may run there, and what they see in AAP. A new hire gets
access from a form. Then someone from Active Directory signs in to the same
server with their Windows password.

| | |
|---|---|
| **Length** | 20 minutes (17 + 3 for questions) |
| **Audience** | Linux sysadmins, identity teams, and security or audit |
| **Reader** | The Ansible pre-sales engineer presenting it |
| **Needs a live environment?** | **Yes.** Only the auditor's view has a screenshot |
| **Status** | **Draft** ([#162](https://github.com/ericcames/sales.demos-docs/issues/162)). Every job ran from AAP on sandbox on 2026-12-24 and 2026-12-25. The spoken track has not been rehearsed |

Some of the ideas come from the public
[shadowman-lab](https://github.com/shadowman-lab) demos.

---

## The four documents

| File | Read it when |
|---|---|
| [`run-sheet.md`](run-sheet.md) | **While presenting.** Minute markers, what is on screen, exact commands, recovery moves |
| [`talk-track.md`](talk-track.md) | **While rehearsing.** The narrative and the actual words, beat by beat |
| [`architecture.md`](architecture.md) | **When asked "how does that work".** The moving parts, the timing table |
| [`objections.md`](objections.md) | **Before you go in.** What this audience asks, answered from the code |

Present from the run sheet. Rehearse from the talk track. The other two are
reference.

---

## The 60-second version

1. `webops` signs in to a web server, restarts the web service, and is refused
   everything else. The rule is in git.
2. **`IdM - Manage User`** creates a new hire. They sign in. Run it again to
   disable them, and they are refused.
3. An Active Directory user signs in to the same server with their AD password,
   and has the same rights as the IdM group their AD group maps to.
4. Both directories sign people in to AAP. An auditor can look and not touch, and
   an AD group decides what an AD user gets there.

**What the demo is actually about** is that access is a rule someone reviewed,
not an account someone remembered to delete. AAP builds the directory, keeps the
rules matching git, and checks the answer on the server itself.

---

## If you want to run it live

Follow
[`/sales-demos-idm`](https://github.com/ericcames/sales.demos/blob/main/.claude/skills/sales-demos-idm/SKILL.md).
It builds three things, in order: the IdM server, a web server that joins it,
and the AD domain controller, which it also links to AAP. Allow an hour the
first time. The identity servers stay up after that; the web server goes in the
nightly teardown.

---

## Related

- [The IdM plan](../../../plan/idm-plan.md): why it is built this way
- [Policy as Code](../../policy-as-code/README.md): who may *launch* a job, rather
  than who may sign in
- [Drift Remediation](../../drift-remediation/README.md): when the server itself
  changes
