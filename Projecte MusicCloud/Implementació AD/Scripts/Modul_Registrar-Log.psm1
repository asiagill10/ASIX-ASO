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