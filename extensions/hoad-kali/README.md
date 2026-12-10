# hoad-kali

Optional extension for the HOAD labs (`HOAD` and `HOAD-Light`). It adds a Kali desktop inside the lab network.

| Machine | Template | Network | RAM |
|---|---|---|---|
| kali | `kali-x64-desktop-template` | VLAN 10, `.99` | 4 GB |

## Do you need it?

No. As with GOAD, the lab is meant to be attacked from your own machine through the Ludus WireGuard tunnel.

Broadcast and multicast traffic (LLMNR, NBT-NS) does not cross the Ludus router, so a few techniques only work from inside VLAN 10. Without this extension you can still do them from a lab machine you have taken over. This extension is for people with resources to spare who prefer a Kali that is already inside.

## Resources

| Lab | Lab RAM (with the router) | With hoad-kali |
|---|---|---|
| `HOAD-Light` | about 11 GB | about 15 GB: fits on a 19 GB server |
| `HOAD` | about 15 GB | about 19 GB: does **not** fit on a 19 GB server |

## Install

```bash
./goad.sh -t install -l HOAD-Light -p ludus -e hoad-web -e hoad-kali
```

or, on an existing instance, `install_extension hoad-kali` from the GOAD console (Ludus then deploys the new VM).

The Kali is not joined to any domain and GOAD does not configure it. Use the credentials of the Ludus Kali template.
