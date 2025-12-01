# Plan de Migración de Base de Datos

## Descripción
Este documento contiene el análisis completo y plan de migración para transformar la base de datos actual hacia el nuevo diseño basado en DDD (Domain-Driven Design) y el ERD proporcionado.

## Archivos Relacionados
- `PROMPTS/PlanMigracionBD.md` - Análisis detallado completo
- `PROMPTS/schema-prisma-nuevo.prisma` - Schema Prisma actualizado
- `PROMPTS/migracion-completa.sql` - Script SQL de migración
- `ERD.md` - Diagrama de entidad-relación del nuevo diseño

## Resumen Ejecutivo

### Cambios Principales
1. **Nuevas Tablas:** 8 tablas nuevas (Company, Employee, Position, InterviewFlow, InterviewStep, InterviewType, Application, Interview)
2. **Tablas Modificadas:** Candidate (agregar campo deleted_at)
3. **Tablas a Evaluar:** Education, WorkExperience, Resume (no aparecen en nuevo ERD)

### Normalización
- ✅ Todas las tablas cumplen con 1NF, 2NF, 3NF, BCNF, 4NF y 5NF
- ✅ No hay redundancias de datos
- ✅ Relaciones correctamente modeladas

### Índices Propuestos
- **Índices Únicos:** 4 (company.name, employee.email, employee.company+email, interview_type.name)
- **Índices de Búsqueda:** 25+ índices para optimizar consultas frecuentes
- **Índices Compuestos:** Para consultas complejas de seguimiento

### Integridad Referencial
- **Foreign Keys:** 10 relaciones con políticas ON DELETE apropiadas
- **Constraints:** Validaciones de datos (emails, fechas, rangos numéricos, estados)
- **Triggers:** Actualización automática de campos updated_at

## Estructura del Plan

El plan completo se encuentra en `PROMPTS/PlanMigracionBD.md` e incluye:

1. Comparación detallada de diseños
2. Análisis de normalización
3. Scripts SQL completos
4. Índices optimizados
5. Relaciones de integridad referencial
6. Consultas básicas estimadas
7. Recomendaciones adicionales

## Orden de Ejecución

1. Backup de base de datos
2. Crear tablas base (Company, InterviewType, InterviewFlow)
3. Crear tablas nivel 1 (Employee, InterviewStep)
4. Crear tablas nivel 2 (Position)
5. Crear tablas de negocio (Application, Interview)
6. Crear índices
7. Agregar constraints
8. Crear triggers
9. Migrar datos (si aplica)
10. Validar integridad
11. Pruebas de rendimiento

## Notas Importantes

- ⚠️ **Decisión Pendiente:** Determinar si mantener Education, WorkExperience, Resume
- ⚠️ **Migración de Datos:** Crear scripts de migración si hay datos existentes
- ⚠️ **Testing:** Probar todas las relaciones antes de producción
- ⚠️ **Rollback Plan:** Tener plan de reversión disponible

## Uso

Para aplicar la migración:

1. Revisar `PROMPTS/PlanMigracionBD.md` para entender todos los cambios
2. Ejecutar `PROMPTS/migracion-completa.sql` en una transacción
3. Actualizar `backend/prisma/schema.prisma` con el contenido de `PROMPTS/schema-prisma-nuevo.prisma`
4. Ejecutar `npx prisma migrate dev` para sincronizar Prisma
5. Validar que todas las relaciones funcionen correctamente

