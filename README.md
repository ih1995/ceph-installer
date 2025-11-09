# Ceph-Installer


## Overview

**Ceph-Installer** is a lightweight Bash automation toolkit designed to install and configure **Ceph clusters** on **Ubuntu 22.04 (Jammy)** nodes using **Docker CE** as the container engine instead of Podman.  
Each versioned setup script (`setup-v17.sh`, `setup-v18.sh`, `setup-v19.sh`) corresponds to a specific Ceph release branch:

| Script | Ceph Release | Code Name | Description |
|--------|---------------|------------|-------------|
| `setup-v17.sh` | v17.x | Quincy | Legacy minimal installer; modifies `/usr/sbin/cephadm` repo source directly. |
| `setup-v18.sh` | v18.x | Reef | Current LTS installer; adds Ceph repository and Docker registry mapping. |
| `setup-v19.sh` | v19.x | Squid | Next-generation installer using same architecture as `v18` with newer package source. |

---

## Repository Variants

| Mirror Type | URL |
|--------------|-----|
| GitLab Main | `https://gitlab.homayouni.info/homayouni/ceph-installer` |
| Docker Registry | `registry.homayouni.info` |
| Package Mirror | `http://mirror.homayouni.info/download.ceph.com/` |

---

## Version Differences Summary

| Feature | v17 (Quincy) | v18 (Reef) | v19 (Squid) |
|----------|---------------|------------|-------------|
| Root & OS Check | ✔ | ✔ | ✔ |
| Docker CE Installer | ✔ | ✔ | ✔ |
| Repository Key | ✖ | ✔ | ✔ |
| APT Repo Added | ✖ | ✔ | ✔ |
| Docker Daemon Config | ✖ | ✔ | ✔ |
| /etc/hosts Re-map | ✖ | ✔ | ✔ |
| Public Key Display | ✔ | ✔ | ✔ |
| Best for Ubuntu 22.04 | ✖ | **✅ Recommended** | ⚠ Beta |


---

## Supported Platform

- **Operating System:** Ubuntu 22.04 (Jammy)
- **Architecture:** x86_64 / AMD64
- **Container Engine:** Docker CE (via `docker-installer.sh` submodule)
- **Repository Registry:** `registry.homayouni.info`

---

## Project Components and Workflow

Each setup script performs the following automated steps:

### 1. Root Privilege Verification
Downloads and runs the latest version of the [`check-root-privilege`](https://gitlab.homayouni.info/homayouni/check-root-privilege) helper repository to ensure script execution under root privilege.

### 2. OS Version Validation
Clones and executes [`find-os-version`](https://gitlab.homayouni.info/homayouni/find-os-version`) to verify the host runs Ubuntu **22.04 (Jammy)**.
If not detected, script stops with error message:  
```Only jammy distribution [Linux Ubuntu 22.04] supported```

### 3. Docker CE Installation
Uses [docker-installer](https://gitlab.homayouni.info/homayouni/docker-installer) from `/opt` to deploy the latest stable **Docker CE** with system-level daemon configuration.

### 4. Ceph Repository Configuration
- Adds a Ceph Debian source mirror from `mirror.homayouni.info`.
- Imports Ceph GPG key (`release.asc`).
- Updates APT package cache and installs essential packages:

```bash
apt-get install -y cephadm ceph-common lvm2 net-tools
```

### 5. Docker Daemon Customization
Adds insecure registry support for internal registry and official quay.io mirror:
```json
{
  "insecure-registries": ["registry.homayouni.info", "quay.io"]
}
```

Automatically restarts Docker service and injects a local `/etc/hosts` override mapping quay.io to the internal registry IP:
```bash
grep "$registry_ip quay.io" /etc/hosts &> /dev/null || echo "$registry_ip quay.io" >> /etc/hosts
```

### 6. Ceph Public Key Handling
After installation, generates `/etc/ceph/ceph.pub` which must be manually copied to each worker node under `/root/.ssh/authorized_keys`.

---

## Bootstrap Example

Once all nodes have synchronized clocks and Docker/registry setup completed, Ceph cluster initialization can begin from the **master node**:

```bash
cephadm bootstrap --mon-ip 192.168.1.11 --cluster-network 192.168.1.0/24
```

This creates the initial monitor, manager, and storage daemons, configured for secure remote orchestration.

---

## Recommended Usage

For **production clusters**, use **setup-v18.sh (Ceph Reef)** — it's the LTS release compatible with:
- **Ubuntu 22.04 (Jammy)**
- **RKE2 v1.34+ Kubernetes stack**
- **Docker CE engine**

---

## Notes for Cluster Administrators

Before running any installer:
1. Ensure system clocks are synchronized across all nodes.
2. Execute `setup-v18.sh` only under root privilege (`sudo -i`).
3. Verify network connectivity between nodes and internal registry.
4. Add `/etc/ceph/ceph.pub` to each node's authorized hosts before bootstrap.

---

## License

The Hand Project is licensed under the GNU General Public License v3.0 (GPL‑3.0).

You are free to use, modify, and distribute this software, provided that:
- All redistributions must include the same license and attribution.
- Any derivative work must be released under GPL‑3.0 as well.
- There is no warranty; this software is provided “as is”.

For full license terms, see: [https://www.gnu.org/licenses/gpl-3.0.txt](https://www.gnu.org/licenses/gpl-3.0.txt)

---

## Author Notes
This script is part of the **Homayouni.info Infrastructure Toolkit**, a collection of deployment and observability automation utilities designed for reliability and minimal user intervention.

---

## Credits
- **Developed and maintained** – *Iman Homayouni*  
- **Documentation** – *ChatGPT (OpenAI)*  
© 2025 Homayouni.info
