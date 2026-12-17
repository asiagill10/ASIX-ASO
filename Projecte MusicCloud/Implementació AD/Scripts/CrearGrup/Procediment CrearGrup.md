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

## 2. Parts variables i parts fixes

Un cop identificades les comandes principals, distingeixo les parts que canvien i les que es mantenen igual:

| Part de la comanda  | Tipus    | Motiu                                                              |
| ------------------- | -------- | ------------------------------------------------------------------ |
| `New-ADGroup`       | Fixa     | Sempre utilitzo la mateixa comanda per crear grups.                |
| `-Name`             | Variable | Cada grup té un nom diferent.                                      |
| `-Path`             | Variable | Cada grup pot tenir una ubicació diferent dins d'Active Directory. |
| `-GroupScope`       | Variable | Permet indicar l'àmbit del grup.                                   |
| `-GroupCategory`    | Variable | Permet indicar la categoria del grup.                              |
| `Add-ADGroupMember` | Fixa     | Utilitzo aquesta comanda per afegir grups dins d'altres grups.     |

Les parts variables es llegeixen des d'un fitxer CSV o es defineixen mitjançant els paràmetres de l'script. Això permet afegir o modificar grups sense haver de canviar el codi.

## 3. Fitxer de dades d'entrada

Creo el fitxer `grups.csv` amb tres columnes:

- `Nom`: conté el nom del grup que vull crear.
- `Ruta`: indica dins de quina OU s'ha de crear el grup.
- `GrupPare`: indica el grup dins del qual s'ha d'afegir el grup creat. Si queda buit, no s'afegeix a cap altre grup.

Conté les següents dades:

```csv
Nom,Ruta,GrupPare
GRP_Direccio,OU=Grups,
GRP_Administracio,OU=Grups,
GRP_SuportTecnic,OU=Grups,
GRP_ProduccioMusical,OU=Grups,
GRP_Informatica,OU=Grups,
GRP_Administradors,OU=Grups,
GRP_CapAdministracio,OU=Grups,GRP_Administracio
GRP_CapSuportTecnic,OU=Grups,GRP_SuportTecnic
GRP_CapProdMusical,OU=Grups,GRP_ProduccioMusical
GRP_CapInformatica,OU=Grups,GRP_Informatica
```

L'script importa aquestes dades amb `Import-Csv` i utilitza la ruta del paràmetre `-ruta` com a base. Per defecte, aquesta ruta és:

```text
OU=MusicCloud,DC=musiccloud,DC=local
```

Per tant, la ruta final de creació dels grups és:

```text
OU=Grups,OU=MusicCloud,DC=musiccloud,DC=local
```

Els paràmetres de l'script són:

| Paràmetre    | Valor per defecte                      | Funció                            |
| ------------ | -------------------------------------- | --------------------------------- |
| `-fitxer`    | `.\Dades\grups.csv`                    | Indica el fitxer CSV d'entrada.   |
| `-ruta`      | `OU=MusicCloud,DC=musiccloud,DC=local` | Indica la ruta base del domini.   |
| `-scope`     | `Global`                               | Defineix l'àmbit dels grups.      |
| `-categoria` | `Security`                             | Defineix la categoria dels grups. |


## 4. Situacions no normals

A part del cas en què tot funciona correctament, he previst diferents situacions que poden provocar errors:

| Situació                            | Exemple                                                                   |
| ----------------------------------- | ------------------------------------------------------------------------- |
| El fitxer CSV no existeix           | El nom del fitxer està mal escrit o no es troba a la carpeta indicada.    |
| La ruta principal no és vàlida      | La ruta indicada amb `-ruta` no existeix.                                 |
| La ruta d'una OU no és vàlida       | La columna `Ruta` indica una OU que no existeix.                          |
| El grup ja existeix                 | L'script s'executa per segona vegada amb les mateixes dades.              |
| No es pot crear un grup             | Es produeix un error durant l'execució de `New-ADGroup`.                  |
| El grup pare no existeix            | El valor de `GrupPare` indica un grup que no es troba a Active Directory. |
| El grup ja forma part del grup pare | L'script s'executa més d'una vegada i la relació entre grups ja existeix. |

## 5. Què fa l'script en cada situació

He decidit com ha de reaccionar l'script davant de cadascun d'aquests casos:

| Situació                            | Comportament de l'script                                 |
| ----------------------------------- | -------------------------------------------------------- |
| El fitxer CSV no existeix           | Registra l'error i cancel·la l'execució.                 |
| La ruta principal no és vàlida      | Registra l'error i cancel·la l'execució.                 |
| La ruta d'una OU no és vàlida       | Registra l'error i continua amb el grup següent.         |
| El grup ja existeix                 | Registra un avís, no el torna a crear i continua.        |
| No es pot crear un grup             | Registra l'error i continua amb el grup següent.         |
| El grup pare no existeix            | Registra l'error en intentar consultar els seus membres. |
| El grup ja forma part del grup pare | Registra un avís i no torna a afegir-lo.                 |

Per registrar els missatges, utilitzo la funció `Registrar-Log`, definida en el mòdul `Modul_Registrar-Log.psm1`, que classifica els esdeveniments en tres nivells:

| Nivell | Fitxer         | Ús                                                                 |
| ------ | -------------- | ------------------------------------------------------------------ |
| INFO   | `info.log`     | Quan un grup s'ha creat correctament o s'ha afegit a un grup pare. |
| WARN   | `warning.warn` | Quan un grup ja existeix o ja forma part del grup pare.            |
| ERROR  | `error.err`    | Quan es produeix un error.                                         |

Cada missatge inclou la data i l'hora.

## 6. Comprovacions i proves

Per executar l'script des de la carpeta on es troba:

```powershell
.\CrearGrup.ps1
```

També puc modificar els paràmetres en executar-lo.

**Prova 1. Creació dels grups**

Executo l'script amb el fitxer CSV original:

```powershell
.\CrearGrup.ps1
```

Resultat obtingut: els grups s'han creat correctament i s'han registrat els missatges `INFO`. També s'han afegit els grups fills als seus grups pares.

**Prova 2. Grups que ja existeixen**

Torno a executar l'script:

```powershell
.\CrearGrup.ps1
```

Resultat obtingut: l'script detecta que els grups ja existeixen i registra un `WARN`. També detecta que les relacions entre grups ja estan creades i no les duplica.

**Prova 3. Fitxer CSV inexistent**

```powershell
.\CrearGrup.ps1 -fitxer ".\Dades\fitxer_inexistent.csv"
```

Resultat obtingut: registra un error indicant que no existeix el fitxer i cancel·la l'execució.

**Prova 4. Ruta principal incorrecta**

```powershell
.\CrearGrup.ps1 -ruta "OU=NoExisteix,OU=MusicCloud,DC=musiccloud,DC=local"
```

Resultat obtingut: registra un error indicant que la ruta no existeix i cancel·la l'execució.

**Comprovar els fitxers de registre**

```powershell
Get-Content .\Log\info.log
Get-Content .\Log\warning.warn
Get-Content .\Log\error.err
```

Aquestes ordres permeten consultar els missatges registrats durant l'execució de l'script.

## Conclusió: 
L'script permet crear els grups de MusicCloud a partir d'un fitxer CSV, establir relacions entre grups i comprovar si ja existeixen. També gestiona diferents situacions d'error i registra les operacions en fitxers de log separats.