<p align="center"><img src="assets/banners/hoad-banner.png" alt="HOAD - Heist of Active Directory" width="100%"></p>

# HOAD - Heist of Active Directory

**A deliberately vulnerable Active Directory lab inspired by the heist series *Money Heist* (*La Casa de Papel*).**
Red jumpsuits, Dalí masks and two jobs: first The Mint, then The Bank.

HOAD is a layer on top of [GOAD](https://github.com/Orange-Cyberdefense/GOAD) (Game of Active Directory): it adds two labs and two extensions (one of them optional), and GOAD does the deployment.

[Versión en español](README.es.md)

📖 **Walkthrough:** a full public writeup of the heist is on hackpuntes — [English](https://hackpuntes.com/posts/labs/hoad/) · [Español](https://hackpuntes.com/es/posts/labs/hoad/).

> **Version 2026.12.2.** The full `HOAD` lab, `HOAD-Light` and the optional `hoad-kali` extension have all been deployed and tested on Ludus (walkthrough linked above). The full chain is detonated end to end, including the Mint Git hook RCE on CONTROLROOM (CVE-2026-60004), verified on Windows.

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
| PRINTROOM | Windows Server 2022 | mint.local | Domain controller of The Mint |
| CONTROLROOM | Windows Server 2022 | mint.local | Certificate services, payroll database and the internal Git server |
| LOBBY | Debian 12 | mint.local | Visitor services web portal |
| GOLDVAULT | Windows Server 2025 | bank.local | Domain controller of The Bank |

| Lab | Machines | RAM (approx.) |
|---|---|---|
| `HOAD` | PRINTROOM, CONTROLROOM, LOBBY, GOLDVAULT | 15 GB |
| `HOAD-Light` | PRINTROOM, CONTROLROOM, LOBBY (only The Mint) | 11 GB |

## Requirements

- A [Ludus](https://docs.ludus.cloud/) server with [GOAD](https://github.com/Orange-Cyberdefense/GOAD) installed (see the GOAD Ludus guide).
- Ludus templates: `win2022-server-x64-template`, `win2025-server-x64-tpm-template` and `debian-12-x64-server-template`.
- Internet access from the range during the installation.
- Your own attacking machine connected to the range through the Ludus WireGuard tunnel, as in GOAD (see [Attacking machine](#attacking-machine)).

Only Ludus is supported for now.

## Installation

```bash
git clone https://github.com/Orange-Cyberdefense/GOAD.git
git clone https://github.com/JavierOlmedo/HOAD.git hoad
./hoad/install.sh ./GOAD

cd GOAD
./goad.sh -t install -l HOAD -p ludus -e hoad-web
```

Use `-l HOAD-Light` for the smaller lab. `install.sh` copies the labs, the `hoad-web` and `hoad-kali` extensions and one playbook into your GOAD clone, and adds the HOAD playbook lists to `playbooks.yml` (a backup is kept as `playbooks.yml.hoad.bak`). It can be run again after an update.

After the installation, `C:\setup\hoad_cve_status.txt` on each Windows machine says which optional Windows CVE paths are still open with the build you deployed. The main path only uses misconfigurations that survive Windows updates.

## Attacking machine

HOAD does not deploy an attacking machine. As in GOAD, you connect to the range with the Ludus WireGuard tunnel and attack from your own machine.

The tunnel is routed, so traffic that never leaves the local network segment does not reach you. That rules out poisoning broadcast and multicast name resolution (LLMNR and NBT-NS) from your machine. Coercion and relay attacks need the lab machines to reach your WireGuard address: on a default Ludus range they do (tested on Ludus 1.11.5), unless you have added network rules that block it. When a technique needs to run inside the lab network (VLAN 10), you have two options:

- Run it from a lab machine you have already taken over. Every phase has more than one path, so you are never stuck on these techniques.
- Deploy the optional `hoad-kali` extension: a Kali Linux desktop inside VLAN 10. It needs about 4 GB of RAM more, which fits with `HOAD-Light` on a server with 19 GB of RAM, but not with the full `HOAD`. See [extensions/hoad-kali/README.md](extensions/hoad-kali/README.md).

```bash
./goad.sh -t install -l HOAD-Light -p ludus -e hoad-web -e hoad-kali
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
