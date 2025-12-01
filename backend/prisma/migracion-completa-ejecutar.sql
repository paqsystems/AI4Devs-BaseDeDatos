-- ============================================
-- SCRIPT DE MIGRACIÓN COMPLETA - VERSIÓN PARA EJECUTAR
-- Sistema de Gestión de Talento
-- Fecha: 2025-11-30
-- ============================================
-- 
-- INSTRUCCIONES:
-- 1. Este script está listo para ejecutar en PGAdmin
-- 2. Se ejecuta en una transacción (BEGIN...COMMIT)
-- 3. Si hay errores, se puede hacer ROLLBACK manualmente
-- ============================================

BEGIN;

-- ============================================
-- 1. CREACIÓN DE TABLAS BASE
-- ============================================

-- 1.1 COMPANY
CREATE TABLE IF NOT EXISTS company (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP
);

-- 1.2 INTERVIEW_TYPE
CREATE TABLE IF NOT EXISTS interview_type (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 1.3 INTERVIEW_FLOW
CREATE TABLE IF NOT EXISTS interview_flow (
    id SERIAL PRIMARY KEY,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================
-- 2. CREACIÓN DE TABLAS CON DEPENDENCIAS NIVEL 1
-- ============================================

-- 2.1 EMPLOYEE
CREATE TABLE IF NOT EXISTS employee (
    id SERIAL PRIMARY KEY,
    company_id INTEGER NOT NULL,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL,
    role VARCHAR(100),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP,
    CONSTRAINT fk_employee_company 
        FOREIGN KEY (company_id) 
        REFERENCES company(id) 
        ON DELETE CASCADE
);

-- 2.2 INTERVIEW_STEP
CREATE TABLE IF NOT EXISTS interview_step (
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

-- ============================================
-- 3. CREACIÓN DE TABLAS CON DEPENDENCIAS NIVEL 2
-- ============================================

-- 3.1 POSITION
CREATE TABLE IF NOT EXISTS position (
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
    deleted_at TIMESTAMP,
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
        CHECK (salary_min IS NULL OR salary_max IS NULL OR salary_min <= salary_max),
    CONSTRAINT chk_position_salary_positive 
        CHECK (salary_min IS NULL OR salary_min >= 0),
    CONSTRAINT chk_position_salary_max_positive 
        CHECK (salary_max IS NULL OR salary_max >= 0),
    CONSTRAINT chk_position_deadline_future 
        CHECK (application_deadline IS NULL OR application_deadline >= CURRENT_DATE)
);

-- ============================================
-- 4. CREACIÓN DE TABLAS DE NEGOCIO
-- ============================================

-- 4.1 APPLICATION
CREATE TABLE IF NOT EXISTS application (
    id SERIAL PRIMARY KEY,
    position_id INTEGER NOT NULL,
    candidate_id INTEGER NOT NULL,
    application_date DATE NOT NULL DEFAULT CURRENT_DATE,
    status VARCHAR(50) NOT NULL DEFAULT 'pending',
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP,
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

-- 4.2 INTERVIEW
CREATE TABLE IF NOT EXISTS interview (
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
        CHECK (score IS NULL OR (score >= 0 AND score <= 100)),
    CONSTRAINT chk_interview_date_not_past 
        CHECK (interview_date >= CURRENT_TIMESTAMP - INTERVAL '1 day')
);

-- ============================================
-- 5. MODIFICACIONES A TABLA CANDIDATE
-- ============================================

-- Agregar campo deleted_at si no existe
ALTER TABLE candidate 
    ADD COLUMN IF NOT EXISTS deleted_at TIMESTAMP;

-- Agregar constraint de formato de email si no existe
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint 
        WHERE conname = 'chk_candidate_email_format'
    ) THEN
        ALTER TABLE candidate 
            ADD CONSTRAINT chk_candidate_email_format 
            CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$');
    END IF;
END $$;

-- ============================================
-- 6. ÍNDICES ÚNICOS
-- ============================================

-- COMPANY
CREATE UNIQUE INDEX IF NOT EXISTS idx_company_name ON company(name);

-- EMPLOYEE
CREATE UNIQUE INDEX IF NOT EXISTS idx_employee_email ON employee(email);
CREATE UNIQUE INDEX IF NOT EXISTS idx_employee_company_email ON employee(company_id, email);

-- INTERVIEW_TYPE
CREATE UNIQUE INDEX IF NOT EXISTS idx_interview_type_name ON interview_type(name);

-- ============================================
-- 7. ÍNDICES PARA BÚSQUEDAS Y FILTROS
-- ============================================

-- EMPLOYEE
CREATE INDEX IF NOT EXISTS idx_employee_company_id ON employee(company_id);
CREATE INDEX IF NOT EXISTS idx_employee_is_active ON employee(is_active);
CREATE INDEX IF NOT EXISTS idx_employee_role ON employee(role);
CREATE INDEX IF NOT EXISTS idx_employee_company_active 
    ON employee(company_id, is_active) 
    WHERE is_active = TRUE;

-- POSITION
CREATE INDEX IF NOT EXISTS idx_position_company_id ON position(company_id);
CREATE INDEX IF NOT EXISTS idx_position_interview_flow_id ON position(interview_flow_id);
CREATE INDEX IF NOT EXISTS idx_position_status ON position(status);
CREATE INDEX IF NOT EXISTS idx_position_is_visible ON position(is_visible);
CREATE INDEX IF NOT EXISTS idx_position_status_visible ON position(status, is_visible);
CREATE INDEX IF NOT EXISTS idx_position_company_status ON position(company_id, status);
CREATE INDEX IF NOT EXISTS idx_position_application_deadline 
    ON position(application_deadline) 
    WHERE application_deadline IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_position_location 
    ON position(location) 
    WHERE location IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_position_employment_type ON position(employment_type);
CREATE INDEX IF NOT EXISTS idx_position_company_visible_status 
    ON position(company_id, is_visible, status) 
    WHERE is_visible = TRUE;

-- INTERVIEW_STEP
CREATE INDEX IF NOT EXISTS idx_interview_step_flow_id ON interview_step(interview_flow_id);
CREATE INDEX IF NOT EXISTS idx_interview_step_type_id ON interview_step(interview_type_id);
CREATE INDEX IF NOT EXISTS idx_interview_step_order ON interview_step(interview_flow_id, order_index);

-- APPLICATION
CREATE INDEX IF NOT EXISTS idx_application_position_id ON application(position_id);
CREATE INDEX IF NOT EXISTS idx_application_candidate_id ON application(candidate_id);
CREATE INDEX IF NOT EXISTS idx_application_status ON application(status);
CREATE INDEX IF NOT EXISTS idx_application_date ON application(application_date);
CREATE INDEX IF NOT EXISTS idx_application_position_status ON application(position_id, status);
CREATE INDEX IF NOT EXISTS idx_application_candidate_status ON application(candidate_id, status);
CREATE INDEX IF NOT EXISTS idx_application_position_candidate_date 
    ON application(position_id, candidate_id, application_date DESC);

-- INTERVIEW
CREATE INDEX IF NOT EXISTS idx_interview_application_id ON interview(application_id);
CREATE INDEX IF NOT EXISTS idx_interview_step_id ON interview(interview_step_id);
CREATE INDEX IF NOT EXISTS idx_interview_employee_id ON interview(employee_id);
CREATE INDEX IF NOT EXISTS idx_interview_date ON interview(interview_date);
CREATE INDEX IF NOT EXISTS idx_interview_result 
    ON interview(result) 
    WHERE result IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_interview_application_step 
    ON interview(application_id, interview_step_id);
CREATE INDEX IF NOT EXISTS idx_interview_application_date 
    ON interview(application_id, interview_date DESC);

-- COMPANY (soft delete)
CREATE INDEX IF NOT EXISTS idx_company_not_deleted 
    ON company(id) 
    WHERE deleted_at IS NULL;

-- POSITION (soft delete)
CREATE INDEX IF NOT EXISTS idx_position_not_deleted 
    ON position(id) 
    WHERE deleted_at IS NULL;

-- ============================================
-- 8. CONSTRAINTS ADICIONALES
-- ============================================

-- Validación de emails en EMPLOYEE
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint 
        WHERE conname = 'chk_employee_email_format'
    ) THEN
        ALTER TABLE employee 
            ADD CONSTRAINT chk_employee_email_format 
            CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$');
    END IF;
END $$;

-- ============================================
-- 9. TRIGGERS PARA AUDITORÍA
-- ============================================

-- Función para actualizar updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Aplicar triggers
DROP TRIGGER IF EXISTS update_company_updated_at ON company;
CREATE TRIGGER update_company_updated_at 
    BEFORE UPDATE ON company 
    FOR EACH ROW 
    EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_employee_updated_at ON employee;
CREATE TRIGGER update_employee_updated_at 
    BEFORE UPDATE ON employee 
    FOR EACH ROW 
    EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_position_updated_at ON position;
CREATE TRIGGER update_position_updated_at 
    BEFORE UPDATE ON position 
    FOR EACH ROW 
    EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_application_updated_at ON application;
CREATE TRIGGER update_application_updated_at 
    BEFORE UPDATE ON application 
    FOR EACH ROW 
    EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_interview_updated_at ON interview;
CREATE TRIGGER update_interview_updated_at 
    BEFORE UPDATE ON interview 
    FOR EACH ROW 
    EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_interview_flow_updated_at ON interview_flow;
CREATE TRIGGER update_interview_flow_updated_at 
    BEFORE UPDATE ON interview_flow 
    FOR EACH ROW 
    EXECUTE FUNCTION update_updated_at_column();

-- ============================================
-- 10. DATOS INICIALES (OPCIONAL)
-- ============================================

-- Insertar tipos de entrevista básicos
INSERT INTO interview_type (name, description) VALUES
    ('Screening', 'Entrevista inicial de selección'),
    ('Técnica', 'Evaluación de habilidades técnicas'),
    ('Cultural', 'Evaluación de fit cultural'),
    ('Final', 'Entrevista final con decisión')
ON CONFLICT (name) DO NOTHING;

-- ============================================
-- FIN DE MIGRACIÓN - COMMIT DE LA TRANSACCIÓN
-- ============================================

COMMIT;

-- ============================================
-- NOTA: Si hay errores durante la ejecución,
-- ejecutar manualmente: ROLLBACK;
-- ============================================

