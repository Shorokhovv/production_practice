 CREATE DATABASE CompanyDB;
 GO
 USE CompanyDB;
 GO

PRINT 'Создание таблиц...';

-- Таблица отделов
CREATE TABLE departments (
    id INT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(100) NOT NULL UNIQUE,
    budget DECIMAL(18,2) NOT NULL CHECK (budget >= 0),
    head_employee_id INT NULL
);

-- Таблица сотрудников
CREATE TABLE employees (
    id INT IDENTITY(1,1) PRIMARY KEY,
    full_name NVARCHAR(150) NOT NULL,
    position NVARCHAR(100) NOT NULL,
    salary DECIMAL(18,2) NOT NULL CHECK (salary > 0),
    department_id INT NOT NULL,
    hire_date DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    passport_series NVARCHAR(10) NULL,
    passport_number NVARCHAR(20) NULL,
    phone NVARCHAR(20) NULL,
    email NVARCHAR(100) NULL,
    birth_date DATE NULL,
    CONSTRAINT FK_employees_department FOREIGN KEY (department_id) REFERENCES departments(id) ON DELETE NO ACTION
);

-- Таблица проектов
CREATE TABLE projects (
    id INT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(150) NOT NULL,
    description NVARCHAR(MAX) NULL,
    budget DECIMAL(18,2) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NULL,
    status NVARCHAR(20) NOT NULL DEFAULT 'planning' CHECK (status IN ('planning', 'active', 'completed', 'cancelled')),
    manager_id INT NULL,
    CONSTRAINT FK_projects_manager FOREIGN KEY (manager_id) REFERENCES employees(id) ON DELETE SET NULL
);

-- Таблица задач
CREATE TABLE tasks (
    id INT IDENTITY(1,1) PRIMARY KEY,
    project_id INT NOT NULL,
    employee_id INT NOT NULL,
    description NVARCHAR(MAX) NOT NULL,
    hours_planned DECIMAL(10,2) NOT NULL CHECK (hours_planned > 0),
    hours_fact DECIMAL(10,2) NOT NULL DEFAULT 0,
    deadline DATE NOT NULL,
    completed INT NOT NULL DEFAULT 0,
    priority NVARCHAR(10) NOT NULL DEFAULT 'medium' CHECK (priority IN ('low', 'medium', 'high')),
    created_date DATE DEFAULT CAST(GETDATE() AS DATE),
    CONSTRAINT FK_tasks_project FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE,
    CONSTRAINT FK_tasks_employee FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE
);

-- Индексы
PRINT 'Создание индексов...';
CREATE INDEX idx_employee_dept ON employees(department_id);
CREATE INDEX idx_tasks_project ON tasks(project_id);
CREATE INDEX idx_tasks_employee ON tasks(employee_id);
CREATE INDEX idx_projects_manager ON projects(manager_id);
CREATE INDEX idx_tasks_deadline ON tasks(deadline);
CREATE INDEX idx_employees_hire ON employees(hire_date);

-- Представление для защиты (без паспортных данных)
PRINT 'Создание представления...';
GO
CREATE VIEW v_employees_public AS
SELECT id, full_name, position, salary, department_id, hire_date, phone, email, birth_date
FROM employees;
GO

-- Таблица аудита и триггер для контроля зарплат
PRINT 'Создание таблицы аудита и триггера...';
CREATE TABLE salary_audit (
    id INT IDENTITY(1,1) PRIMARY KEY,
    employee_id INT,
    old_salary DECIMAL(18,2),
    new_salary DECIMAL(18,2),
    change_date DATETIME DEFAULT GETDATE()
);
GO
CREATE TRIGGER trg_salary_change
ON employees
AFTER UPDATE
AS
BEGIN
    IF UPDATE(salary)
    BEGIN
        INSERT INTO salary_audit (employee_id, old_salary, new_salary)
        SELECT i.id, d.salary, i.salary
        FROM inserted i
        INNER JOIN deleted d ON i.id = d.id
        WHERE i.salary > d.salary * 1.2;
    END
END;
GO

PRINT 'Структура базы данных создана успешно.';