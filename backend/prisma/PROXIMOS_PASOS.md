# Próximos Pasos - Migración de Base de Datos

**Fecha:** 2025-11-30  
**Estado:** Listo para ejecutar migración

## ✅ Pasos Completados

1. ✅ Archivos movidos a `backend/prisma/`:
   - `PlanMigracionBD.md` - Plan completo de migración
   - `migracion-completa.sql` - Script SQL de migración

2. ✅ `schema.prisma` actualizado con nuevo diseño
   - Incluye todas las nuevas tablas (Company, Employee, Position, etc.)
   - Mantiene Education, WorkExperience, Resume
   - Todas las relaciones y constraints configuradas

3. ✅ Scripts de backup creados:
   - `backup-database.ps1` (Windows PowerShell)
   - `backup-database.sh` (Linux/Mac)

## 📋 Pasos Pendientes

### Paso 1: Hacer Backup de la Base de Datos

**Windows (PowerShell):**
```powershell
cd backend/prisma
.\backup-database.ps1
```

**Linux/Mac:**
```bash
cd backend/prisma
chmod +x backup-database.sh
./backup-database.sh
```

**O manualmente:**
```bash
pg_dump -h localhost -p 5432 -U postgres -d mydatabase -F c -f backup_$(date +%Y%m%d_%H%M%S).sql
```

### Paso 2: Ejecutar Script de Migración SQL

**Opción A: Desde psql (Recomendado)**
```bash
cd backend/prisma
psql -h localhost -p 5432 -U postgres -d mydatabase -f migracion-completa.sql
```

**Opción B: Desde línea de comandos con transacción**
```bash
cd backend/prisma
psql -h localhost -p 5432 -U postgres -d mydatabase << EOF
BEGIN;
\i migracion-completa.sql
-- Revisar resultados antes de hacer COMMIT
COMMIT;
EOF
```

**⚠️ IMPORTANTE:** 
- Revisar el script antes de ejecutar
- El script está envuelto en `BEGIN;` - necesitarás hacer `COMMIT;` manualmente si todo está bien
- Si hay errores, ejecutar `ROLLBACK;`

### Paso 3: Sincronizar Prisma

```bash
cd backend
npx prisma migrate dev --name nueva_estructura_ddd
```

Esto creará una nueva migración de Prisma basada en el schema actualizado.

**Nota:** Si Prisma detecta diferencias entre el schema y la base de datos, puede generar una migración adicional. Revisar la migración generada antes de aplicarla.

### Paso 4: Generar Cliente Prisma

```bash
cd backend
npx prisma generate
```

Esto regenerará el cliente de Prisma con los nuevos modelos.

### Paso 5: Validar Relaciones y Constraints

**Verificar tablas creadas:**
```sql
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
  AND table_name IN (
    'company', 'employee', 'position', 'interview_flow', 
    'interview_step', 'interview_type', 'application', 'interview',
    'candidate', 'education', 'work_experience', 'resume'
  )
ORDER BY table_name;
```

**Verificar foreign keys:**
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

**Verificar índices:**
```sql
SELECT indexname, tablename 
FROM pg_indexes 
WHERE schemaname = 'public' 
  AND tablename IN (
    'company', 'employee', 'position', 'interview_flow', 
    'interview_step', 'interview_type', 'application', 'interview'
  )
ORDER BY tablename, indexname;
```

**Verificar triggers:**
```sql
SELECT trigger_name, event_object_table, action_statement
FROM information_schema.triggers
WHERE trigger_schema = 'public'
ORDER BY event_object_table, trigger_name;
```

### Paso 6: Pruebas Básicas

**Insertar datos de prueba:**
```sql
-- Crear compañía
INSERT INTO company (name, description) 
VALUES ('Tech Corp', 'Empresa de tecnología') 
RETURNING id;

-- Crear tipo de entrevista
INSERT INTO interview_type (name, description) 
VALUES ('Screening', 'Entrevista inicial') 
RETURNING id;

-- Crear flujo de entrevista
INSERT INTO interview_flow (description) 
VALUES ('Proceso estándar de selección') 
RETURNING id;

-- Crear empleado
INSERT INTO employee (company_id, name, email, role) 
VALUES (1, 'Juan Pérez', 'juan@techcorp.com', 'Recruiter') 
RETURNING id;

-- Crear posición
INSERT INTO position (
    company_id, interview_flow_id, title, status, is_visible
) VALUES (
    1, 1, 'Desarrollador Full Stack', 'published', true
) RETURNING id;

-- Verificar relaciones
SELECT * FROM company;
SELECT * FROM employee WHERE company_id = 1;
SELECT * FROM position WHERE company_id = 1;
```

## 🔍 Verificación Post-Migración

### Checklist de Validación

- [ ] Todas las tablas creadas correctamente
- [ ] Todas las foreign keys funcionando
- [ ] Todos los índices creados
- [ ] Triggers de auditoría funcionando
- [ ] Constraints de validación activos
- [ ] Datos existentes (Candidate, Education, etc.) intactos
- [ ] Prisma cliente generado correctamente
- [ ] Aplicación puede conectarse a la base de datos

## 🚨 Rollback (Si es necesario)

Si necesitas revertir la migración:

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

O restaurar desde backup:
```bash
pg_restore -h localhost -p 5432 -U postgres -d mydatabase -c backup_YYYYMMDD_HHMMSS.sql
```

## 📝 Notas Importantes

1. **Backup primero:** Siempre hacer backup antes de migrar
2. **Ambiente de desarrollo:** Probar primero en desarrollo
3. **Revisar migraciones:** Revisar las migraciones generadas por Prisma
4. **Datos existentes:** Las tablas Education, WorkExperience, Resume se mantienen intactas
5. **Compatibilidad:** El nuevo schema es compatible con el código existente de Candidate

## 📚 Documentación Adicional

- `PlanMigracionBD.md` - Análisis completo de la migración
- `migracion-completa.sql` - Script SQL completo
- `.cursor/Docs/PlanMigracionBD.md` - Documentación del plan
- `.cursor/Docs/schema-prisma-nuevo.md` - Documentación del schema
- `.cursor/Docs/migracion-completa.md` - Guía del script SQL



