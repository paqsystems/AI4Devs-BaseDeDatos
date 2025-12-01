# Schema Prisma - Nuevo Diseño

## Descripción
Schema de Prisma actualizado que refleja el nuevo diseño de base de datos basado en DDD y el ERD proporcionado.

## Ubicación del Archivo
- **Archivo Original:** `PROMPTS/schema-prisma-nuevo.prisma`
- **Uso:** Reemplazar `backend/prisma/schema.prisma` con este contenido

## Estructura del Schema

### Agregados (Aggregates)

#### Company (Agregado Raíz)
- **Tabla:** `company`
- **Entidades Relacionadas:** Employee, Position
- **Campos Principales:** id, name, description
- **Índices:** name (único), deleted_at (soft delete)

#### InterviewFlow (Agregado Raíz)
- **Tabla:** `interview_flow`
- **Entidades Relacionadas:** InterviewStep, Position
- **Campos Principales:** id, description
- **Relaciones:** 1:N con InterviewStep, N:1 con Position

#### Position (Agregado Raíz)
- **Tabla:** `position`
- **Entidades Relacionadas:** Application
- **Campos Principales:** id, companyId, interviewFlowId, title, status, isVisible
- **Índices:** Múltiples índices para búsquedas por company, status, location, etc.

#### Application (Agregado Raíz)
- **Tabla:** `application`
- **Entidades Relacionadas:** Interview
- **Campos Principales:** id, positionId, candidateId, applicationDate, status
- **Índices:** Por position, candidate, status, fechas

### Entidades

#### Employee
- **Tabla:** `employee`
- **Pertenece a:** Company
- **Campos Principales:** id, companyId, name, email, role, isActive
- **Índices:** email (único), company+email (único), company, isActive

#### InterviewStep
- **Tabla:** `interview_step`
- **Pertenece a:** InterviewFlow
- **Campos Principales:** id, interviewFlowId, interviewTypeId, name, orderIndex
- **Índices:** Por flow, type, order único por flow

#### Interview
- **Tabla:** `interview`
- **Pertenece a:** Application
- **Campos Principales:** id, applicationId, interviewStepId, employeeId, interviewDate, result, score
- **Índices:** Por application, step, employee, fecha

### Catálogos/Value Objects

#### InterviewType
- **Tabla:** `interview_type`
- **Tipo:** Catálogo
- **Campos Principales:** id, name (único), description
- **Uso:** Define tipos de entrevista (Screening, Técnica, Cultural, Final)

#### Candidate
- **Tabla:** `candidate`
- **Mantenida del diseño anterior**
- **Campos Principales:** id, firstName, lastName, email (único), phone, address
- **Relaciones Opcionales:** Education, WorkExperience, Resume (según decisión)

## Relaciones Principales

1. **Company → Employee** (1:N, CASCADE)
2. **Company → Position** (1:N, CASCADE)
3. **InterviewFlow → InterviewStep** (1:N, CASCADE)
4. **InterviewFlow → Position** (N:1, RESTRICT)
5. **InterviewType → InterviewStep** (1:N, RESTRICT)
6. **Position → Application** (1:N, CASCADE)
7. **Candidate → Application** (1:N, CASCADE)
8. **Application → Interview** (1:N, CASCADE)
9. **InterviewStep → Interview** (1:N, RESTRICT)
10. **Employee → Interview** (1:N, RESTRICT)

## Políticas ON DELETE

- **CASCADE:** Company→Employee, Company→Position, InterviewFlow→InterviewStep, Position→Application, Candidate→Application, Application→Interview
- **RESTRICT:** InterviewFlow→Position, InterviewType→InterviewStep, InterviewStep→Interview, Employee→Interview

## Constraints

### Validaciones de Estado
- `position.status`: 'draft', 'published', 'closed', 'archived'
- `application.status`: 'pending', 'reviewing', 'shortlisted', 'rejected', 'withdrawn', 'hired'
- `interview.result`: 'pending', 'passed', 'failed', 'cancelled', 'rescheduled'

### Validaciones Numéricas
- `position.salary_min <= salary_max`
- `interview.score`: 0-100
- Salarios no negativos

### Validaciones de Fechas
- `position.application_deadline >= CURRENT_DATE`
- `interview.interview_date >= CURRENT_TIMESTAMP - 1 day`

### Validaciones de Email
- Formato regex para emails en Employee y Candidate

## Soft Delete

Todas las tablas principales incluyen campo `deleted_at` para eliminación lógica:
- Company
- Employee
- Position
- Candidate
- Application

## Auditoría

Todas las tablas principales incluyen:
- `created_at`: Timestamp de creación
- `updated_at`: Timestamp de actualización (actualizado automáticamente)

## Uso

1. Reemplazar `backend/prisma/schema.prisma` con este contenido
2. Ejecutar `npx prisma format` para formatear
3. Ejecutar `npx prisma migrate dev --name nueva_estructura` para crear migración
4. Revisar la migración generada antes de aplicarla
5. Ejecutar `npx prisma generate` para regenerar el cliente

