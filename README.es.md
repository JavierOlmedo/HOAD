<p align="center"><img src="assets/banners/hoad-banner.png" alt="HOAD - Heist of Active Directory" width="100%"></p>

# HOAD - Heist of Active Directory

**Un laboratorio de Active Directory vulnerable a propósito, inspirado en la serie *La Casa de Papel*.**
Monos rojos, máscaras de Dalí y dos golpes: primero la Fábrica (The Mint) y después el Banco (The Bank).

HOAD es una capa sobre [GOAD](https://github.com/Orange-Cyberdefense/GOAD) (Game of Active Directory): añade dos laboratorios y dos extensiones (una de ellas opcional), y el despliegue lo hace GOAD.

Todo lo que hay dentro del laboratorio está en inglés, con los nombres de la serie.

[English version](README.md)

📖 **Writeup:** hay un writeup público del atraco completo en hackpuntes — [Español](https://hackpuntes.com/es/posts/labs/hoad/) · [English](https://hackpuntes.com/posts/labs/hoad/).

> **Versión 2026.12.2.** El laboratorio `HOAD` completo, `HOAD-Light` y la extensión opcional `hoad-kali` se han desplegado y probado en Ludus (el writeup está enlazado arriba). La cadena completa está detonada de principio a fin, incluido el RCE del hook de Mint Git en CONTROLROOM (CVE-2026-60004), comprobado en Windows.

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
| PRINTROOM | Windows Server 2022 | mint.local | Controlador de dominio de la Fábrica |
| CONTROLROOM | Windows Server 2022 | mint.local | Servicios de certificados, base de datos de nóminas y el servidor Git interno |
| LOBBY | Debian 12 | mint.local | Portal web de visitas |
| GOLDVAULT | Windows Server 2025 | bank.local | Controlador de dominio del Banco |

| Laboratorio | Máquinas | RAM (aprox.) |
|---|---|---|
| `HOAD` | PRINTROOM, CONTROLROOM, LOBBY, GOLDVAULT | 15 GB |
| `HOAD-Light` | PRINTROOM, CONTROLROOM, LOBBY (solo la Fábrica) | 11 GB |

## Requisitos

- Un servidor [Ludus](https://docs.ludus.cloud/) con [GOAD](https://github.com/Orange-Cyberdefense/GOAD) instalado (guía de Ludus de GOAD).
- Plantillas de Ludus: `win2022-server-x64-template`, `win2025-server-x64-tpm-template` y `debian-12-x64-server-template`.
- Acceso a internet desde la range durante la instalación.
- Tu propia máquina atacante conectada a la range por el túnel WireGuard de Ludus, como en GOAD (ver [Máquina atacante](#máquina-atacante)).

De momento solo funciona en Ludus.

## Instalación

```bash
git clone https://github.com/Orange-Cyberdefense/GOAD.git
git clone https://github.com/JavierOlmedo/HOAD.git hoad
./hoad/install.sh ./GOAD

cd GOAD
./goad.sh -t install -l HOAD -p ludus -e hoad-web
```

Con `-l HOAD-Light` se instala el laboratorio pequeño. `install.sh` copia los laboratorios, las extensiones `hoad-web` y `hoad-kali` y un playbook en tu GOAD, y añade las listas de playbooks de HOAD a `playbooks.yml` (deja una copia en `playbooks.yml.hoad.bak`). Se puede volver a ejecutar después de actualizar.

Después de instalar, el fichero `C:\setup\hoad_cve_status.txt` de cada Windows dice qué caminos opcionales por CVE de Windows siguen abiertos con la build que has desplegado. El camino principal solo usa configuraciones que sobreviven a las actualizaciones de Windows.

## Máquina atacante

HOAD no despliega ninguna máquina atacante. Como en GOAD, te conectas a la range con el túnel WireGuard de Ludus y atacas desde tu propia máquina.

El túnel va enrutado, así que el tráfico que no sale del segmento de red local no te llega. Por eso, desde tu máquina no se puede envenenar la resolución de nombres por difusión (LLMNR y NBT-NS). La coerción y el relay necesitan que las máquinas del laboratorio lleguen a tu IP de WireGuard: en una range de Ludus por defecto llegan (probado en Ludus 1.11.5), salvo que hayas añadido reglas de red que lo bloqueen. Cuando una técnica tiene que hacerse dentro de la red del laboratorio (VLAN 10), tienes dos opciones:

- Hacerla desde una máquina del laboratorio que ya hayas tomado. Cada fase tiene más de un camino, así que estas técnicas nunca te dejan atascado.
- Desplegar la extensión opcional `hoad-kali`: un escritorio Kali Linux dentro de la VLAN 10. Necesita unos 4 GB de RAM más, que caben con `HOAD-Light` en un servidor de 19 GB de RAM, pero no con `HOAD` completo. Más detalles en [extensions/hoad-kali/README.md](extensions/hoad-kali/README.md).

```bash
./goad.sh -t install -l HOAD-Light -p ludus -e hoad-web -e hoad-kali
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
