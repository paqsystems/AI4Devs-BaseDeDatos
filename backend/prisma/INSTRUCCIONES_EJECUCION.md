# Instrucciones para Ejecutar la Migración en PGAdmin

## Paso 2: Ejecutar Script de Migración SQL

### Opción 1: Usar el Script Listo para Ejecutar (Recomendado)

1. **Abrir PGAdmin** y conectarte a tu base de datos

2. **Abrir Query Tool:**
   - Click derecho en tu base de datos
   - Seleccionar "Query Tool"

3. **Cargar el script:**
   - Archivo: `backend/prisma/migracion-completa-ejecutar.sql`
   - Este archivo ya incluye el `COMMIT;` al final

4. **Ejecutar el script:**
   - Presionar F5 o click en el botón "Execute"
   - El script se ejecutará en una transacción completa

5. **Verificar resultados:**
   - Revisar la pestaña "Messages" para ver si hubo errores
   - Si todo está bien, verás "COMMIT" al final

### Opción 2: Usar el Script Original con COMMIT Manual

Si prefieres usar `migracion-completa.sql`:

1. **Abrir el archivo** `backend/prisma/migracion-completa.sql` en PGAdmin

2. **Al final del script, agregar:**
   ```sql
   COMMIT;
   ```

3. **Ejecutar el script completo**

### Verificación Post-Ejecución

Después de ejecutar el script, verifica que todo se creó correctamente:

```sql
-- Verificar tablas creadas
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
  AND table_name IN (
    'company', 'employee', 'position', 'interview_flow', 
    'interview_step', 'interview_type', 'application', 'interview'
  )
ORDER BY table_name;

-- Verificar que candidate tiene el campo deleted_at
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'candidate' 
  AND column_name = 'deleted_at';

-- Verificar índices creados
SELECT indexname, tablename 
FROM pg_indexes 
WHERE schemaname = 'public' 
  AND tablename IN ('company', 'employee', 'position', 'interview_flow', 
                    'interview_step', 'interview_type', 'application', 'interview')
ORDER BY tablename, indexname;
```

### Si Hay Errores

Si encuentras errores durante la ejecución:

1. **No hacer COMMIT** (si usaste el script original)
2. **Ejecutar ROLLBACK:**
   ```sql
   ROLLBACK;
   ```
3. Revisar los mensajes de error
4. Corregir el problema
5. Ejecutar nuevamente

### Tablas que se Crearán

- ✅ `company` - Nueva tabla
- ✅ `employee` - Nueva tabla
- ✅ `interview_type` - Nueva tabla
- ✅ `interview_flow` - Nueva tabla
- ✅ `interview_step` - Nueva tabla
- ✅ `position` - Nueva tabla
- ✅ `application` - Nueva tabla
- ✅ `interview` - Nueva tabla
- ✅ `candidate` - Se modifica (agrega `deleted_at`)

### Tablas que se Mantienen (No se Modifican)

- ✅ `education` - Sin cambios
- ✅ `work_experience` - Sin cambios
- ✅ `resume` - Sin cambios

---

**Una vez completada la ejecución exitosa, avisa para continuar con el siguiente paso.**



