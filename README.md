<p align="center"><img src="assets/banners/hoad-banner.png" alt="HOAD - Heist of Active Directory" width="100%"></p>

# HOAD - Heist of Active Directory

**A deliberately vulnerable Active Directory lab inspired by the heist series *Money Heist* (*La Casa de Papel*).**
Red jumpsuits, Dalí masks and two jobs: first The Mint, then The Bank.

HOAD is a layer on top of [GOAD](https://github.com/Orange-Cyberdefense/GOAD) (Game of Active Directory): it adds two labs and two extensions (one of them optional), and GOAD does the deployment, on any of its providers.

[Versión en español](README.es.md)

📖 **Walkthrough:** a full public writeup of the heist is on hackpuntes — [English](https://hackpuntes.com/posts/labs/hoad/) · [Español](https://hackpuntes.com/es/posts/labs/hoad/).

> **Version 2026.12.5.** HOAD ships the files for every GOAD provider: Ludus, VMware Workstation, VirtualBox, VMware ESXi, Proxmox, AWS and Azure. On Ludus the full `HOAD` lab, `HOAD-Light` and the optional `hoad-kali` extension are tested and the full chain is detonated end to end, including the Mint Git hook RCE on CONTROLROOM (CVE-2026-60004). See [Providers](#providers) for the others.

## The plan

The Professor has spent years preparing the biggest heist in history, in two jobs:

1. **The Mint** (`mint.local`): get in, take the print room and print your own money.
2. **The Bank** (`bank.local`): from The Mint, use the agreement between both institutions, reach the vault and melt the gold.

You are the crew and you start outside, with no credentials. Each phase of the heist belongs to a member of the crew:

| Phase | Crew | Objective |
|---|---|---|
| 1 | Rio | Get in through the lobby |
| 2 | Moscow | Dig the tunnel (tunnel mode, next version) |
| 3 | Tokyo | First account inside The Mint |
| 4 | Denver | Take the control room |
| 5 | Nairobi | Start the presses |
| 6 | Berlin | Run The Mint from the inside |
| 7 | Palermo | Cross over to The Bank |
| 8 | Bogotá | Open the vault and melt the gold |

As in GOAD, there is more than one way to get through each phase.

## Machines

| Machine | OS | Domain | Role |
|---|---|---|---|
| PRINTROOM | Windows Server 2022 (2019 outside Ludus) | mint.local | Domain controller of The Mint |
| CONTROLROOM | Windows Server 2022 (2019 outside Ludus) | mint.local | Certificate services, payroll database and the internal Git server |
| LOBBY | Debian 12 (Ubuntu 24.04 outside Ludus) | mint.local | Visitor services web portal |
| GOLDVAULT | Windows Server 2025 | bank.local | Domain controller of The Bank |

| Lab | Machines | RAM (approx.) |
|---|---|---|
| `HOAD` | PRINTROOM, CONTROLROOM, LOBBY, GOLDVAULT | 15 GB |
| `HOAD-Light` | PRINTROOM, CONTROLROOM, LOBBY (only The Mint) | 11 GB |

## Providers

HOAD ships the files for every GOAD provider. It is tested on Ludus, and [bl4ckarch](https://github.com/bl4ckarch) installed `HOAD` and `HOAD-Light` on VMware Workstation. The others are checked for syntax, not deployed yet. GOAD creates the machines with the images it already publishes for each one, so you need nothing beyond a working GOAD setup for your provider.

| Provider | Status | Images |
|---|---|---|
| Ludus | Tested end to end | Templates `win2022-server-x64-template`, `win2025-server-x64-tpm-template` and `debian-12-x64-server-template` |
| VMware Workstation | `HOAD` and `HOAD-Light` installed, `hoad-verify` 122 of 122 and 95 of 95. Full `HOAD` needs the network adapter fix of [GOAD #538](https://github.com/Orange-Cyberdefense/GOAD/pull/538), without it `ad-parent_domain.yml` fails | GOAD's Vagrant boxes (Windows Server 2019 and 2025) and `bento/ubuntu-24.04` |
| VirtualBox | Not tested yet | Same boxes as VMware Workstation |
| VMware ESXi | Not tested yet | Same boxes as VMware Workstation |
| Proxmox | Not tested yet | GOAD's templates `WinServer2019_x64`, `WinServer2025_x64` and `Ubuntu_2404_x64` |
| AWS | Not tested yet | Windows Server 2019 and 2025, Ubuntu 24.04 |
| Azure | Not tested yet | Windows Server 2019 and 2025, Ubuntu 24.04 |

GOAD has no Windows Server 2022 image, so outside Ludus PRINTROOM and CONTROLROOM run Windows Server 2019, and LOBBY runs Ubuntu 24.04 instead of Debian 12. The main path only uses misconfigurations, not a given Windows build. After the installation, `hoad-verify.yml` checks that your lab came out right (see [Installation](#installation)).

On AWS and Azure the cloud network carries no multicast, so the paths that poison LLMNR do not work there. The main path does not need them.

## Requirements

- [GOAD](https://github.com/Orange-Cyberdefense/GOAD) working with your provider: follow GOAD's guide for it. On Ludus, the templates listed above.
- Internet access from the lab during the installation.
- Your own attacking machine that reaches the lab network, as in GOAD (see [Attacking machine](#attacking-machine)).

## Installation

```bash
git clone https://github.com/Orange-Cyberdefense/GOAD.git
git clone https://github.com/JavierOlmedo/HOAD.git hoad
./hoad/install.sh ./GOAD

cd GOAD
./goad.sh -t install -l HOAD -p ludus
```

Use the provider you run GOAD on (`ludus`, `vmware`, `virtualbox`, `vmware_esxi`, `proxmox`, `aws` or `azure`), and `-l HOAD-Light` for the smaller lab. The webs install with the lab.

`install.sh` copies the labs, the `hoad-web` and `hoad-kali` extensions and the HOAD playbooks into your GOAD clone, and adds the HOAD playbook lists to `playbooks.yml` (a backup is kept as `playbooks.yml.hoad.bak`). It can be run again after an update. It was tested with GOAD commit `74af01e`, and warns if your clone is at a different one.

When the installation ends, check the lab from the GOAD console. It only reads the configuration and changes nothing:

```text
load <instance>
provision hoad-verify.yml
```

On VMware Workstation, VirtualBox and VMware ESXi, run `disable_vagrant` from the GOAD console before you play: `vagrant/vagrant` is an administrator on every machine. Then restart the machines from the hypervisor, not with GOAD's `start` and `stop`, because Vagrant can no longer log in.

On an instance made with HOAD 2026.12.2 or older, add the webs with `install_extension hoad-web`.

After the installation, `C:\setup\hoad_cve_status.txt` on each Windows machine says which optional Windows CVE paths are still open with the build you deployed. The main path only uses misconfigurations that survive Windows updates.

### CONTROLROOM cannot join the domain on Ludus

If `ad-members.yml` fails because the SID of the domain is identical to the SID of the machine, sysprep failed on the Server 2022 machines and both kept the SID of the template. Seen on Ludus 1.11.5 in December 2026: Microsoft Edge updates itself on the first boot and leaves an app package that sysprep does not accept, and Ludus continues without an error. `C:\Windows\System32\Sysprep\Panther\setuperr.log` shows `0x3cf2`.

Ludus 2.2.4 and newer remove this package and run sysprep again on their own, so update Ludus if you can. On an older version, on CONTROLROOM, in PowerShell as `localuser`, remove the package and run sysprep again. The machine restarts:

```powershell
Get-AppxPackage Microsoft.MicrosoftEdge.Stable | Remove-AppxPackage
C:\Windows\System32\Sysprep\sysprep.exe /generalize /quiet /reboot /oobe /unattend:C:\ludus\sysprep\oob-disable.xml
```

When it is back, continue the installation of the same instance:

```bash
./goad.sh -t install -i <instance>
```

## Attacking machine

HOAD does not deploy an attacking machine. As in GOAD, you attack from your own machine:

- **Ludus:** through the Ludus WireGuard tunnel (details below).
- **VMware Workstation and VirtualBox:** from a machine on the lab's private network (`192.168.56.0/24` by default), such as your host or your own Kali VM attached to that network. It is the same network segment as the lab, so LLMNR poisoning works from there.
- **VMware ESXi, Proxmox, AWS and Azure:** the way GOAD gives you into the lab on that provider (its VPN or its jumpbox).

On Ludus the tunnel is routed, so traffic that never leaves the local network segment does not reach you. That rules out poisoning broadcast and multicast name resolution (LLMNR and NBT-NS) from your machine. Coercion and relay attacks need the lab machines to reach your WireGuard address: on a default Ludus range they do (tested on Ludus 1.11.5), unless you have added network rules that block it. When a technique needs to run inside the lab network (VLAN 10), you have two options:

- Run it from a lab machine you have already taken over. Every phase has more than one path, so you are never stuck on these techniques.
- Deploy the optional `hoad-kali` extension: a Kali Linux desktop inside the lab network, on Ludus, VMware Workstation or VirtualBox. It needs about 4 GB of RAM more, which fits with `HOAD-Light` on a server with 19 GB of RAM, but not with the full `HOAD`. See [extensions/hoad-kali/README.md](extensions/hoad-kali/README.md).

```bash
./goad.sh -t install -l HOAD-Light -p ludus -e hoad-kali
```

On an instance that already exists, run `install_extension hoad-kali` from the GOAD console.

## Warning

HOAD is deliberately vulnerable. Never expose it to the internet or to a network you do not control. Use it only to learn and to practise, in your own lab.

## Disclaimer

HOAD is an educational fan project. It is not affiliated with, endorsed by or connected to *Money Heist* / *La Casa de Papel*, Atresmedia, Netflix, the Fundació Gala-Salvador Dalí, the Spanish Royal Mint (FNMT-RCM) or the Bank of Spain. **The Mint** and **The Bank** are fictional organisations, and every person, account and document in the lab is fictional.

## Credits

- [GOAD](https://github.com/Orange-Cyberdefense/GOAD) by Orange Cyberdefense: HOAD reuses its format, roles and scripts.
- [Ludus](https://ludus.cloud/) by Bad Sector Labs.

## License

[GPL-3.0](LICENSE), the same license as GOAD.

## Support

If HOAD is useful to you, a ⭐ on GitHub helps a lot, and you can also buy me a coffee.

[![Buy Me a Coffee](https://img.shields.io/badge/Buy%20me%20a%20coffee-javierolmedo-FFDD00?logo=buymeacoffee&logoColor=black)](https://buymeacoffee.com/javierolmedo)

<div align="center">

Made with ❤️ in Spain

</div>
