param(
    [string]$fitxer = ".\Dades\grups.csv",
    [string]$ruta = "OU=MusicCloud,DC=musiccloud,DC=local",
    [string]$scope = "Global",
    [string]$categoria = "Security"
)

function Comprovar-Ruta {
    param(
        [string]$ruta
    )

    try {
        Get-ADObject -Identity $ruta -ErrorAction Stop | Out-Null
        return $true
    }
    catch {
        Registrar-Log -tipus "ERROR" -missatge "No existeix la ruta"
        return $false
    }
}

function Crear-Grup {
    param(
        [string]$nom,
        [string]$rutaOU,
        [string]$GrupPare,
        [string]$scope,
        [string]$categoria
    )

    try {
        Get-ADObject -Identity $rutaOU -ErrorAction Stop | Out-Null
    }
    catch {
        Registrar-Log -tipus "ERROR" -missatge "No existeix la ruta '$rutaOU' per crear el grup '$nom'."
        return
    }

    try {
        $Grup = Get-ADGroup -Identity $nom -ErrorAction Stop
    }
    catch {
        $Grup = $null
    }

    if ($Grup -eq $null) {
        try {
            New-ADGroup -Name $nom -Path $rutaOU -GroupScope $scope -GroupCategory $categoria -ErrorAction Stop
            $Grup = Get-ADGroup -Identity $nom -ErrorAction Stop
            Registrar-Log -tipus "INFO" -missatge "El grup '$nom' s'ha creat correctament."
        }
        catch {
            Registrar-Log -tipus "ERROR" -missatge "No s'ha pogut crear el grup '$nom'. Detall: $($_.Exception.Message)"
            return
        }
    }
    else {
        Registrar-Log -tipus "WARN" -missatge "El grup '$nom' ja existeix."
    }

    if (($Grup -ne $null) -and ($GrupPare -ne "")) {
        try {
            $membres = Get-ADGroupMember -Identity $GrupPare -ErrorAction Stop

            if ($membres.SamAccountName -notcontains $nom) {
                Add-ADGroupMember -Identity $GrupPare -Members $nom -ErrorAction Stop
                Registrar-Log -tipus "INFO" -missatge "S'ha afegit el grup '$nom' dins del grup '$GrupPare'."
            }
            else {
                Registrar-Log -tipus "WARN" -missatge "El grup '$nom' ja forma part del grup '$GrupPare'."
            }
        }
        catch {
            Registrar-Log -tipus "ERROR" -missatge "No s'ha pogut afegir el grup '$nom' dins del grup '$GrupPare'. Detall: $($_.Exception.Message)"
        }
    }
} 

Import-Module ".\..\Modul_Registrar-Log.psm1" -Force

if (Test-Path $fitxer) {
    $dades = Import-Csv $fitxer
}
else {
    Registrar-Log -tipus "ERROR" -missatge "No existeix el fitxer: $fitxer"
    exit
}

if (Comprovar-Ruta -ruta $ruta) {
    foreach ($grup in $dades) {
        $nom = $grup.Nom
        $rutaOU = "$($grup.Ruta),$ruta"
        $GrupPare = $grup.GrupPare
        Crear-Grup -nom $nom -rutaOU $rutaOU -GrupPare $GrupPare -scope $scope -categoria $categoria
    }
}
else {
    Write-Host "No existeix la ruta: $ruta"
    exit
}