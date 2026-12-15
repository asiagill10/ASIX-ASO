param(
    [string]$fitxer = ".\Dades\grups.csv",
    [string]$ruta = "DC=musiccloud,DC=local",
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

Get-ADGroup -SearchBase "OU=Grups,DC=musiccloud,DC=local" -Filter * | Format-Table Name, GroupScope, GroupCategory, DistinguishedName

Get-ADOrganizationalUnit -Identity "OU=Grups,OU=MusicCloud,DC=musiccloud,DC=local"