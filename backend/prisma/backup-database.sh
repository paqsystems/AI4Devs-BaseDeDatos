#!/bin/bash
# Script de Backup de Base de Datos PostgreSQL
# Fecha: 2025-11-30
# Uso: Ejecutar antes de aplicar migraciones

# Configuración por defecto (puede sobrescribirse con variables de entorno)
BACKUP_PATH="./backups"
DATABASE_NAME="${DB_NAME:-mydatabase}"
DATABASE_USER="${DB_USER:-postgres}"
DATABASE_HOST="${DB_HOST:-localhost}"
DATABASE_PORT="${DB_PORT:-5432}"

# Crear directorio de backups si no existe
mkdir -p "$BACKUP_PATH"

# Generar nombre de archivo con timestamp
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE_NAME="backup_${DATABASE_NAME}_${TIMESTAMP}.sql"
BACKUP_FILE_PATH="${BACKUP_PATH}/${BACKUP_FILE_NAME}"

echo "Iniciando backup de la base de datos: $DATABASE_NAME"
echo "Archivo de destino: $BACKUP_FILE_PATH"

# Ejecutar pg_dump
if pg_dump -h "$DATABASE_HOST" \
           -p "$DATABASE_PORT" \
           -U "$DATABASE_USER" \
           -d "$DATABASE_NAME" \
           -F c \
           -f "$BACKUP_FILE_PATH" \
           -v; then
    echo ""
    echo "Backup completado exitosamente!"
    echo "Archivo guardado en: $BACKUP_FILE_PATH"
    
    # Mostrar tamaño del archivo
    FILE_SIZE=$(du -h "$BACKUP_FILE_PATH" | cut -f1)
    echo "Tamaño del backup: $FILE_SIZE"
else
    echo ""
    echo "ERROR: El backup falló"
    exit 1
fi

echo ""
echo "Para restaurar este backup, use:"
echo "pg_restore -h $DATABASE_HOST -p $DATABASE_PORT -U $DATABASE_USER -d $DATABASE_NAME -c $BACKUP_FILE_PATH"



