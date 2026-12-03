param(
    [string[]]$nomOU = (Import-Csv ".\Dades\unitats.csv").nomOU,

    [string]$ruta = "DC=musiccloud,DC=local"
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

function Crear-OU {
    param(
        [string[]]$nomOU,
        [string]$ruta
    )

    foreach ($nom in $nomOU) {

        try {
            $OU = Get-ADOrganizationalUnit -Identity "OU=$nom,$ruta" -ErrorAction Stop
            $data = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
            Write-Warning "$data [WARN] L'OU '$nom' ja existeix." 3>> ".\Log\warningOU.warn"
        }
        catch {
            $OU = $null
        }

        if ($OU -eq $null) {
            try {
                New-ADOrganizationalUnit -Name $nom -Path $ruta -ErrorAction Stop
                Write-Host "L'OU '$nom' s'ha creat correctament."
            }
            catch {
                Write-Host "No s'ha pogut crear l'OU '$nom'."
                Write-Host $_.Exception.Message
            }
        }
    }
}

if (Comprovar-Ruta -ruta $ruta) {
    Crear-OU -nomOU $nomOU -ruta $ruta
}
else {
    Write-Host "No existeix la ruta: $ruta"
    Write-Error "$ruta [ERR] No existeix la ruta" 2>> ".\Log\errorOU.err"
    exit
}