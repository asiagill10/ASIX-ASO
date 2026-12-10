# Procediment per crear l'script `CrearOU.ps1`

En aquest document explico els passos que he seguit per construir l'script `CrearOU.ps1`, que crea les unitats organitzatives (OU) de MusicCloud a partir d'un fitxer CSV.

## 1. Comanda principal

L'objectiu de l'script és crear unitats organitzatives a Active Directory. Per fer-ho, utilitzo la comanda `New-ADOrganizationalUnit`.

Abans d'incorporar-la a l'script, la puc provar directament a la consola del servidor:

```powershell
New-ADOrganizationalUnit -Name "Usuaris" -Path "OU=MusicCloud,DC=musiccloud,DC=local"
```

- `-Name`: indica el nom de l'OU que vull crear.
- `-Path`: indica la ruta on es crearà l'OU.

Per comprovar que s'ha creat correctament:

```powershell
Get-ADOrganizationalUnit -Identity "OU=Usuaris,OU=MusicCloud,DC=musiccloud,DC=local"
```

## 2. Parts variables i parts fixes

Un cop identificada la comanda principal, distingeixo les parts que canvien i les que es mantenen igual:

| Part de la comanda | Tipus | Motiu |
|---|---|---|
| `New-ADOrganizationalUnit` | Fixa | Sempre utilitzo la mateixa comanda per crear OUs. |
| `-Name` | Variable | Cada OU té un nom diferent. |
| `-Path` | Variable | Cada OU pot tenir una ubicació diferent dins del domini. |

Les parts variables es llegeixen des d'un fitxer CSV, de manera que puc afegir o modificar OUs sense haver de canviar el codi.
