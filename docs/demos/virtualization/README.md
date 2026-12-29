# Virtualization and Cloud

One workflow in Ansible Automation Platform builds a Linux or Windows server on
**OpenShift Virtualization, AWS or Azure**, or on several of them at once. Then
the same Ansible content configures, scans and checks it.

## Which demo to open

| You want to show | Open |
|---|---|
| The life of a virtual machine: build, patch, scan, tear down | [OpenShift Virtualization](openshift-virtualization/README.md) |
| Terraform and Ansible working together, on more than one platform | [Terraform and Ansible, together](terraform/README.md) |
| How to build on a public cloud, and what to watch for | [AWS](aws.md), [Azure](azure.md) |

Length and status are in the [demo list](../README.md#use-cases).

## The three platforms

| | OpenShift Virtualization | AWS | Azure |
|---|---|---|---|
| **Survey choice** | `ocpvirt` | `aws` | `azure` |
| **Linux** | RHEL 9 | RHEL 9 | RHEL 9 |
| **Windows** | Server 2022 | Server 2022 | Server 2022 |
| **Image** | Our own, CIS Level 1 hardened | Red Hat's and Amazon's | Red Hat's and Microsoft's |
| **`large`** | 4 vCPU / 16 GiB | 4 vCPU / 16 GiB | 4 vCPU / 16 GiB |
| **Web page** | `https`, through a Route | `http`, on a public address | `http`, on a public address |
| **Costs money while it exists** | No, it uses the cluster you have | Yes | Yes |

The hardened images come from the [image factory](../../image-factory/README.md).
