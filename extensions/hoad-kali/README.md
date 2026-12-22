# hoad-kali

Optional extension for the HOAD labs (`HOAD` and `HOAD-Light`). It adds a Kali desktop inside the lab network.

| Machine | Image | Network | RAM |
|---|---|---|---|
| kali | Ludus: `kali-x64-desktop-template`<br>VirtualBox and VMware: `kalilinux/rolling` box | VLAN 10 or the lab network, `.99` | 4 GB |

Providers: `ludus`, `virtualbox` and `vmware`. There is no Kali for Proxmox, AWS, Azure or VMware ESXi: on those, attack from your own machine or from a lab machine you have taken over.

## Do you need it?

No. As with GOAD, the lab is meant to be attacked from your own machine through the Ludus WireGuard tunnel.

Broadcast and multicast traffic (LLMNR, NBT-NS) does not cross the Ludus router, so a few techniques only work from inside VLAN 10. Without this extension you can still do them from a lab machine you have taken over. This extension is for people with resources to spare who prefer a Kali that is already inside.

## What it installs

The Ludus Kali template ships core only, so the extension installs a focused attack toolset with `apt`: `responder`, `python3-impacket`, `impacket-scripts`, `netexec`, `certipy-ad`, `bloodyad`, `bloodhound.py`, `python3-ldap3`, `krb5-user`, `smbclient`, `hashcat`, `john`, `nmap` and `wordlists`. That is enough to walk the whole HOAD chain from inside the VLAN. For the full Kali toolset, run `sudo apt install kali-linux-default` on the box.

The lab DNS must resolve the internet for this to work. On Ludus that is the AdGuard of the range router, which HOAD does not change: if your network blocks its upstream DNS server, set another one in AdGuard.

## Resources

| Lab | Lab RAM (with the router) | With hoad-kali |
|---|---|---|
| `HOAD-Light` | about 11 GB | about 15 GB: fits on a 19 GB server |
| `HOAD` | about 15 GB | about 19 GB: does **not** fit on a 19 GB server |

## Install

```bash
./goad.sh -t install -l HOAD-Light -p ludus -e hoad-kali
```

or, on an existing instance, `install_extension hoad-kali` from the GOAD console (Ludus then deploys the new VM). On VirtualBox and VMware the Vagrantfile gets the new box and the VM is created with `vagrant up`.

On VirtualBox or VMware, replace `-p ludus` with `-p virtualbox` or `-p vmware`.

The Kali is not joined to any domain. Log in with the credentials of the Ludus Kali template (`kali` / `kali`). On VirtualBox and VMware the box uses the Vagrant defaults (`vagrant` / `vagrant`), and SSH is also forwarded to `127.0.0.1:2299`.
