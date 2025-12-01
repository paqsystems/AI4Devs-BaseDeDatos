# Script de Migración SQL Completo

## Descripción
Script SQL completo para migrar la base de datos PostgreSQL del diseño actual al nuevo diseño basado en DDD.

## Ubicación del Archivo
- **Archivo Original:** `PROMPTS/migracion-completa.sql`
- **Tipo:** Script SQL ejecutable

## Estructura del Script

### 1. Creación de Tablas Base
- `company` - Entidad raíz del agregado Company
- `interview_type` - Catálogo de tipos de entrevista
- `interview_flow` - Entidad raíz del agregado InterviewFlow

### 2. Creación de Tablas con Dependencias Nivel 1
- `employee` - Depende de Company
- `interview_step` - Depende de InterviewFlow e InterviewType

### 3. Creación de Tablas con Dependencias Nivel 2
- `position` - Depende de Company e InterviewFlow

### 4. Creación de Tablas de Negocio
- `application` - Depende de Position y Candidate
- `interview` - Depende de Application, InterviewStep y Employee

### 5. Modificaciones a Tablas Existentes
- `candidate` - Agregar campo `deleted_at` y constraint de email

### 6. Índices
- **Únicos:** 4 índices únicos
- **Búsqueda:** 25+ índices para optimización
- **Compuestos:** Para consultas complejas
- **Soft Delete:** Índices parciales para excluir eliminados

### 7. Constraints Adicionales
- Validación de formatos de email
- Validación de rangos numéricos
- Validación de fechas
- Validación de estados (enums)

### 8. Triggers
- Función `update_updated_at_column()` para actualizar automáticamente `updated_at`
- Triggers aplicados a: Company, Employee, Position, Application, Interview, InterviewFlow

### 9. Datos Iniciales
- Tipos de entrevista básicos (Screening, Técnica, Cultural, Final)

## Características del Script

### Transaccional
El script está envuelto en una transacción `BEGIN` para permitir rollback en caso de errores.

### Idempotente
- Usa `CREATE TABLE IF NOT EXISTS`
- Usa `CREATE INDEX IF NOT EXISTS`
- Usa `DO $$` blocks para constraints condicionales
- Usa `ON CONFLICT DO NOTHING` para datos iniciales

### Seguro
- No elimina datos existentes
- No modifica tablas existentes de forma destructiva
- Solo agrega campos y estructuras nuevas

## Ejecución

### Opción 1: Ejecución Directa
```bash
psql -U usuario -d base_de_datos -f PROMPTS/migracion-completa.sql
```

### Opción 2: Desde psql
```sql
\i PROMPTS/migracion-completa.sql
```

### Opción 3: Con Transacción Manual
```sql
BEGIN;
\i PROMPTS/migracion-completa.sql
-- Revisar resultados
COMMIT; -- o ROLLBACK; si hay errores
```

## Verificación Post-Migración

### Verificar Tablas Creadas
```sql
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
  AND table_name IN ('company', 'employee', 'position', 'interview_flow', 
                     'interview_step', 'interview_type', 'application', 'interview')
ORDER BY table_name;
```

### Verificar Índices
```sql
SELECT indexname, tablename 
FROM pg_indexes 
WHERE schemaname = 'public' 
  AND tablename IN ('company', 'employee', 'position', 'interview_flow', 
                    'interview_step', 'interview_type', 'application', 'interview')
ORDER BY tablename, indexname;
```

### Verificar Foreign Keys
```sql
SELECT
    tc.table_name, 
    kcu.column_name, 
    ccu.table_name AS foreign_table_name,
    ccu.column_name AS foreign_column_name 
FROM information_schema.table_constraints AS tc 
JOIN information_schema.key_column_usage AS kcu
    ON tc.constraint_name = kcu.constraint_name
JOIN information_schema.constraint_column_usage AS ccu
    ON ccu.constraint_name = tc.constraint_name
WHERE tc.constraint_type = 'FOREIGN KEY' 
  AND tc.table_schema = 'public'
ORDER BY tc.table_name;
```

### Verificar Triggers
```sql
SELECT trigger_name, event_object_table, action_statement
FROM information_schema.triggers
WHERE trigger_schema = 'public'
ORDER BY event_object_table, trigger_name;
```

## Rollback

Si es necesario revertir la migración:

```sql
BEGIN;

-- Eliminar triggers
DROP TRIGGER IF EXISTS update_company_updated_at ON company;
DROP TRIGGER IF EXISTS update_employee_updated_at ON employee;
DROP TRIGGER IF EXISTS update_position_updated_at ON position;
DROP TRIGGER IF EXISTS update_application_updated_at ON application;
DROP TRIGGER IF EXISTS update_interview_updated_at ON interview;
DROP TRIGGER IF EXISTS update_interview_flow_updated_at ON interview_flow;

-- Eliminar función
DROP FUNCTION IF EXISTS update_updated_at_column();

-- Eliminar tablas (en orden inverso de dependencias)
DROP TABLE IF EXISTS interview CASCADE;
DROP TABLE IF EXISTS application CASCADE;
DROP TABLE IF EXISTS position CASCADE;
DROP TABLE IF EXISTS interview_step CASCADE;
DROP TABLE IF EXISTS employee CASCADE;
DROP TABLE IF EXISTS interview_flow CASCADE;
DROP TABLE IF EXISTS interview_type CASCADE;
DROP TABLE IF EXISTS company CASCADE;

-- Revertir cambios en candidate
ALTER TABLE candidate DROP COLUMN IF EXISTS deleted_at;
ALTER TABLE candidate DROP CONSTRAINT IF EXISTS chk_candidate_email_format;

COMMIT;
```

## Notas Importantes

1. **Backup:** Siempre hacer backup antes de ejecutar
2. **Testing:** Probar en ambiente de desarrollo primero
3. **Datos:** El script no migra datos existentes, solo crea estructura
4. **Tiempo:** La ejecución puede tardar varios minutos dependiendo del tamaño de la BD
5. **Locks:** Algunas operaciones pueden requerir locks exclusivos

## Troubleshooting

### Error: "relation already exists"
- El script usa `IF NOT EXISTS`, pero si hay conflictos, revisar tablas existentes

### Error: "constraint already exists"
- El script verifica existencia antes de crear, pero puede haber conflictos de nombres

### Error: "foreign key constraint fails"
- Verificar que las tablas base existan antes de crear dependientes
- El script crea en orden correcto, pero verificar si hay datos huérfanos

### Error: "permission denied"
- Verificar permisos del usuario de base de datos
- Necesita permisos CREATE, ALTER, INDEX

