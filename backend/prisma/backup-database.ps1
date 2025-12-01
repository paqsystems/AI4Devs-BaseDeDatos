# Script de Backup de Base de Datos PostgreSQL
# Fecha: 2025-11-30
# Uso: Ejecutar antes de aplicar migraciones

param(
    [string]$BackupPath = ".\backups",
    [string]$DatabaseName = $env:DB_NAME,
    [string]$DatabaseUser = $env:DB_USER,
    [string]$DatabaseHost = "localhost",
    [string]$DatabasePort = "5432"
)

# Crear directorio de backups si no existe
if (-not (Test-Path $BackupPath)) {
    New-Item -ItemType Directory -Path $BackupPath -Force
    Write-Host "Directorio de backups creado: $BackupPath" -ForegroundColor Green
}

# Generar nombre de archivo con timestamp
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$backupFileName = "backup_${DatabaseName}_${timestamp}.sql"
$backupFilePath = Join-Path $BackupPath $backupFileName

# Obtener password de variable de entorno o pedirla
$DatabasePassword = $env:DB_PASSWORD
if (-not $DatabasePassword) {
    $securePassword = Read-Host "Ingrese la contraseña de la base de datos" -AsSecureString
    $DatabasePassword = [Runtime.InteropServices.Marshal]::PtrToStringAuto(
        [Runtime.InteropServices.Marshal]::SecureStringToBSTR($securePassword)
    )
}

# Variable de entorno para PGPASSWORD
$env:PGPASSWORD = $DatabasePassword

Write-Host "Iniciando backup de la base de datos: $DatabaseName" -ForegroundColor Yellow
Write-Host "Archivo de destino: $backupFilePath" -ForegroundColor Yellow

# Ejecutar pg_dump
try {
    $pgDumpPath = "pg_dump"
    
    # Verificar si pg_dump está disponible
    $pgDumpCheck = Get-Command pg_dump -ErrorAction SilentlyContinue
    if (-not $pgDumpCheck) {
        Write-Host "ERROR: pg_dump no encontrado. Asegúrese de que PostgreSQL esté instalado y en el PATH." -ForegroundColor Red
        exit 1
    }

    # Ejecutar backup
    & pg_dump `
        -h $DatabaseHost `
        -p $DatabasePort `
        -U $DatabaseUser `
        -d $DatabaseName `
        -F c `
        -f $backupFilePath `
        -v

    if ($LASTEXITCODE -eq 0) {
        Write-Host "`nBackup completado exitosamente!" -ForegroundColor Green
        Write-Host "Archivo guardado en: $backupFilePath" -ForegroundColor Green
        
        # Mostrar tamaño del archivo
        $fileSize = (Get-Item $backupFilePath).Length / 1MB
        Write-Host "Tamaño del backup: $([math]::Round($fileSize, 2)) MB" -ForegroundColor Cyan
    } else {
        Write-Host "`nERROR: El backup falló con código de salida $LASTEXITCODE" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "`nERROR: Error al ejecutar pg_dump: $_" -ForegroundColor Red
    exit 1
} finally {
    # Limpiar variable de entorno
    Remove-Item Env:\PGPASSWORD -ErrorAction SilentlyContinue
}

Write-Host "`nPara restaurar este backup, use:" -ForegroundColor Cyan
Write-Host "pg_restore -h $DatabaseHost -p $DatabasePort -U $DatabaseUser -d $DatabaseName -c $backupFilePath" -ForegroundColor Gray



