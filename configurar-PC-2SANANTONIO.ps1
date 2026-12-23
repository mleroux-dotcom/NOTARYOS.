# Configuracion de PC-2SANANTONIO como equipo principal
# Ejecutar en PowerShell como Administrador.
# Instala: Claude (Remote Control), Chrome, Chrome Remote Desktop, Tailscale y spacedesk.
# Deja el equipo sin suspension para que siempre este disponible.

$ErrorActionPreference = "Continue"
Write-Host "=== Configurando PC-2SANANTONIO ===" -ForegroundColor Cyan

function Instalar($id, $nombre) {
    Write-Host "`n>> Instalando $nombre ..." -ForegroundColor Yellow
    winget install --id $id -e --silent --accept-package-agreements --accept-source-agreements
    if ($LASTEXITCODE -eq 0) { Write-Host "   OK: $nombre" -ForegroundColor Green }
    else { Write-Host "   Revisar: $nombre (codigo $LASTEXITCODE; puede que ya estuviera instalado)" -ForegroundColor Red }
}

# 1. Programas
Instalar "Anthropic.Claude"                "Claude (app de escritorio)"
Instalar "Google.Chrome"                   "Google Chrome"
Instalar "Google.ChromeRemoteDesktopHost"  "Chrome Remote Desktop (host)"
Instalar "Tailscale.Tailscale"             "Tailscale (red privada)"

# spacedesk: se busca por nombre porque su identificador puede variar
Write-Host "`n>> Buscando spacedesk ..." -ForegroundColor Yellow
$sd = winget search spacedesk --accept-source-agreements | Select-String -Pattern "spacedesk" | Select-Object -First 1
if ($sd) {
    winget install --name "spacedesk" --silent --accept-package-agreements --accept-source-agreements
} else {
    Write-Host "   spacedesk no esta en winget: se abrira la pagina de descarga." -ForegroundColor Red
    Start-Process "https://www.spacedesk.net/"
}

# 2. Energia: nunca suspender ni apagar pantalla con corriente
Write-Host "`n>> Ajustando energia (sin suspension) ..." -ForegroundColor Yellow
powercfg /change standby-timeout-ac 0
powercfg /change monitor-timeout-ac 0
powercfg /change hibernate-timeout-ac 0

# 3. Red: perfil privado para que el Mac pueda ver el PC en la misma Wi-Fi
Write-Host "`n>> Marcando la red Wi-Fi como privada ..." -ForegroundColor Yellow
Get-NetConnectionProfile | Where-Object { $_.NetworkCategory -eq "Public" } | ForEach-Object {
    Set-NetConnectionProfile -InterfaceIndex $_.InterfaceIndex -NetworkCategory Private
}

# 4. Abrir lo que requiere iniciar sesion (no se puede automatizar)
Write-Host "`n>> Abriendo paginas para iniciar sesion ..." -ForegroundColor Yellow
Start-Process "https://remotedesktop.google.com/access"
Start-Process "tailscale:" -ErrorAction SilentlyContinue

Write-Host "`n=== LISTO. Pasos finales (solo con el mouse) ===" -ForegroundColor Cyan
Write-Host "1. Claude: abrir la app, iniciar sesion, Settings > Claude Code > Remote Control > activar y agregar carpeta Documentos."
Write-Host "2. Chrome Remote Desktop: en la pagina abierta, 'Configurar acceso remoto', nombre PC-2SANANTONIO y PIN de 6 digitos."
Write-Host "3. Tailscale: icono junto al reloj > Log in, con la misma cuenta que usaras en el Mac."
Write-Host "4. spacedesk: abrir 'spacedesk Driver Console' y verificar que diga ON."
Write-Host "IP local de este equipo:"
Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -like "192.168.*" } | Select-Object IPAddress, InterfaceAlias
