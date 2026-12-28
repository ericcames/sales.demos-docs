# Red Hat Identity Management (IdM)

Tracking issue [#985](https://github.com/ericcames/sales.demos/issues/985). Phase 0
spike: [#986](https://github.com/ericcames/sales.demos/issues/986).

## Context

sales.demos has no directory service. The old DC1 roadmap listed Active
Directory under Layer 1 and never delivered it. Customers keep asking about
identity: central login, sudo and host-based access control (HBAC), an internal
certificate authority, and living alongside Active Directory.

The goal is an **IdM demo that AAP builds and runs entirely as code**, telling
five stories:

1. **IdM as code.** AAP builds an IdM server, then manages users, groups, HBAC
   and sudo rules from git. A self-service "manage user" job template lets a
   non-admin create or disable a user.
2. **Enroll demo guests.** Linux demo VMs join the domain, and IdM users SSH in
   with central sudo.
3. **AAP login via IdM.** A gateway LDAP authenticator maps IdM groups to AAP
   teams, so access in AAP comes from the directory.
4. **IdM as internal CA and DNS.** certmonger issues guest certificates, and a
   report lists their expiry dates.
5. **AD trust.** A Windows Server 2022 domain controller, built on the existing
   golden image, trusts IdM across forests. AD users then log into RHEL guests.

Some of the day-2 ideas (host enrollment, a user-management job, a certificate
report) come from the public
[shadowman-lab](https://github.com/shadowman-lab) demos. Here they are rebuilt on
the certified `redhat.rhel_idm` collection rather than raw commands and
`community.general` modules.

## Platform: OpenShift Virtualization

Eric chose to try OpenShift Virtualization first. AWS was kept as the fallback,
preferred over Azure because it spins up faster. The spike made the fallback
unnecessary.

IdM is an ordinary demo VM: `provision_vm.yml` with `vm_role=idm`, which fits
the role validation (1–8 lowercase alphanumeric characters).

### Why this needed a spike

OpenShift Virtualization VMs sit on the pod network behind masquerade. A VM's
address changes when it restarts, and only per-port ClusterIP Services give it a
stable name. IdM needs stable forward and reverse DNS for itself and its
clients. An AD trust also needs Kerberos, LDAP, CLDAP over UDP, SMB and dynamic
RPC between IdM and AD in both directions, and per-port Services cannot carry
dynamic RPC.

The proposed answer was a second, layer-2 network for the directory VMs, with a
fixed IP on each guest, leaving the pod network and everything that uses it as
it is.

### What the spike proved

The spike ran on 2026-12-24 on the sandbox (OCP 4.20.50, single node), in a
throwaway namespace, with no repository changes. All five checks passed. The
full evidence is on
[#986](https://github.com/ericcames/sales.demos/issues/986#issuecomment-8049627123).

| # | Check | Result |
|---|---|---|
| 1 | Fixed IPs that survive a restart | The pod IP changed on restart; the internal IP stayed the same |
| 2 | IdM installs on the CIS L1 RHEL 9 image | IdM 4.13.4 with CA and DNS. umask 027, the CIS crypto policy, SELinux enforcing and firewalld did not get in the way |
| 3 | AAP reaches IdM over LDAPS | TLS 1.3 from the AAP gateway pod through a ClusterIP Service |
| 4 | Windows gets a fixed IP and reaches IdM | Set by sysprep about 4 minutes after boot; DNS, 88, 389, 464 and 636 reachable |
| 5 | Footprint | IdM uses about 2.1 GiB of memory, so the medium tier is enough |

## Design decisions

### A namespaced UserDefinedNetwork with IPAM disabled

```yaml
apiVersion: k8s.ovn.org/v1
kind: UserDefinedNetwork
metadata:
  name: idm-net
  namespace: sales-demos-<env>
spec:
  topology: Layer2
  layer2:
    role: Secondary
    ipam:
      mode: Disabled
```

- **Secondary, not Primary.** The pod network stays the VM's primary network,
  so the existing Services, Routes, AAP SSH and WinRM paths are unchanged. The
  default route stays on the pod interface.
- **IPAM disabled.** The API rejects a Secondary layer-2 network that has no
  subnets unless IPAM is explicitly disabled. Without IPAM there is no OVN
  address allocation and no IP port security, so each guest uses the static IP
  we assign. That is exactly what IdM wants: addresses that are chosen, written
  into DNS, and never change.
- **Namespaced, not cluster-scoped.** A `ClusterUserDefinedNetwork` is only
  needed when guests in several namespaces share the network. Every demo VM
  lives in `sales-demos-<env>`, so the namespaced form is enough. It is created
  in `ensure_shared_objects.yml`, beside the namespace, as a cluster-lifetime
  shared object that teardown leaves alone.

### Fixed MACs, and the guest matches on them

Each VM gets two interfaces with fixed MAC addresses: `default` (pod,
masquerade) and `idm-net` (bridge). Matching by MAC is the only way the guest
can tell its two NICs apart reliably.

- **Linux:** cloud-init `networkData` v2 matches each interface by MAC, renames
  them `pod0` and `idm0`, and gives `idm0` its static address.
- **Windows:** the sysprep answer file sets the address in the specialize pass.
  Steps write a small PowerShell script that `SetupComplete.cmd` runs as SYSTEM
  before anyone logs in. The script finds the adapter by MAC, sets the address,
  marks the network Private, and allows inbound traffic from the directory
  subnet. This is simpler than setting the address over WinRM afterwards,
  because it needs no second step.

### Addresses

| Host | Address |
|---|---|
| IdM server | `10.98.1.10` |
| AD domain controller | `10.98.1.20` |
| Enrolled guests | `10.98.1.30` and up |

The domain is `idm.lab` (realm `IDM.LAB`) and the AD forest is `ad.lab`. These
are not credentials and live in config-as-code.

### AAP reaches IdM through a ClusterIP Service

AAP pods are not on the secondary network. A ClusterIP Service, `idm-ldap`, on
ports 389 and 636, selects the IdM VM's pod interface. The gateway's LDAP
authenticator uses it.

**The certificate name has to match.** IdM's LDAP certificate is issued to the
server's own name, not the Service's DNS name. Phase 4 either adds the Service
name as a subject alternative name on IdM's certificate, or connects by a name
the certificate covers. Turning off hostname verification is not an option.

### IdM defaults to the medium tier

| | Before IdM | After IdM |
|---|---|---|
| Guest memory used | 603 MiB of 7.5 GiB | 2116 MiB of 7.5 GiB |
| Root disk | 2.2 G of 49 G | 3.7 G of 49 G |

The original plan said large. Medium (8 GiB) leaves plenty of room and saves
8 GiB of node memory requests. VM disks are Ceph PVCs, so the node disk does
not move.

### Watch node memory requests, not usage

When the spike started, node memory **requests** were at 97% of allocatable,
while actual use was 53%. The scheduler places pods by requests, and every VM
reserves its full size. At 97%, nobody could have started another VM. Keep IdM
on medium and test clients on small, and check requests (`oc describe node`,
"Allocated resources") before adding VMs to a single-node cluster.

## Phases

Each phase gets its own issue and pull request in sales.demos.

**Sequencing.** Phase 1 and later wait until the Palo Alto demo work
([#978](https://github.com/ericcames/sales.demos/issues/978),
[#979](https://github.com/ericcames/sales.demos/issues/979),
[#980](https://github.com/ericcames/sales.demos/issues/980)) has merged. Both
change `collections/requirements.yml` and need an EE rebuild, and both touch
`provision_vm.yml`, `register_hosts.yml`, `secrets.yml.example`, and the
controller template and workflow files.

### Phase 0: plan and spike ([#986](https://github.com/ericcames/sales.demos/issues/986))

This document, and the spike above. Done.

### Phase 1: build the IdM server

**Done** ([#990](https://github.com/ericcames/sales.demos/issues/990), [#993](https://github.com/ericcames/sales.demos/issues/993), [#996](https://github.com/ericcames/sales.demos/issues/996)). IdM ended up in its own
Terraform root, `terraform/identity`, and its own namespace, not in
`terraform/ocpvirt` as written below, because it outlives the demo servers.

- Pin `redhat.rhel_idm` and `microsoft.ad` in `collections/requirements.yml`
  and rebuild the EE. Both are already in the Private Automation Hub certified
  list.
- Create the UserDefinedNetwork in `ensure_shared_objects.yml`.
- Give `terraform/ocpvirt` optional secondary-network inputs: fixed MACs, the
  network name, and the static address. They are empty by default, so existing
  builds don't change. Add the `idm-ldap` Service and a passthrough Route for
  the IdM web UI when `vm_role=idm`.
- A new `configure_idm_server.yml` registers the guest with `linux_register`
  (the CIS image has no repositories until it is registered), sets up chrony,
  then runs the `redhat.rhel_idm.ipaserver` role with integrated CA and DNS.
- Vault keys `idm_admin_password` and `idm_dm_password` under `env_secrets`,
  mirrored in `secrets.yml.example`.
- An "IdM Day 1 - 0 Workflow": provision on the medium tier, then configure.

### Phase 2: IdM as code

**Done** ([#1006](https://github.com/ericcames/sales.demos/issues/1006)). The file is
`playbooks/group_vars/idmservers/idm_objects.yml`.

- `inventory/group_vars/aap/idm_objects.yml` lists users, groups, HBAC rules
  and sudo rules, with personas such as `linux-admins`, `web-operators`,
  `aap-admins` and `aap-auditors`.
- `idm_config.yml` applies them with `redhat.rhel_idm` modules. A second run
  reports no changes.
- "IdM - Manage User" is a self-service job template with survey variables
  `idm_username`, `idm_state` and `idm_groups`. It is portal-visible, since the
  portal syncs job templates only.

### Phase 3: enroll guests

**Done** ([#1012](https://github.com/ericcames/sales.demos/issues/1012)).

- A new `idm_client` role uses `redhat.rhel_idm.ipaclient`, attaches the
  secondary network, and points the resolver at IdM. It runs as an optional
  step in the Linux Day 1 workflow when `idm_enroll: true`.
- Teardown removes the host from IdM, so a rebuilt guest does not collide with
  a stale entry.

### Phase 4: AAP login via IdM

**Done** ([#1010](https://github.com/ericcames/sales.demos/issues/1010)). Its own job links AAP,
and the bind password changes on every run, so it is not in the vault.

- Gateway authenticators and authenticator maps go in `group_vars/<env>/`
  config-as-code. They point at `ldaps://idm-ldap.<ns>.svc` with IdM's CA, and
  map IdM groups to AAP teams.
- The bind account goes in the vault.
- It is gated on `idm_enabled`, so `config.yml` stays green on environments
  without IdM. The local admin login is never touched.

### Phase 5: CA and DNS

**Done** ([#1018](https://github.com/ericcames/sales.demos/issues/1018)).

- certmonger issues the httpd certificate on enrolled web guests.
- The web Route changes from edge to re-encrypt, trusting the IdM CA, when the
  guest is enrolled. The browser still sees the router's certificate; the
  talk track says so, and shows the backend certificate and the expiry report
  instead.
- IdM DNS is authoritative for `idm.lab` on the secondary network.

### Phase 6: AD trust

**Done** ([#1022](https://github.com/ericcames/sales.demos/issues/1022)). The controller is built from
`terraform/identity` too. It is `ad-win-1`, in the AAP group `adservers`.

- A Windows guest with `vm_role=ad` is promoted to a domain controller with
  `microsoft.ad`, seeded with users and groups, and given a conditional
  forwarder for `idm.lab`.
- IdM gets the AD trust component, a DNS forward zone for `ad.lab`, and the
  trust itself. An external group maps AD `Domain Admins` into `linux-admins`.
- Watch the 15-character NetBIOS limit
  ([#234](https://github.com/ericcames/sales.demos/issues/234)).

### AAP sign-in with AD accounts

**Done** ([#1045](https://github.com/ericcames/sales.demos/issues/1045)), after the
numbered phases.

- AAP asks AD directly, not through IdM and the trust. Few customers would send
  their AD users through a second directory to reach AAP.
- IdM issues the domain controller's LDAPS certificate, because AAP already trusts
  IdM's CA. Most customers would use Microsoft's certificate service.
- It is the last step of `AD Day 1 - 0 Workflow`, so a rebuilt controller is linked
  again. The lookup account's password changes on every run.

### Phase 7: packaging

**Done** ([#1025](https://github.com/ericcames/sales.demos/issues/1025)). Identity servers are never torn
down on a schedule.

- A `sales-demos-idm` skill: preflight, then verification that asks IdM itself
  rather than trusting the playbook recap.
- An optional setup stage, off by default, so setup timing doesn't change.
- The IdM web UI in `env-urls.yml`.
- A talk track and run sheet under `docs/demos/identity/idm/`.
- Decide whether the nightly teardown schedules include `vm_role=idm` and `ad`
  ([#393](https://github.com/ericcames/sales.demos/issues/393)).

## Fallback: AWS (not needed)

Recorded in case a future environment cannot run the secondary network.

AWS removes the networking problem: static private IPs, a self-referencing
security group that opens all traffic inside the VPC, RHEL `Hourly2` AMIs with
working repositories, and a stock Windows Server 2022 AMI.

`terraform/aws` builds one VPC per state, all on `10.99.0.0/16`, against a
default limit of five VPCs per region. So IdM and AD would share a new
`terraform/aws-directory` root with its own VPC on `10.98.0.0/16`. LDAPS, SSH
and WinRM would open only to AAP's address, and Remote Desktop only to
`rdp_from`. Enrolled guests would join that VPC through an optional input on
`terraform/aws`.
