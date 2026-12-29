# RHEL 10 CIS Level 1

The RHEL 10 image is built the same way as the [RHEL 9](rhel9.md) one: Red Hat
Image Builder applies the CIS profile while it composes the image, and the
result is published as a containerDisk for OpenShift Virtualization.

| | |
|---|---|
| **Image** | `quay.io/zigfreed/rhel10-cis-l1-golden`, **public**, no pull secret needed |
| **First tag to use** | `20261228-2126` (RHEL 10.3) |
| **Benchmark** | CIS Red Hat Enterprise Linux 10 v1.0.1, Level 1 Server |
| **Score** | **97.95** (287 pass, 6 fail), against the same 95 gate as RHEL 9 |
| **Built by** | `build_cis_containerdisk.yml -e rhel_major=10` |
| **Rebuilt** | Monthly, by the same GitHub Action as RHEL 9 |

!!! note "Published, not used by the demos yet"
    `sales.demos` still builds RHEL 9 servers. Its image link, compliance scan
    and VM build are written for RHEL 9, and none of the demo steps have been
    tried on RHEL 10.

## Building it

It needs only a Red Hat token and a Quay login:

```bash
podman login quay.io
ansible-playbook playbooks/build_cis_containerdisk.yml -e rhel_major=10
```

Leave out `-e rhel_major=10` and it builds RHEL 9. The playbook refuses to push
one version into the other's repository, because a published tag is never reused.

## What was measured

RHEL 10 has no AWS image to borrow a score from, so this image was measured
itself. It was pulled back from Quay, booted, and scanned with OpenSCAP. It
booted with SELinux enforcing and no failed services.

`score = pass / (pass + fail)`, the same formula as RHEL 9.

### The six failures

Five are the [RHEL 9 exemptions](rhel9.md#the-five-failures-are-documented-not-hidden),
for the same kind of reason: `grub2_password`, `ensure_root_password_configured`,
`file_permission_user_init_files`, `partition_for_tmp` and
`sshd_limit_user_access`.

The sixth is new in RHEL 10:

| Rule | Severity | Why it fails |
|---|---|---|
| `service_systemd-journal-upload_enabled` | medium | The service sends logs to a central log server, and there is none to send to yet. The image keeps it from starting, and failing, until one is configured |

To send logs somewhere, name the server and start the service. After that it
starts at every boot:

```bash
sudo mkdir -p /etc/systemd/journal-upload.conf.d
printf '[Upload]\nURL=https://<log-server>:19532\n' \
  | sudo tee /etc/systemd/journal-upload.conf.d/server.conf
sudo systemctl start systemd-journal-upload
```

!!! warning "This scan is not a gate"
    It was run by hand on one tag. The monthly rebuild does not scan what it
    publishes, so quote the score with its tag.

## What is different from RHEL 9

**Logs are in the journal only.** The RHEL 10 benchmark wants one logging system
running, not two, so rsyslog is off, and `/var/log/messages` and
`/var/log/secure` exist but stay empty. The journal is kept across reboots:

```bash
journalctl -u sshd        # one service
journalctl -p err -b      # errors since the last boot
```

RHEL 9 fails the same rule today, with both running. That is open work:
[image.builder.pipeline#144](https://github.com/ericcames/image.builder.pipeline/issues/144).

**One more package.** The RHEL 10 benchmark requires `sequoia-sq`, an OpenPGP
tool, and the image includes it.

## What it does not cover

- **No AWS image.** `build_cis_image.yml` still builds RHEL 9 only
- **No policy data.** There is no `data.json` for RHEL 10
- **Level 1 only**, the same as RHEL 9

## Related

- [RHEL 9](rhel9.md) — the path this one follows
- [Compliance evidence](compliance-evidence.md) — what a score does and does not prove
- [Operations](operations.md) — the monthly rebuild and its secrets
