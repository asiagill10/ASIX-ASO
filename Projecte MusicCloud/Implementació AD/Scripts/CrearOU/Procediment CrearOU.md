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

## 3. Fitxer de dades d'entrada

Creo el fitxer `unitats.csv` amb dues columnes:

- `NomOU`: conté el nom de l'OU que vull crear.
- `Ruta`: indica dins de quina OU s'ha de crear.

Conté les següents dades:

```csv
NomOU,Ruta
MusicCloud,
Usuaris,OU=MusicCloud
Direccio,"OU=Usuaris,OU=MusicCloud"
Administracio,"OU=Usuaris,OU=MusicCloud"
Suport_Tecnic,"OU=Usuaris,OU=MusicCloud"
Produccio_Musical,"OU=Usuaris,OU=MusicCloud"
Informatica,"OU=Usuaris,OU=MusicCloud"
Externs,"OU=Usuaris,OU=MusicCloud"
Grups,OU=MusicCloud
Departaments,"OU=Grups,OU=MusicCloud"
Projectes,"OU=Grups,OU=MusicCloud"
Funcions,"OU=Grups,OU=MusicCloud"
Equips,OU=MusicCloud
Sobretaula,"OU=Equips,OU=MusicCloud"
Portatils,"OU=Equips,OU=MusicCloud"
Servidors,"OU=Equips,OU=MusicCloud"
Impressores,"OU=Equips,OU=MusicCloud"
Mobils,"OU=Equips,OU=MusicCloud"
Xarxa,OU=MusicCloud
SAIS,"OU=Xarxa,OU=MusicCloud"
NAS,"OU=Xarxa,OU=MusicCloud"
Firewalls,"OU=Xarxa,OU=MusicCloud"
Routers,"OU=Xarxa,OU=MusicCloud"
Switchs,"OU=Xarxa,OU=MusicCloud"
Software,OU=MusicCloud
Llicencies,"OU=Software,OU=MusicCloud"
Comptes_Servei,OU=MusicCloud
Aplicacions,"OU=Comptes_Servei,OU=MusicCloud"
Copies_Seguretat,"OU=Comptes_Servei,OU=MusicCloud"
```

L'script importa aquestes dades amb `Import-Csv` i utilitza la ruta del paràmetre `-ruta` com a base del domini.

## 4. Situacions no normals

A part del cas en què tot funciona correctament, he previst diferents situacions que poden provocar errors:

| Situació | Exemple |
|---|---|
| El fitxer CSV no existeix | El nom del fitxer està mal escrit o no es troba a la carpeta indicada. |
| La ruta principal no és vàlida | El domini o la ruta indicada amb `-ruta` no existeix. |
| La ruta d'una OU no és vàlida | La columna `Ruta` indica una OU que no existeix. |
| L'OU ja existeix | L'script s'executa per segona vegada amb les mateixes dades. |
| No es pot crear una OU | Es produeix un error durant l'execució de `New-ADOrganizationalUnit`. |

## 5. Què fa l'script en cada situació

He decidit com ha de reaccionar l'script davant de cadascun d'aquests casos:

| Situació | Comportament de l'script |
|---|---|
| El fitxer CSV no existeix | Registra l'error i cancel·la l'execució. |
| La ruta principal no és vàlida | Registra l'error i cancel·la l'execució. |
| La ruta d'una OU no és vàlida | Registra l'error i continua amb la següent OU. |
| L'OU ja existeix | Registra un avís, no la torna a crear i continua. |
| No es pot crear una OU | Registra l'error i continua amb la següent OU. |

Per registrar els missatges, he creat la funció `Registrar-Log`, que classifica els esdeveniments en tres nivells:

| Nivell | Fitxer | Ús |
|---|---|---|
| INFO | `infoOU.log` | Quan una OU s'ha creat correctament. |
| WARN | `warningOU.warn` | Quan una OU ja existeix. |
| ERROR | `errorOU.err` | Quan es produeix un error. |

Cada missatge inclou la data i l'hora.

## 6. Comprovacions i proves

Per executar l'script des de la carpeta on es troba:

```powershell
.\CrearOU.ps1
```

També puc modificar els paràmetres en executar-lo.

**Prova 1. Fitxer CSV inexistent**

```powershell
.\CrearOU.ps1 -fitxer ".\Dades\fitxer_inexistent.csv"
```

Resultat esperat: registrar l'error i cancel·lar l'execució.

**Prova 2. Ruta principal incorrecta**

```powershell
.\CrearOU.ps1 -ruta "DC=hola,DC=adeu"
```

Resultat esperat: registrar l'error i no iniciar la creació de les OUs.

**Prova 3. OU que ja existeix**

Torno a executar l'script després d'haver creat les OUs correctament:

```powershell
.\CrearOU.ps1
```

Resultat esperat: detectar les OUs existents, registrar un avís i no duplicar-les.

**Comprovar els fitxers de registre**

```powershell
Get-Content .\Log\infoOU.log
Get-Content .\Log\warningOU.warn
Get-Content .\Log\errorOU.err
```

Aquests resultats s'han de completar després d'executar les proves al servidor.

**Conclusió:** l'script permet crear les OUs de MusicCloud a partir d'un fitxer CSV, comprovar si ja existeixen i gestionar diferents situacions d'error. A més, registra les operacions en fitxers de log separats.