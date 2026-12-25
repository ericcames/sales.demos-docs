# Architecture: Identity with IdM and Active Directory

Reference for the presenter: what exists, what runs what, and how long each part
takes. For **why**, read the [plan](../../../plan/idm-plan.md).

Links are pinned to commit `b0982a8` of `ericcames/sales.demos`.

---

## How a sign-in is decided

```mermaid
flowchart LR
    P["<b>Person</b><br/><i>name and password</i>"] --> S["<b>Web server</b><br/><i>joined to IdM</i>"]
    S -->|IdM user| I["<b>IdM</b><br/><i>idm.lab</i>"]
    S -->|AD user: password| A["<b>Active Directory</b><br/><i>ad.lab</i>"]
    I -->|trusts| A
    I --> H{"<b>May they<br/>sign in?</b>"}
    H -->|yes| R["<b>sudo rules</b><br/><i>what they may run</i>"]
    H -->|no| X["<b>Refused</b>"]
```

- **AD checks the password; IdM decides the access.** An AD group counts only when
  it is mapped into an IdM group.
- **The identity servers share a private network** with fixed addresses. A VM's
  normal address here changes when it restarts, which a directory cannot live
  with.
- **AAP reaches IdM through a service inside the cluster**, over LDAPS, with the
  certificate checked.

---

## Who can do what

| User | On a joined web server | In AAP |
|---|---|---|
| The permanent team | Sign in, full sudo | Superuser |
| `webops` | Sign in, httpd commands only | No role |
| `auditor` | Refused | Read-only |
| `dev-lead` | Refused | Admin of the Developers team |
| `jr-dev` | Refused | Member of the Developers team |
| `ad-admin@ad.lab` | Sign in, full sudo | Not linked |
| `ad-webops@ad.lab` | Sign in, httpd commands only | Not linked |
| `ad-user@ad.lab` | Refused | Not linked |

They are defined in
[`idm_objects.yml`](https://github.com/ericcames/sales.demos/blob/b0982a8f59066905ec1904b7fd1739a7aabad23e/playbooks/group_vars/idmservers/idm_objects.yml)
and
[`adservers/main.yml`](https://github.com/ericcames/sales.demos/blob/b0982a8f59066905ec1904b7fd1739a7aabad23e/playbooks/group_vars/adservers/main.yml).

---

## Inputs

| Question | Variable | Choices | Default |
|---|---|---|---|
| Join IdM (Linux Day 1) | `idm_enroll` | `yes`, `no` | `no` |
| Username | `idm_username` | Lower case, starts with a letter | None |
| State | `idm_user_state` | `present`, `disabled`, `absent` | `present` |
| Groups | `idm_user_groups` | `web-operators`, `aap-developers`, `aap-auditors` | None |

The groups that make someone an administrator are left out of that list on
purpose.

---

## What gets created

| Resource | Purpose |
|---|---|
| `idm-lnx-1.idm.lab`, RHEL 9, 8 GiB | IdM: users, rules, certificates, DNS for `idm.lab` |
| `ad-win-1.ad.lab`, Windows Server 2022, 8 GiB | The domain controller, and DNS for `ad.lab` |
| A private network between them and the joined servers | Fixed addresses |
| A small web proxy | Reaches the IdM web UI from a browser |

---

## What AAP holds

| Type | Name |
|---|---|
| Workflows | `IdM Day 1 - 0 Workflow`, `AD Day 1 - 0 Workflow` |
| Job templates, IdM Day 1 | `IdM Day 1 - 1 Provision`, `- 2 Configure`, `- Teardown` |
| Job templates, AD Day 1 | `AD Day 1 - 1 Provision`, `- 2 Configure`, `- 3 Trust`, `- Teardown` |
| Job templates, day 2 | `IdM Day 2 - Apply Identity as Code`, `- Link AAP Login`, `- Certificate Report` |
| Self-service | `IdM - Manage User` |
| Join a server | `Linux Day 1 - 6 Join IdM`, the last step of `Linux Day 1 - 0 Workflow` |
| Inventory groups | `idmservers`, `adservers` |
| Label | `idm` |

---

## Certificates, if they ask

IdM is also a certificate authority. A joined web server gets its HTTPS
certificate from IdM and renews it by itself.
**`IdM Day 2 - Certificate Report`** lists every certificate and when it expires,
and publishes the list as `certificates.html` on each joined web server.

A browser still shows the cluster's certificate, because it talks to the cluster's
router. The IdM certificate protects the step from the router to the server.

---

## Timing

From AAP jobs on sandbox, 2026-12-24 and 2026-12-25. The first row is the
estimate from the setup skill.

| Step | Time |
|---|---|
| Build IdM, first time | About 20 minutes |
| Apply identity as code | About 2 minutes |
| Join a web server to IdM | 1 to 2 minutes |
| Build the domain controller VM | 35 seconds |
| Windows setup, and create the forest | 14 minutes |
| Create the trust, first time | 4 minutes |
| Check the trust again | About a minute |
| Create a user | 20 seconds |
| Disable a user | 8 seconds |
| Certificate report | 8 seconds |

---

## What does not work yet

- **One of each server.** No IdM replica, no second domain controller.
- **AD users do not sign in to AAP.** Only IdM users do.
- **One way.** IdM users cannot sign in to Windows.
- **OpenShift Virtualization only.** AWS and Azure servers cannot join.
- **A server joins when it is built.** An existing one has to be rebuilt.

---

## Cleanup

| Removed nightly | Kept |
|---|---|
| The web server | The IdM server and the domain controller, until the environment expires |

`AD Day 1 - Teardown` and `IdM Day 1 - Teardown` remove them on purpose. Each
asks first, and neither is on a schedule.
