# Procediment per crear l'script `CrearGrup.ps1`

En aquest document explico els passos que he seguit per construir l'script `CrearGrup.ps1`, que crea els grups de seguretat de MusicCloud a Active Directory a partir d'un fitxer CSV. També permet afegir grups dins d'altres grups per establir una estructura de grups.

## 1. Comanda principal

L'objectiu de l'script és crear grups a Active Directory. Per fer-ho, utilitzo la comanda `New-ADGroup`.

Abans d'incorporar-la a l'script, la puc provar directament a la consola del servidor:

```powershell
New-ADGroup -Name "GRP_Direccio" -Path "OU=Grups,OU=MusicCloud,DC=musiccloud,DC=local" -GroupScope Global -GroupCategory Security
```

- `-Name`: indica el nom del grup que vull crear.
- `-Path`: indica la ruta de l'OU on es crearà el grup.
- `-GroupScope`: indica l'àmbit del grup, en aquest cas `Global`.
- `-GroupCategory`: indica la categoria del grup, en aquest cas `Security`.

Per afegir un grup dins d'un altre, utilitzo `Add-ADGroupMember`:

```powershell
Add-ADGroupMember -Identity "GRP_Administracio" -Members "GRP_CapAdministracio"
```

Per comprovar que s'ha creat correctament:

```powershell
Get-ADGroup -Identity "GRP_Direccio"
```

Per comprovar els membres d'un grup:

```powershell
Get-ADGroupMember -Identity "GRP_Administracio"
```