param(
    [string]$fitxer = ".\Dades\unitats.csv",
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

function Crear-OU {
    param(
        [array]$dades,
        [string]$ruta
    )

    foreach ($ou in $dades) {
    $nom = $ou.NomOU
    $rutaOU = $ou.Ruta
    if ($rutaOU -eq "") {
        $rutaOU = $ruta
    }
    else {
        $rutaOU = "$rutaOU,$ruta"
    }

        try {
            $OU = Get-ADOrganizationalUnit -Identity "OU=$nom,$rutaOU" -ErrorAction Stop
            Registrar-Log -tipus "WARN" -missatge "L'OU '$nom' ja existeix."
        }
        catch {
            $OU = $null
        }

        if ($OU -eq $null) {
            try {
                New-ADOrganizationalUnit -Name $nom -Path $rutaOU -ErrorAction Stop
                Registrar-Log -tipus "INFO" -missatge "L'OU '$nom' s'ha creat correctament."
            }
            catch {
                $_.Exception.Message
                Registrar-Log -tipus "ERROR" -missatge "No s'ha pogut crear l'OU '$nom'."
            }
        }
    }
}

if (Test-Path $fitxer) {
    $dades = Import-Csv $fitxer
}
else {
    Registrar-Log -tipus "ERROR" -missatge "No existeix el fitxer: $fitxer"
    exit
}

if (Comprovar-Ruta -ruta $ruta) {
    Crear-OU -dades $dades -ruta $ruta
}
else {
    Registrar-Log -tipus "ERROR" -missatge "No existeix la ruta: $ruta"
    exit
}   