# Plan de Migración de Base de Datos
## Análisis y Diseño DDD - Sistema de Gestión de Talento

**Fecha de Análisis:** 2025-11-30  
**Arquitecto:** Sistema de Análisis DDD  
**Base de Datos:** PostgreSQL

---

## 1. COMPARACIÓN DE DISEÑOS

### 1.1 Diseño Actual (schema.prisma)

**Tablas Existentes:**
- `Candidate` (id, firstName, lastName, email, phone, address)
- `Education` (id, institution, title, startDate, endDate, candidateId)
- `WorkExperience` (id, company, position, description, startDate, endDate, candidateId)
- `Resume` (id, filePath, fileType, uploadDate, candidateId)

**Relaciones Actuales:**
- Candidate → Education (1:N)
- Candidate → WorkExperience (1:N)
- Candidate → Resume (1:N)

### 1.2 Nuevo Diseño (ERD.md)

**Tablas Requeridas:**
- `COMPANY` (id, name)
- `EMPLOYEE` (id, company_id, name, email, role, is_active)
- `POSITION` (id, company_id, interview_flow_id, title, description, status, is_visible, location, job_description, requirements, responsibilities, salary_min, salary_max, employment_type, benefits, company_description, application_deadline, contact_info)
- `INTERVIEW_FLOW` (id, description)
- `INTERVIEW_STEP` (id, interview_flow_id, interview_type_id, name, order_index)
- `INTERVIEW_TYPE` (id, name, description)
- `CANDIDATE` (id, firstName, lastName, email, phone, address)
- `APPLICATION` (id, position_id, candidate_id, application_date, status, notes)
- `INTERVIEW` (id, application_id, interview_step_id, employee_id, interview_date, result, score, notes)

**Relaciones del Nuevo Diseño:**
- COMPANY → EMPLOYEE (1:N)
- COMPANY → POSITION (1:N)
- POSITION → INTERVIEW_FLOW (N:1)
- INTERVIEW_FLOW → INTERVIEW_STEP (1:N)
- INTERVIEW_STEP → INTERVIEW_TYPE (N:1)
- POSITION → APPLICATION (1:N)
- CANDIDATE → APPLICATION (1:N)
- APPLICATION → INTERVIEW (1:N)
- INTERVIEW_STEP → INTERVIEW (1:N)
- EMPLOYEE → INTERVIEW (1:N)

---

## 2. ANÁLISIS DE CAMBIOS REQUERIDOS

### 2.1 Tablas a Crear (Nuevas)

1. **COMPANY**
   - Tabla completamente nueva
   - Entidad raíz del agregado Company

2. **EMPLOYEE**
   - Tabla completamente nueva
   - Entidad del agregado Company

3. **POSITION**
   - Tabla completamente nueva
   - Entidad raíz del agregado Position

4. **INTERVIEW_FLOW**
   - Tabla completamente nueva
   - Entidad raíz del agregado InterviewFlow

5. **INTERVIEW_STEP**
   - Tabla completamente nueva
   - Entidad del agregado InterviewFlow

6. **INTERVIEW_TYPE**
   - Tabla completamente nueva
   - Entidad de valor/catálogo

7. **APPLICATION**
   - Tabla completamente nueva
   - Entidad raíz del agregado Application

8. **INTERVIEW**
   - Tabla completamente nueva
   - Entidad del agregado Application

### 2.2 Tablas a Modificar

1. **CANDIDATE**
   - ✅ Mantener estructura actual (firstName, lastName, email, phone, address)
   - ⚠️ **DECISIÓN REQUERIDA:** ¿Mantener Education, WorkExperience, Resume?
     - **Opción A:** Mantenerlas como tablas relacionadas (diseño actual)
     - **Opción B:** Eliminarlas si no están en el nuevo ERD
   - **Recomendación:** Mantenerlas temporalmente y migrar datos si es necesario

### 2.3 Tablas a Eliminar (Pendiente de Confirmación)

- `Education` - No aparece en nuevo ERD
- `WorkExperience` - No aparece en nuevo ERD
- `Resume` - No aparece en nuevo ERD

**⚠️ IMPORTANTE:** Antes de eliminar, verificar si hay datos históricos que preservar.

---

## 3. NORMALIZACIÓN DE BASE DE DATOS

### 3.1 Verificación de Formas Normales

#### Primera Forma Normal (1NF) ✅
- Todas las tablas tienen claves primarias
- Todos los atributos son atómicos
- No hay grupos repetitivos

#### Segunda Forma Normal (2NF) ✅
- Todas las tablas están en 1NF
- Todos los atributos no clave dependen completamente de la clave primaria
- Las tablas de relación (INTERVIEW_STEP, APPLICATION, INTERVIEW) cumplen 2NF

#### Tercera Forma Normal (3NF) ✅
- Todas las tablas están en 2NF
- No hay dependencias transitivas
- **Mejora Propuesta:** 
  - `INTERVIEW_TYPE` ya está normalizado (evita redundancia en INTERVIEW_STEP)
  - `INTERVIEW_FLOW` está normalizado (evita redundancia en POSITION)

#### Forma Normal de Boyce-Codd (BCNF) ✅
- Todas las dependencias funcionales tienen como determinante una superclave
- Diseño cumple BCNF

#### Cuarta Forma Normal (4NF) ✅
- No hay dependencias multivaluadas problemáticas
- Las relaciones N:M están correctamente modeladas

#### Quinta Forma Normal (5NF) ✅
- No hay dependencias de unión no triviales
- Diseño cumple 5NF

### 3.2 Mejoras de Normalización Propuestas

**POSITION - Análisis de Campos:**
- `description` y `job_description` podrían ser redundantes
- **Recomendación:** Unificar en `job_description` y eliminar `description` si es redundante
- `company_description` debería estar en COMPANY, no en POSITION
- **Recomendación:** Mover `company_description` a COMPANY o crear relación con COMPANY

**CANDIDATE:**
- Campos están normalizados correctamente
- Si se mantienen Education/WorkExperience/Resume, están correctamente normalizados

---

## 4. PLAN DE MIGRACIÓN DETALLADO

### Fase 1: Creación de Tablas Base (Sin Dependencias)

```sql
-- 1. COMPANY (Entidad Raíz)
CREATE TABLE company (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. INTERVIEW_TYPE (Catálogo)
CREATE TABLE interview_type (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. INTERVIEW_FLOW (Entidad Raíz)
CREATE TABLE interview_flow (
    id SERIAL PRIMARY KEY,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### Fase 2: Creación de Tablas con Dependencias Simples

```sql
-- 4. EMPLOYEE (Depende de COMPANY)
CREATE TABLE employee (
    id SERIAL PRIMARY KEY,
    company_id INTEGER NOT NULL,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL,
    role VARCHAR(100),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_employee_company 
        FOREIGN KEY (company_id) 
        REFERENCES company(id) 
        ON DELETE CASCADE
);

-- 5. INTERVIEW_STEP (Depende de INTERVIEW_FLOW e INTERVIEW_TYPE)
CREATE TABLE interview_step (
    id SERIAL PRIMARY KEY,
    interview_flow_id INTEGER NOT NULL,
    interview_type_id INTEGER NOT NULL,
    name VARCHAR(255) NOT NULL,
    order_index INTEGER NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_interview_step_flow 
        FOREIGN KEY (interview_flow_id) 
        REFERENCES interview_flow(id) 
        ON DELETE CASCADE,
    CONSTRAINT fk_interview_step_type 
        FOREIGN KEY (interview_type_id) 
        REFERENCES interview_type(id) 
        ON DELETE RESTRICT,
    CONSTRAINT uq_interview_step_order 
        UNIQUE (interview_flow_id, order_index)
);
```

### Fase 3: Creación de Tablas de Negocio Principal

```sql
-- 6. POSITION (Depende de COMPANY e INTERVIEW_FLOW)
CREATE TABLE position (
    id SERIAL PRIMARY KEY,
    company_id INTEGER NOT NULL,
    interview_flow_id INTEGER NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    status VARCHAR(50) NOT NULL DEFAULT 'draft',
    is_visible BOOLEAN DEFAULT FALSE,
    location VARCHAR(255),
    job_description TEXT,
    requirements TEXT,
    responsibilities TEXT,
    salary_min NUMERIC(10, 2),
    salary_max NUMERIC(10, 2),
    employment_type VARCHAR(50),
    benefits TEXT,
    company_description TEXT,
    application_deadline DATE,
    contact_info VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_position_company 
        FOREIGN KEY (company_id) 
        REFERENCES company(id) 
        ON DELETE CASCADE,
    CONSTRAINT fk_position_interview_flow 
        FOREIGN KEY (interview_flow_id) 
        REFERENCES interview_flow(id) 
        ON DELETE RESTRICT,
    CONSTRAINT chk_position_status 
        CHECK (status IN ('draft', 'published', 'closed', 'archived')),
    CONSTRAINT chk_position_salary 
        CHECK (salary_min IS NULL OR salary_max IS NULL OR salary_min <= salary_max)
);

-- 7. APPLICATION (Depende de POSITION y CANDIDATE)
CREATE TABLE application (
    id SERIAL PRIMARY KEY,
    position_id INTEGER NOT NULL,
    candidate_id INTEGER NOT NULL,
    application_date DATE NOT NULL DEFAULT CURRENT_DATE,
    status VARCHAR(50) NOT NULL DEFAULT 'pending',
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_application_position 
        FOREIGN KEY (position_id) 
        REFERENCES position(id) 
        ON DELETE CASCADE,
    CONSTRAINT fk_application_candidate 
        FOREIGN KEY (candidate_id) 
        REFERENCES candidate(id) 
        ON DELETE CASCADE,
    CONSTRAINT chk_application_status 
        CHECK (status IN ('pending', 'reviewing', 'shortlisted', 'rejected', 'withdrawn', 'hired')),
    CONSTRAINT uq_application_candidate_position 
        UNIQUE (candidate_id, position_id)
);

-- 8. INTERVIEW (Depende de APPLICATION, INTERVIEW_STEP y EMPLOYEE)
CREATE TABLE interview (
    id SERIAL PRIMARY KEY,
    application_id INTEGER NOT NULL,
    interview_step_id INTEGER NOT NULL,
    employee_id INTEGER NOT NULL,
    interview_date TIMESTAMP NOT NULL,
    result VARCHAR(50),
    score INTEGER,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_interview_application 
        FOREIGN KEY (application_id) 
        REFERENCES application(id) 
        ON DELETE CASCADE,
    CONSTRAINT fk_interview_step 
        FOREIGN KEY (interview_step_id) 
        REFERENCES interview_step(id) 
        ON DELETE RESTRICT,
    CONSTRAINT fk_interview_employee 
        FOREIGN KEY (employee_id) 
        REFERENCES employee(id) 
        ON DELETE RESTRICT,
    CONSTRAINT chk_interview_result 
        CHECK (result IS NULL OR result IN ('pending', 'passed', 'failed', 'cancelled', 'rescheduled')),
    CONSTRAINT chk_interview_score 
        CHECK (score IS NULL OR (score >= 0 AND score <= 100))
);
```

### Fase 4: Modificación de Tabla CANDIDATE (Si es necesario)

```sql
-- Si se decide mantener Education, WorkExperience, Resume:
-- No se requieren cambios en CANDIDATE

-- Si se decide eliminar esas tablas:
-- ALTER TABLE candidate DROP CONSTRAINT IF EXISTS ... (si existen)
-- Las tablas se eliminarían con DROP TABLE
```

---

## 5. ÍNDICES PROPUESTOS

### 5.1 Índices para Optimización de Consultas Frecuentes

#### Índices Únicos
```sql
-- COMPANY
CREATE UNIQUE INDEX idx_company_name ON company(name);

-- EMPLOYEE
CREATE UNIQUE INDEX idx_employee_email ON employee(email);
CREATE UNIQUE INDEX idx_employee_company_email ON employee(company_id, email);

-- CANDIDATE
-- Ya existe: CREATE UNIQUE INDEX idx_candidate_email ON candidate(email);

-- INTERVIEW_TYPE
CREATE UNIQUE INDEX idx_interview_type_name ON interview_type(name);
```

#### Índices para Búsquedas y Filtros
```sql
-- EMPLOYEE
CREATE INDEX idx_employee_company_id ON employee(company_id);
CREATE INDEX idx_employee_is_active ON employee(is_active);
CREATE INDEX idx_employee_role ON employee(role);
CREATE INDEX idx_employee_company_active ON employee(company_id, is_active);

-- POSITION
CREATE INDEX idx_position_company_id ON position(company_id);
CREATE INDEX idx_position_interview_flow_id ON position(interview_flow_id);
CREATE INDEX idx_position_status ON position(status);
CREATE INDEX idx_position_is_visible ON position(is_visible);
CREATE INDEX idx_position_status_visible ON position(status, is_visible);
CREATE INDEX idx_position_company_status ON position(company_id, status);
CREATE INDEX idx_position_application_deadline ON position(application_deadline) 
    WHERE application_deadline IS NOT NULL;
CREATE INDEX idx_position_location ON position(location) 
    WHERE location IS NOT NULL;
CREATE INDEX idx_position_employment_type ON position(employment_type);

-- INTERVIEW_FLOW
-- No se requieren índices adicionales (tabla pequeña, solo PK)

-- INTERVIEW_STEP
CREATE INDEX idx_interview_step_flow_id ON interview_step(interview_flow_id);
CREATE INDEX idx_interview_step_type_id ON interview_step(interview_type_id);
CREATE INDEX idx_interview_step_order ON interview_step(interview_flow_id, order_index);

-- APPLICATION
CREATE INDEX idx_application_position_id ON application(position_id);
CREATE INDEX idx_application_candidate_id ON application(candidate_id);
CREATE INDEX idx_application_status ON application(status);
CREATE INDEX idx_application_date ON application(application_date);
CREATE INDEX idx_application_position_status ON application(position_id, status);
CREATE INDEX idx_application_candidate_status ON application(candidate_id, status);

-- INTERVIEW
CREATE INDEX idx_interview_application_id ON interview(application_id);
CREATE INDEX idx_interview_step_id ON interview(interview_step_id);
CREATE INDEX idx_interview_employee_id ON interview(employee_id);
CREATE INDEX idx_interview_date ON interview(interview_date);
CREATE INDEX idx_interview_result ON interview(result) 
    WHERE result IS NOT NULL;
CREATE INDEX idx_interview_application_step ON interview(application_id, interview_step_id);
```

#### Índices Compuestos para Consultas Complejas
```sql
-- Consultas de seguimiento de aplicaciones
CREATE INDEX idx_application_position_candidate_date 
    ON application(position_id, candidate_id, application_date DESC);

-- Consultas de entrevistas por aplicación
CREATE INDEX idx_interview_application_date 
    ON interview(application_id, interview_date DESC);

-- Consultas de posiciones activas por compañía
CREATE INDEX idx_position_company_visible_status 
    ON position(company_id, is_visible, status) 
    WHERE is_visible = TRUE;

-- Consultas de empleados activos por compañía
CREATE INDEX idx_employee_company_active 
    ON employee(company_id, is_active) 
    WHERE is_active = TRUE;
```

### 5.2 Índices para Búsqueda Full-Text (Opcional)

```sql
-- Búsqueda de texto en posiciones
CREATE INDEX idx_position_title_gin ON position USING gin(to_tsvector('spanish', title));
CREATE INDEX idx_position_description_gin ON position USING gin(to_tsvector('spanish', job_description));

-- Búsqueda de candidatos
CREATE INDEX idx_candidate_name_gin ON candidate USING gin(to_tsvector('spanish', firstName || ' ' || lastName));
```

---

## 6. RELACIONES DE INTEGRIDAD REFERENCIAL

### 6.1 Foreign Keys Propuestas

```sql
-- Ya incluidas en las definiciones de tablas anteriores
-- Resumen de políticas ON DELETE:

-- CASCADE (eliminación en cascada):
-- - company → employee
-- - company → position
-- - interview_flow → interview_step
-- - position → application
-- - candidate → application
-- - application → interview

-- RESTRICT (previene eliminación si hay referencias):
-- - interview_type → interview_step
-- - interview_flow → position
-- - interview_step → interview
-- - employee → interview
```

### 6.2 Constraints Adicionales

```sql
-- Validación de emails
ALTER TABLE employee 
    ADD CONSTRAINT chk_employee_email_format 
    CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$');

ALTER TABLE candidate 
    ADD CONSTRAINT chk_candidate_email_format 
    CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$');

-- Validación de fechas
ALTER TABLE position 
    ADD CONSTRAINT chk_position_deadline_future 
    CHECK (application_deadline IS NULL OR application_deadline >= CURRENT_DATE);

ALTER TABLE interview 
    ADD CONSTRAINT chk_interview_date_not_past 
    CHECK (interview_date >= CURRENT_TIMESTAMP - INTERVAL '1 day');

-- Validación de rangos numéricos
ALTER TABLE position 
    ADD CONSTRAINT chk_position_salary_positive 
    CHECK (salary_min IS NULL OR salary_min >= 0);

ALTER TABLE position 
    ADD CONSTRAINT chk_position_salary_max_positive 
    CHECK (salary_max IS NULL OR salary_max >= 0);
```

### 6.3 Triggers para Auditoría (Recomendado)

```sql
-- Función para actualizar updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Aplicar trigger a tablas con updated_at
CREATE TRIGGER update_company_updated_at 
    BEFORE UPDATE ON company 
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_employee_updated_at 
    BEFORE UPDATE ON employee 
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_position_updated_at 
    BEFORE UPDATE ON position 
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_application_updated_at 
    BEFORE UPDATE ON application 
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_interview_updated_at 
    BEFORE UPDATE ON interview 
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
```

---

## 7. CONSULTAS BÁSICAS ESTIMADAS Y OPTIMIZACIÓN

### 7.1 Consultas Frecuentes Identificadas

1. **Listar posiciones activas de una compañía**
   ```sql
   SELECT * FROM position 
   WHERE company_id = ? AND is_visible = TRUE AND status = 'published'
   ORDER BY created_at DESC;
   ```
   **Índices:** `idx_position_company_visible_status`

2. **Buscar candidatos por email**
   ```sql
   SELECT * FROM candidate WHERE email = ?;
   ```
   **Índices:** Ya existe único en email

3. **Listar aplicaciones de un candidato**
   ```sql
   SELECT a.*, p.title, p.company_id 
   FROM application a
   JOIN position p ON a.position_id = p.id
   WHERE a.candidate_id = ?
   ORDER BY a.application_date DESC;
   ```
   **Índices:** `idx_application_candidate_id`, `idx_application_position_id`

4. **Listar entrevistas de una aplicación**
   ```sql
   SELECT i.*, is.name as step_name, e.name as interviewer_name
   FROM interview i
   JOIN interview_step is ON i.interview_step_id = is.id
   JOIN employee e ON i.employee_id = e.id
   WHERE i.application_id = ?
   ORDER BY i.interview_date;
   ```
   **Índices:** `idx_interview_application_id`, `idx_interview_application_date`

5. **Listar empleados activos de una compañía**
   ```sql
   SELECT * FROM employee 
   WHERE company_id = ? AND is_active = TRUE
   ORDER BY name;
   ```
   **Índices:** `idx_employee_company_active`

6. **Buscar posiciones por ubicación y tipo de empleo**
   ```sql
   SELECT * FROM position 
   WHERE location = ? AND employment_type = ? AND is_visible = TRUE
   ORDER BY application_deadline;
   ```
   **Índices:** `idx_position_location`, `idx_position_employment_type`

7. **Estadísticas de aplicaciones por posición**
   ```sql
   SELECT 
       p.id,
       p.title,
       COUNT(a.id) as total_applications,
       COUNT(CASE WHEN a.status = 'shortlisted' THEN 1 END) as shortlisted
   FROM position p
   LEFT JOIN application a ON p.id = a.position_id
   WHERE p.company_id = ?
   GROUP BY p.id, p.title;
   ```
   **Índices:** `idx_application_position_id`, `idx_application_status`

---

## 8. RECOMENDACIONES ADICIONALES

### 8.1 Campos Adicionales Recomendados

```sql
-- Agregar campos de auditoría a todas las tablas
ALTER TABLE company ADD COLUMN created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE company ADD COLUMN updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE company ADD COLUMN created_by INTEGER;
ALTER TABLE company ADD COLUMN updated_by INTEGER;

-- Similar para otras tablas según necesidades de auditoría
```

### 8.2 Soft Delete (Eliminación Lógica)

```sql
-- Agregar campo deleted_at para soft delete
ALTER TABLE company ADD COLUMN deleted_at TIMESTAMP;
ALTER TABLE position ADD COLUMN deleted_at TIMESTAMP;
ALTER TABLE employee ADD COLUMN deleted_at TIMESTAMP;
ALTER TABLE candidate ADD COLUMN deleted_at TIMESTAMP;
ALTER TABLE application ADD COLUMN deleted_at TIMESTAMP;

-- Crear índices para consultas que excluyen eliminados
CREATE INDEX idx_company_not_deleted ON company(id) WHERE deleted_at IS NULL;
CREATE INDEX idx_position_not_deleted ON position(id) WHERE deleted_at IS NULL;
```

### 8.3 Versionado de Esquema

- Usar Prisma Migrate para versionar cambios
- Mantener historial de migraciones
- Documentar cada migración con su propósito

---

## 9. ORDEN DE EJECUCIÓN RECOMENDADO

1. **Backup de base de datos actual**
2. **Crear tablas base** (COMPANY, INTERVIEW_TYPE, INTERVIEW_FLOW)
3. **Crear tablas dependientes nivel 1** (EMPLOYEE, INTERVIEW_STEP)
4. **Crear tablas dependientes nivel 2** (POSITION)
5. **Crear tablas de negocio** (APPLICATION, INTERVIEW)
6. **Crear índices**
7. **Agregar constraints adicionales**
8. **Crear triggers de auditoría**
9. **Migrar datos existentes** (si aplica)
10. **Validar integridad referencial**
11. **Ejecutar pruebas de rendimiento**

---

## 10. NOTAS FINALES

- **Preservación de Datos:** Decidir si mantener Education, WorkExperience, Resume
- **Migración de Datos:** Si hay datos existentes, crear scripts de migración
- **Testing:** Probar todas las relaciones y constraints antes de producción
- **Documentación:** Actualizar documentación de API y modelos de dominio
- **Rollback Plan:** Tener plan de reversión en caso de problemas

---

**Fin del Plan de Migración**

