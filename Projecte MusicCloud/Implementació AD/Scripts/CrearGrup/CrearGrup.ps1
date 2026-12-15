param(
    [string]$fitxer = ".\Dades\grups.csv",
    [string]$ruta = "OU=MusicCloud,DC=musiccloud,DC=local",
    [string]$scope = "Global",
    [string]$categoria = "Security"
)

function Registrar-Log {
    param(
        [string]$tipus,
        [string]$missatge
    )

    $data = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

    switch ($tipus) {
        "INFO" {
            Write-Information "$data [INFO] $missatge" 6>> ".\Log\infoOU.log"
        }
        "WARN" {
            Write-Warning "$data [WARN] $missatge" 3>> ".\Log\warningOU.warn"
        }
        "ERROR" {
            Write-Error "$data [ERR] $missatge" 2>> ".\Log\errorOU.err"
        }
    }
}

function Comprovar-Ruta {
    param(
        [string]$ruta
    )

    try {
        Get-ADObject -Identity $ruta -ErrorAction Stop | Out-Null
        return $true
    }
    catch {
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
        }
        catch {
            $_.Exception.Message
        }
    }
    if (($Grup -ne $null) -and ($GrupPare -ne "")) {
        try {
            $membres = Get-ADGroupMember -Identity $GrupPare -ErrorAction Stop

            if ($membres.SamAccountName -notcontains $nom) {
                Add-ADGroupMember -Identity $GrupPare -Members $nom -ErrorAction Stop
            }
        }
        catch {
            $_.Exception.Message
        }
    }
} 

if (Test-Path $fitxer) {
    $dades = Import-Csv $fitxer
}
else {
    Write-Host "No existeix el fitxer: $fitxer"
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