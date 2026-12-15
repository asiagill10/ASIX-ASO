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
        [string]$GrupPare
        )

    try {
        Get-ADObject -Identity $rutaOU -ErrorAction Stop | Out-Null
    }
    catch {
        return
    }
}   

if (Test-Path $fitxer) {
    $dades = Import-Csv $fitxer
}
else {
    Write-Host "No existeix el fitxer: $fitxer"
    exit
}