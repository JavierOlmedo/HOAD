<p align="center"><img src="assets/banners/hoad-banner.png" alt="HOAD - Heist of Active Directory" width="100%"></p>

# HOAD - Heist of Active Directory

**Un laboratorio de Active Directory vulnerable a propósito, inspirado en la serie *La Casa de Papel*.**
Monos rojos, máscaras de Dalí y dos golpes: primero la Fábrica (The Mint) y después el Banco (The Bank).

HOAD es una capa sobre [GOAD](https://github.com/Orange-Cyberdefense/GOAD) (Game of Active Directory): añade dos laboratorios y dos extensiones (una de ellas opcional), y el despliegue lo hace GOAD, en cualquiera de sus proveedores.

Todo lo que hay dentro del laboratorio está en inglés, con los nombres de la serie.

[English version](README.md)

📖 **Writeup:** hay un writeup público del atraco completo en hackpuntes — [Español](https://hackpuntes.com/es/posts/labs/hoad/) · [English](https://hackpuntes.com/posts/labs/hoad/).

> **Versión 2026.12.5.** HOAD trae los ficheros de todos los proveedores de GOAD: Ludus, VMware Workstation, VirtualBox, VMware ESXi, Proxmox, AWS y Azure. En Ludus están probados el laboratorio `HOAD` completo, `HOAD-Light` y la extensión opcional `hoad-kali`, y la cadena completa está detonada de principio a fin, incluido el RCE del hook de Mint Git en CONTROLROOM (CVE-2026-60004). El estado de los demás está en [Proveedores](#proveedores).

## El plan

El Profesor lleva años preparando el mayor atraco de la historia, en dos golpes:

1. **The Mint** (`mint.local`): entrar, hacerse con la sala de impresión e imprimir dinero propio.
2. **The Bank** (`bank.local`): desde la Fábrica, aprovechar el acuerdo entre las dos instituciones, llegar a la cámara y fundir el oro.

Tú eres la banda y empiezas fuera, sin credenciales. Cada fase del atraco es cosa de un miembro de la banda:

| Fase | Quién | Objetivo |
|---|---|---|
| 1 | Río | Entrar por el vestíbulo |
| 2 | Moscú | Cavar el túnel (modo túnel, próxima versión) |
| 3 | Tokio | Primera cuenta dentro de la Fábrica |
| 4 | Denver | Hacerse con la sala de control |
| 5 | Nairobi | Poner en marcha las prensas |
| 6 | Berlín | Mandar dentro de la Fábrica |
| 7 | Palermo | Pasar al Banco |
| 8 | Bogotá | Abrir la cámara y fundir el oro |

Como en GOAD, en cada fase hay más de un camino.

## Máquinas

| Máquina | Sistema | Dominio | Papel |
|---|---|---|---|
| PRINTROOM | Windows Server 2022 (2019 fuera de Ludus) | mint.local | Controlador de dominio de la Fábrica |
| CONTROLROOM | Windows Server 2022 (2019 fuera de Ludus) | mint.local | Servicios de certificados, base de datos de nóminas y el servidor Git interno |
| LOBBY | Debian 12 (Ubuntu 24.04 fuera de Ludus) | mint.local | Portal web de visitas |
| GOLDVAULT | Windows Server 2025 | bank.local | Controlador de dominio del Banco |

| Laboratorio | Máquinas | RAM (aprox.) |
|---|---|---|
| `HOAD` | PRINTROOM, CONTROLROOM, LOBBY, GOLDVAULT | 15 GB |
| `HOAD-Light` | PRINTROOM, CONTROLROOM, LOBBY (solo la Fábrica) | 11 GB |

## Proveedores

HOAD trae los ficheros para todos los proveedores de GOAD. Está probado en Ludus, y [bl4ckarch](https://github.com/bl4ckarch) ha instalado `HOAD` y `HOAD-Light` en VMware Workstation. En los demás está comprobada la sintaxis, no el despliegue. GOAD crea las máquinas con las imágenes que ya publica para cada uno, así que no necesitas nada más que tener GOAD funcionando con tu proveedor.

| Proveedor | Estado | Imágenes |
|---|---|---|
| Ludus | Probado de principio a fin | Plantillas `win2022-server-x64-template`, `win2025-server-x64-tpm-template` y `debian-12-x64-server-template` |
| VMware Workstation | `HOAD` y `HOAD-Light` instalados, `hoad-verify` 122 de 122 y 95 de 95. `HOAD` completo necesita el arreglo de los adaptadores de red de [GOAD #538](https://github.com/Orange-Cyberdefense/GOAD/pull/538), sin él falla `ad-parent_domain.yml` | Las cajas de Vagrant de GOAD (Windows Server 2019 y 2025) y `bento/ubuntu-24.04` |
| VirtualBox | Sin probar todavía | Las mismas cajas que VMware Workstation |
| VMware ESXi | Sin probar todavía | Las mismas cajas que VMware Workstation |
| Proxmox | Sin probar todavía | Las plantillas de GOAD `WinServer2019_x64`, `WinServer2025_x64` y `Ubuntu_2404_x64` |
| AWS | Sin probar todavía | Windows Server 2019 y 2025, Ubuntu 24.04 |
| Azure | Sin probar todavía | Windows Server 2019 y 2025, Ubuntu 24.04 |

GOAD no tiene imagen de Windows Server 2022, así que fuera de Ludus PRINTROOM y CONTROLROOM llevan Windows Server 2019, y LOBBY lleva Ubuntu 24.04 en lugar de Debian 12. El camino principal solo usa configuraciones, no una build concreta de Windows. Después de instalar, `hoad-verify.yml` comprueba que tu laboratorio ha quedado bien (ver [Instalación](#instalación)).

En AWS y Azure la red de la nube no transporta multicast, así que allí no funcionan los caminos que envenenan LLMNR. El camino principal no los necesita.

## Requisitos

- [GOAD](https://github.com/Orange-Cyberdefense/GOAD) funcionando con tu proveedor: sigue la guía de GOAD para él. En Ludus, las plantillas de la tabla de arriba.
- Acceso a internet desde el laboratorio durante la instalación.
- Tu propia máquina atacante con acceso a la red del laboratorio, como en GOAD (ver [Máquina atacante](#máquina-atacante)).

## Instalación

```bash
git clone https://github.com/Orange-Cyberdefense/GOAD.git
git clone https://github.com/JavierOlmedo/HOAD.git hoad
./hoad/install.sh ./GOAD

cd GOAD
./goad.sh -t install -l HOAD -p ludus
```

Pon el proveedor con el que usas GOAD (`ludus`, `vmware`, `virtualbox`, `vmware_esxi`, `proxmox`, `aws` o `azure`), y `-l HOAD-Light` para el laboratorio pequeño. Las webs se instalan con el laboratorio.

`install.sh` copia los laboratorios, las extensiones `hoad-web` y `hoad-kali` y los playbooks de HOAD en tu GOAD, y añade las listas de playbooks de HOAD a `playbooks.yml` (deja una copia en `playbooks.yml.hoad.bak`). Se puede volver a ejecutar después de actualizar. Está probado con el commit `74af01e` de GOAD y avisa si tu copia está en otro.

Cuando termine la instalación, comprueba el laboratorio desde la consola de GOAD. Solo lee la configuración y no cambia nada:

```text
load <instancia>
provision hoad-verify.yml
```

En VMware Workstation, VirtualBox y VMware ESXi, ejecuta `disable_vagrant` desde la consola de GOAD antes de jugar: `vagrant/vagrant` es administrador en todas las máquinas. Después reinicia las máquinas desde el hipervisor, no con `start` y `stop` de GOAD, porque Vagrant ya no puede entrar.

En una instancia creada con HOAD 2026.12.2 o anterior, añade las webs con `install_extension hoad-web`.

Después de instalar, el fichero `C:\setup\hoad_cve_status.txt` de cada Windows dice qué caminos opcionales por CVE de Windows siguen abiertos con la build que has desplegado. El camino principal solo usa configuraciones que sobreviven a las actualizaciones de Windows.

### CONTROLROOM no puede unirse al dominio en Ludus

Si `ad-members.yml` falla porque el SID del dominio es idéntico al de la máquina, el sysprep ha fallado en las máquinas con Server 2022 y las dos se han quedado con el SID de la plantilla. Visto en Ludus 1.11.5 en diciembre de 2026: Microsoft Edge se actualiza solo en el primer arranque y deja un paquete que sysprep no acepta, y Ludus sigue sin dar ningún error. En `C:\Windows\System32\Sysprep\Panther\setuperr.log` aparece `0x3cf2`.

Ludus 2.2.4 y posteriores quitan ese paquete y repiten el sysprep por su cuenta, así que actualiza Ludus si puedes. En una versión anterior, en CONTROLROOM, en PowerShell como `localuser`, quita el paquete y repite el sysprep. La máquina se reinicia:

```powershell
Get-AppxPackage Microsoft.MicrosoftEdge.Stable | Remove-AppxPackage
C:\Windows\System32\Sysprep\sysprep.exe /generalize /quiet /reboot /oobe /unattend:C:\ludus\sysprep\oob-disable.xml
```

Cuando vuelva, continúa la instalación de la misma instancia:

```bash
./goad.sh -t install -i <instancia>
```

## Máquina atacante

HOAD no despliega ninguna máquina atacante. Como en GOAD, atacas desde tu propia máquina:

- **Ludus:** por el túnel WireGuard de Ludus (detalles abajo).
- **VMware Workstation y VirtualBox:** desde una máquina en la red privada del laboratorio (`192.168.56.0/24` por defecto), como tu propio equipo o tu Kali conectada a esa red. Es el mismo segmento de red que el laboratorio, así que desde ahí sí se puede envenenar LLMNR.
- **VMware ESXi, Proxmox, AWS y Azure:** por la vía que te da GOAD para entrar al laboratorio en ese proveedor (su VPN o su jumpbox).

En Ludus el túnel va enrutado, así que el tráfico que no sale del segmento de red local no te llega. Por eso, desde tu máquina no se puede envenenar la resolución de nombres por difusión (LLMNR y NBT-NS). La coerción y el relay necesitan que las máquinas del laboratorio lleguen a tu IP de WireGuard: en una range de Ludus por defecto llegan (probado en Ludus 1.11.5), salvo que hayas añadido reglas de red que lo bloqueen. Cuando una técnica tiene que hacerse dentro de la red del laboratorio (VLAN 10), tienes dos opciones:

- Hacerla desde una máquina del laboratorio que ya hayas tomado. Cada fase tiene más de un camino, así que estas técnicas nunca te dejan atascado.
- Desplegar la extensión opcional `hoad-kali`: un escritorio Kali Linux dentro de la red del laboratorio, en Ludus, VMware Workstation o VirtualBox. Necesita unos 4 GB de RAM más, que caben con `HOAD-Light` en un servidor de 19 GB de RAM, pero no con `HOAD` completo. Más detalles en [extensions/hoad-kali/README.md](extensions/hoad-kali/README.md).

```bash
./goad.sh -t install -l HOAD-Light -p ludus -e hoad-kali
```

En una instancia que ya existe, ejecuta `install_extension hoad-kali` desde la consola de GOAD.

## Aviso

HOAD es vulnerable a propósito. No lo expongas nunca a internet ni a una red que no controles. Úsalo solo para aprender y practicar, en tu propio laboratorio.

## Descargo de responsabilidad

HOAD es un proyecto educativo hecho por fans. No tiene relación con *La Casa de Papel* / *Money Heist*, Atresmedia, Netflix, la Fundació Gala-Salvador Dalí, la Fábrica Nacional de Moneda y Timbre ni el Banco de España, ni cuenta con su aprobación. **The Mint** y **The Bank** son organizaciones ficticias, y todas las personas, cuentas y documentos del laboratorio son ficticios.

## Créditos

- [GOAD](https://github.com/Orange-Cyberdefense/GOAD) de Orange Cyberdefense: HOAD usa su formato, sus roles y sus scripts.
- [Ludus](https://ludus.cloud/) de Bad Sector Labs.

## Licencia

[GPL-3.0](LICENSE), la misma licencia que GOAD.

## Apoya el proyecto

Si HOAD te resulta útil, una ⭐ en GitHub ayuda mucho, y también puedes invitarme a un café.

[![Invítame a un café](https://img.shields.io/badge/Inv%C3%ADtame%20a%20un%20caf%C3%A9-javierolmedo-FFDD00?logo=buymeacoffee&logoColor=black)](https://buymeacoffee.com/javierolmedo)

<div align="center">

Hecho con ❤️ en España

</div>
