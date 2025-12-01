# Pasos de Migración - Ejecución Manual

**Fecha:** 2025-11-30  
**Estado:** Listo para ejecutar paso a paso

---

## ✅ Pasos Completados

1. ✅ **Backup de base de datos** - Realizado con PGAdmin
2. ✅ **Schema Prisma actualizado** - `backend/prisma/schema.prisma` actualizado con nuevo diseño
3. ✅ **Archivos movidos** - PlanMigracionBD.md y migracion-completa.sql en backend/prisma

---

## 📋 Pasos Pendientes

### PASO 2: Ejecutar Script de Migración SQL

**Objetivo:** Crear todas las nuevas tablas, índices, constraints y triggers en la base de datos.

**Instrucciones:**

1. **Abrir PGAdmin** y conectarte a tu base de datos PostgreSQL

2. **Abrir Query Tool:**
   - Click derecho en tu base de datos
   - Seleccionar "Query Tool"

3. **Cargar y ejecutar el script:**
   - Abrir el archivo: `backend/prisma/migracion-completa-ejecutar.sql`
   - Copiar TODO el contenido del archivo
   - Pegar en el Query Tool de PGAdmin
   - Presionar **F5** o click en "Execute" (⚡)

4. **Verificar ejecución:**
   - Revisar la pestaña "Messages" - debe mostrar "COMMIT" al final
   - Si hay errores, revisarlos y corregirlos

5. **Verificar tablas creadas:**
   Ejecutar esta query para confirmar:
   ```sql
   SELECT table_name 
   FROM information_schema.tables 
   WHERE table_schema = 'public' 
     AND table_name IN (
       'company', 'employee', 'position', 'interview_flow', 
       'interview_step', 'interview_type', 'application', 'interview'
     )
   ORDER BY table_name;
   ```
   
   **Resultado esperado:** Debes ver las 8 tablas listadas.

6. **Verificar campo deleted_at en candidate:**
   ```sql
   SELECT column_name, data_type 
   FROM information_schema.columns 
   WHERE table_name = 'candidate' 
     AND column_name = 'deleted_at';
   ```
   
   **Resultado esperado:** Debe mostrar la columna `deleted_at` de tipo `timestamp without time zone`.

**✅ Cuando completes este paso, avisa para continuar con el siguiente.**

---

### PASO 3: Sincronizar Prisma con la Base de Datos

**Objetivo:** Crear la migración de Prisma que refleje los cambios en la base de datos.

**Instrucciones:**

1. **Abrir terminal/PowerShell** en el directorio del proyecto

2. **Navegar al directorio backend:**
   ```powershell
   cd backend
   ```

3. **Verificar que el schema.prisma está actualizado:**
   ```powershell
   # Verificar que el archivo existe y tiene el contenido correcto
   Get-Content prisma/schema.prisma | Select-String -Pattern "model Company" -Context 0,5
   ```
   
   Debe mostrar el modelo Company.

4. **Ejecutar Prisma Migrate:**
   ```powershell
   npx prisma migrate dev --name nueva_estructura_ddd
   ```
   
   **Qué hace este comando:**
   - Compara el schema.prisma con la base de datos actual
   - Genera una nueva migración
   - Aplica la migración a la base de datos
   - Regenera el cliente de Prisma

5. **Revisar la migración generada:**
   - Prisma mostrará los cambios que detectó
   - Si hay diferencias entre el schema y la BD, las mostrará
   - Revisa los mensajes antes de confirmar

6. **Si Prisma pregunta algo:**
   - Si pregunta sobre crear una nueva migración: **Sí (Y)**
   - Si pregunta sobre aplicar cambios: **Sí (Y)**

7. **Verificar que se creó la migración:**
   ```powershell
   dir prisma/migrations
   ```
   
   Debe aparecer una nueva carpeta con el nombre de la migración.

**⚠️ IMPORTANTE:** 
- Si Prisma detecta diferencias entre el schema y la BD, puede intentar modificar la BD
- Como ya ejecutamos el SQL manualmente, Prisma debería detectar que todo está sincronizado
- Si hay conflictos, revisa los mensajes de Prisma

**✅ Cuando completes este paso, avisa para continuar con el siguiente.**

---

### PASO 4: Generar Cliente de Prisma

**Objetivo:** Regenerar el cliente de Prisma con los nuevos modelos.

**Instrucciones:**

1. **En el mismo terminal (directorio backend):**
   ```powershell
   npx prisma generate
   ```

2. **Verificar que se generó correctamente:**
   - Debe mostrar mensaje de éxito
   - No debe haber errores

3. **Opcional - Verificar tipos TypeScript:**
   ```powershell
   npm run build
   ```
   
   Si hay errores de TypeScript relacionados con Prisma, pueden indicar problemas.

**✅ Cuando completes este paso, avisa para continuar con el siguiente.**

---

### PASO 5: Validar Relaciones y Constraints

**Objetivo:** Verificar que todas las relaciones, foreign keys, índices y constraints funcionan correctamente.

**Instrucciones:**

1. **Abrir PGAdmin Query Tool**

2. **Verificar Foreign Keys:**
   Ejecutar esta query:
   ```sql
   SELECT
       tc.table_name, 
       kcu.column_name, 
       ccu.table_name AS foreign_table_name,
       ccu.column_name AS foreign_column_name,
       tc.constraint_name
   FROM information_schema.table_constraints AS tc 
   JOIN information_schema.key_column_usage AS kcu
       ON tc.constraint_name = kcu.constraint_name
   JOIN information_schema.constraint_column_usage AS ccu
       ON ccu.constraint_name = tc.constraint_name
   WHERE tc.constraint_type = 'FOREIGN KEY' 
     AND tc.table_schema = 'public'
   ORDER BY tc.table_name, kcu.column_name;
   ```
   
   **Resultado esperado:** Debes ver todas las foreign keys de las nuevas tablas:
   - employee → company
   - interview_step → interview_flow, interview_type
   - position → company, interview_flow
   - application → position, candidate
   - interview → application, interview_step, employee

3. **Verificar Índices:**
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
   
   **Resultado esperado:** Debes ver múltiples índices por tabla (al menos 25+ índices en total).

4. **Verificar Constraints de Validación:**
   ```sql
   SELECT
       tc.table_name,
       tc.constraint_name,
       tc.constraint_type,
       cc.check_clause
   FROM information_schema.table_constraints tc
   LEFT JOIN information_schema.check_constraints cc
       ON tc.constraint_name = cc.constraint_name
   WHERE tc.table_schema = 'public'
     AND tc.table_name IN (
       'company', 'employee', 'position', 'interview_flow', 
       'interview_step', 'interview_type', 'application', 'interview'
     )
     AND (tc.constraint_type = 'CHECK' OR tc.constraint_type = 'UNIQUE')
   ORDER BY tc.table_name, tc.constraint_name;
   ```
   
   **Resultado esperado:** Debes ver constraints CHECK para:
   - position: status, salary, deadline
   - application: status
   - interview: result, score, date

5. **Verificar Triggers:**
   ```sql
   SELECT 
       trigger_name, 
       event_object_table, 
       action_statement,
       action_timing,
       event_manipulation
   FROM information_schema.triggers
   WHERE trigger_schema = 'public'
     AND event_object_table IN (
       'company', 'employee', 'position', 'interview_flow', 
       'application', 'interview'
     )
   ORDER BY event_object_table, trigger_name;
   ```
   
   **Resultado esperado:** Debes ver triggers `update_*_updated_at` en:
   - company
   - employee
   - position
   - interview_flow
   - application
   - interview

6. **Prueba de Integridad Referencial:**
   Ejecutar estas pruebas para verificar que las relaciones funcionan:
   
   ```sql
   -- Prueba 1: Crear una compañía
   INSERT INTO company (name, description) 
   VALUES ('Test Company', 'Compañía de prueba') 
   RETURNING id;
   -- Guarda el ID que retorna
   
   -- Prueba 2: Crear un empleado asociado a la compañía
   INSERT INTO employee (company_id, name, email, role) 
   VALUES (1, 'Test Employee', 'test@test.com', 'Developer') 
   RETURNING id;
   
   -- Prueba 3: Intentar crear empleado con company_id inválido (debe fallar)
   INSERT INTO employee (company_id, name, email) 
   VALUES (99999, 'Invalid', 'invalid@test.com');
   -- Esto DEBE generar un error de foreign key
   
   -- Limpiar datos de prueba
   DELETE FROM employee WHERE email = 'test@test.com';
   DELETE FROM company WHERE id = 1;
   ```

7. **Verificar Datos Iniciales:**
   ```sql
   SELECT * FROM interview_type ORDER BY id;
   ```
   
   **Resultado esperado:** Debes ver 4 tipos de entrevista:
   - Screening
   - Técnica
   - Cultural
   - Final

**✅ Cuando completes todas las validaciones, avisa para finalizar.**

---

## 📝 Resumen de Verificaciones

Al finalizar todos los pasos, debes tener:

- ✅ 8 tablas nuevas creadas (company, employee, position, interview_flow, interview_step, interview_type, application, interview)
- ✅ Tabla candidate modificada (campo deleted_at agregado)
- ✅ Tablas existentes intactas (education, work_experience, resume)
- ✅ 25+ índices creados
- ✅ 10+ foreign keys funcionando
- ✅ Constraints de validación activos
- ✅ Triggers de auditoría funcionando
- ✅ Migración de Prisma creada
- ✅ Cliente de Prisma regenerado

---

## 🚨 Si Algo Sale Mal

### Error en Paso 2 (SQL):
- Revisar mensajes de error en PGAdmin
- Verificar que no haya tablas duplicadas
- Si hay errores, hacer ROLLBACK y corregir

### Error en Paso 3 (Prisma Migrate):
- Revisar mensajes de Prisma
- Verificar que DATABASE_URL esté correcta en .env
- Si hay conflictos, revisar diferencias entre schema y BD

### Error en Paso 4 (Prisma Generate):
- Verificar que el schema.prisma no tenga errores de sintaxis
- Revisar que todas las relaciones estén correctamente definidas

### Error en Paso 5 (Validaciones):
- Si alguna validación falla, revisar el script SQL
- Verificar que todas las tablas se crearon correctamente

---

## 📞 Siguiente Paso

**Comienza con el PASO 2** (Ejecutar Script SQL) y avisa cuando lo completes para continuar.


