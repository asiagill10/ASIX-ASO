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
        [string]$nomGrup,
        [string]$ruta,
        [string]$scope,
        [string]$categoria
    )

    try {
        $Grup = Get-ADGroup -Identity $nomGrup -ErrorAction Stop
    }
    catch {
        $Grup = $null
    }

    if ($Grup -eq $null) {
        try {
            New-ADGroup -Name $nomGrup -Path $ruta -GroupScope $scope -GroupCategory $categoria -ErrorAction Stop | Out-Null
        }
        catch {
            continue
        }
    }
}

if (Comprovar-Ruta -ruta $ruta) {
    Crear-Grup -nomGrup $nomGrup -ruta $ruta -scope $scope -categoria $categoria
}
else {
    exit
}