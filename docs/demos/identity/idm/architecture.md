# Architecture: Identity with IdM and Active Directory

Reference for the presenter: what exists, what runs what, and how long each part
takes. For **why**, read the [plan](../../../plan/idm-plan.md).

Links are pinned to commits of `ericcames/sales.demos`.

---

## How a sign-in to a server is decided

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

## How a sign-in to AAP is decided

```mermaid
flowchart LR
    P["<b>Person</b><br/><i>name and password</i>"] --> G["<b>AAP</b>"]
    G -->|1| L["<b>Local accounts</b><br/><i>the admin</i>"]
    G -->|2| I["<b>IdM</b><br/><i>idm.lab</i>"]
    G -->|3| A["<b>Active Directory</b><br/><i>ad.lab</i>"]
    I --> M{"<b>Which<br/>groups?</b>"}
    A --> M
    M --> R["<b>Superuser, auditor,<br/>a team, or nothing</b>"]
```

- **AAP asks Active Directory directly.** IdM and the trust are not involved, so
  this is what a customer with only AD would have.
- **The groups decide, in both.** Four AD groups give the same access as the four
  IdM groups. It is checked at every sign-in.
- **AAP reaches each one through a service inside the cluster**, over LDAPS, with
  the certificate checked.

---

## Who can do what

| User | On a joined web server | In AAP |
|---|---|---|
| The permanent team | Sign in, full sudo | Superuser |
| `webops` | Sign in, httpd commands only | No role |
| `auditor` | Refused | Read-only |
| `dev-lead` | Refused | Admin of the Developers team |
| `jr-dev` | Refused | Member of the Developers team |
| `ad-admin@ad.lab` | Sign in, full sudo | Superuser |
| `ad-webops@ad.lab` | Sign in, httpd commands only | No role |
| `ad-auditor@ad.lab` | Refused | Read-only |
| `ad-dev-lead@ad.lab` | Refused | Admin of the Developers team |
| `ad-jr-dev@ad.lab` | Refused | Member of the Developers team |
| `ad-user@ad.lab` | Refused | No role |

In AAP, AD users type the short name, such as `ad-admin`. "No role" means they can
sign in and see nothing.

They are defined in
[`idm_objects.yml`](https://github.com/ericcames/sales.demos/blob/b0982a8f59066905ec1904b7fd1739a7aabad23e/playbooks/group_vars/idmservers/idm_objects.yml)
and
[`adservers/main.yml`](https://github.com/ericcames/sales.demos/blob/462920a93129427633c8e39b9abeca5a94ba31e4/playbooks/group_vars/adservers/main.yml).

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
| Job templates, AD Day 1 | `AD Day 1 - 1 Provision`, `- 2 Configure`, `- 3 Trust`, `- 4 Link AAP Login`, `- Teardown` |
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

**The domain controller's certificate comes from IdM too.** AD only accepts
encrypted sign-in checks once it has one. **Most customers would use Microsoft's
certificate service, AD CS, instead.** IdM does it here because AAP already trusts
IdM. Running `AD Day 1 - 4 Link AAP Login` again renews it when fewer than 30 days
are left; Windows does not renew it by itself.

---

## Timing

From AAP jobs on sandbox, 2026-12-24 to 2026-12-28. The first row is the
estimate from the setup skill.

| Step | Time |
|---|---|
| Build IdM, first time | About 20 minutes |
| Apply identity as code | About 2 minutes |
| Join a web server to IdM | 1 to 2 minutes |
| Build the domain controller VM | 35 seconds |
| Windows setup, and create the forest | 14 to 16 minutes |
| Create the trust, first time | 4 minutes |
| Check the trust again | About a minute |
| Link AAP sign-in to AD | About a minute |
| Rebuild the domain controller, trust and AAP sign-in included | About 19 minutes |
| Create a user | 20 seconds |
| Disable a user | 8 seconds |
| Certificate report | 8 seconds |

---

## What does not work yet

- **One of each server.** No IdM replica, no second domain controller.
- **Groups inside groups do not count in AAP.** An AD user has to be a direct
  member of the mapped group.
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
