
CREATE TABLE employees (
       id SERIAL PRIMARY KEY,
       name VARCHAR(255) NOT NULL,
       position VARCHAR(255),
       salary NUMERIC(10, 2)
);


CREATE TABLE employees_log (
       id SERIAL PRIMARY KEY,
       employee_id INT,
       operation VARCHAR(10),
       old_data JSONB,
       new_data JSONB,
       change_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE OR REPLACE FUNCTION log_employee_changes()
    RETURNS TRIGGER AS $$
BEGIN
    IF (TG_OP = 'INSERT') THEN

        INSERT INTO employees_log (employee_id, operation, new_data)
        VALUES (NEW.id, 'INSERT', row_to_json(NEW)::jsonb);
        RETURN NEW;

    ELSIF (TG_OP = 'UPDATE') THEN

        INSERT INTO employees_log (employee_id, operation, old_data, new_data)
        VALUES (NEW.id, 'UPDATE', row_to_json(OLD)::jsonb, row_to_json(NEW)::jsonb);
        RETURN NEW;

    ELSIF (TG_OP = 'DELETE') THEN

        INSERT INTO employees_log (employee_id, operation, old_data)
        VALUES (OLD.id, 'DELETE', row_to_json(OLD)::jsonb);
        RETURN OLD;

    END IF;

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER trg_employee_audit
    AFTER INSERT OR UPDATE OR DELETE ON employees
    FOR EACH ROW
EXECUTE FUNCTION log_employee_changes();


-- 1. Thêm nhân viên mới
INSERT INTO employees (name, position, salary)
VALUES ('Le Van C', 'Developer', 1500.00);

-- 2. Cập nhật lương nhân viên vừa thêm
UPDATE employees
SET salary = 2000.00, position = 'Senior Developer'
WHERE name = 'Le Van C';

-- 3. Xóa nhân viên
DELETE FROM employees
WHERE name = 'Le Van C';

SELECT * FROM employees_log ORDER BY change_time ASC;


