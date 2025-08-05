----------------------- TASK-8 -----------------------------------------
--Create college_1 table for this task.
CREATE TABLE college_1 (
    id SERIAL PRIMARY KEY,
    name TEXT,
    student_count INT DEFAULT 0
    );
	
--insert value.
INSERT INTO college_1 (id, name, student_count)
VALUES (1, 'Test College', 0);

-------------------------------------------------------------------------
--Create college_1 table for this task.
CREATE TABLE student_1 (
    id SERIAL PRIMARY KEY,
    name TEXT,
    mob BIGINT,
    age INT,
    college_id INT REFERENCES college_1(id),
    email TEXT,
    status TEXT
    );
--------------------------------------------------------------------------
--Function 1: fn_student_insert_logic

CREATE OR REPLACE FUNCTION fn_student_insert_logic()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.age < 18 
	THEN
        UPDATE college_1 SET name = name || ' Minor' WHERE id = NEW.college_id;
    ELSIF NEW.age BETWEEN 18 AND 25 
	THEN
        UPDATE college_1 SET name = name || ' Adult' WHERE id = NEW.college_id;
    ELSE
        UPDATE college_1 SET name = name || ' Senior' WHERE id = NEW.college_id;
    END IF;

    IF NEW.status = 'pass' 
	THEN
        UPDATE college_1 SET student_count = student_count + 1 WHERE id = NEW.college_id;
    ELSE
        UPDATE college_1 SET name = name || ' Review' WHERE id = NEW.college_id;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
------------------------------------------------------------------------------------
--Function 2: fn_student_delete_logic

CREATE OR REPLACE FUNCTION fn_student_delete_logic()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.status = 'pass' 
	THEN
        UPDATE college_1 SET student_count = student_count - 1 WHERE id = OLD.college_id;
    ELSIF OLD.status = 'fail' 
	THEN
        UPDATE college_1 SET name = name || ' Dropout' WHERE id = OLD.college_id;
    ELSE
        UPDATE college_1 SET name = name || ' Left' WHERE id = OLD.college_id;
    END IF;

    IF OLD.age < 20 
	THEN
        UPDATE college_1 SET name = name || ' Young Lost' WHERE id = OLD.college_id;
    ELSE
        UPDATE college_1 SET name = name || ' Mature Left' WHERE id = OLD.college_id;
    END IF;

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;
-----------------------------------------------------------------------------------
--Function 3: fn_student_update_logic

CREATE OR REPLACE FUNCTION fn_student_update_logic()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.college_id <> NEW.college_id 
	THEN
        UPDATE college_1 SET student_count = student_count - 1 WHERE id = OLD.college_id;
        UPDATE college_1 SET student_count = student_count + 1 WHERE id = NEW.college_id;
    ELSIF OLD.status <> NEW.status 
	THEN
        UPDATE college_1 SET name = name || '  Status Changed' WHERE id = NEW.college_id;
    ELSE
        UPDATE college_1 SET name = name || '  Updated' WHERE id = NEW.college_id;
    END IF;

    IF NEW.age <> OLD.age 
	THEN
        UPDATE college_1 SET name = name || '  Age Changed' WHERE id = NEW.college_id;
    ELSE
        UPDATE college_1 SET name = name || '  No Age Change' WHERE id = NEW.college_id;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
------------------------------------------------------------------------------------------
--Function 4: fn_student_email_logic

CREATE OR REPLACE FUNCTION fn_student_email_logic()
RETURNS TRIGGER AS $$
BEGIN
    IF POSITION('@' IN NEW.email) = 0 
	THEN
        UPDATE college_1 SET name = name || ' Invalid Email' WHERE id = NEW.college_id;
    ELSIF RIGHT(NEW.email, 4) = '.com' 
	THEN
        UPDATE college_1 SET name = name || ' .com' WHERE id = NEW.college_id;
    ELSE
        UPDATE college_1 SET name = name || ' Other Domain' WHERE id = NEW.college_id;
    END IF;

    IF LENGTH(NEW.email) > 20 
	THEN
        UPDATE college_1 SET name = name || ' Long Email' WHERE id = NEW.college_id;
    ELSE
        UPDATE college_1 SET name = name || ' Short Email' WHERE id = NEW.college_id;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
------------------------------------------------------------------------------------
--Function 5: fn_student_name_logic

CREATE OR REPLACE FUNCTION fn_student_name_logic()
RETURNS TRIGGER AS $$
BEGIN
    IF LENGTH(NEW.name) < 4 
	THEN
        UPDATE college SET name = name || ' Short Name' WHERE id = NEW.college_id;
    ELSIF LENGTH(NEW.name) BETWEEN 4 AND 8 
	THEN
        UPDATE college_1 SET name = name || ' Normal Name' WHERE id = NEW.college_id;
    ELSE
        UPDATE college_1 SET name = name || ' Long Name' WHERE id = NEW.college_id;
    END IF;

    IF LOWER(NEW.name) LIKE 'a%' 
	THEN
        UPDATE college_1 SET name = name || ' A-start' WHERE id = NEW.college_id;
    ELSE
        UPDATE college_1 SET name = name || ' Other-start' WHERE id = NEW.college_id;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
------------------------------------------------------------------------------------

-- Trigger 1: INSERT
CREATE OR REPLACE TRIGGER trg_student_insert
AFTER INSERT ON student_1
FOR EACH ROW
EXECUTE FUNCTION fn_student_insert_logic();

-- Trigger 2: DELETE
CREATE OR REPLACE TRIGGER trg_student_delete
AFTER DELETE ON student_1
FOR EACH ROW
EXECUTE FUNCTION fn_student_delete_logic();

-- Trigger 3: UPDATE
CREATE OR REPLACE TRIGGER trg_student_update
AFTER UPDATE ON student_1
FOR EACH ROW
EXECUTE FUNCTION fn_student_update_logic();

-- Trigger 4: BEFORE INSERT
CREATE OR REPLACE TRIGGER trg_student_email_check
BEFORE INSERT ON student_1
FOR EACH ROW
EXECUTE FUNCTION fn_student_email_logic();

-- Trigger 5: Name check(extra trigger for name checking)
CREATE OR REPLACE TRIGGER trg_student_name_check
BEFORE INSERT ON student_1
FOR EACH ROW
EXECUTE FUNCTION fn_student_name_logic();
-------------------------------------------------------------------------
--Following statements are use to checking all triggers.

--checking insert trigger
INSERT INTO student_1 (name, mob, age, college_id, email, status)
VALUES ('Test Trigger', 9876543210, 21, 1, 'test@abc.com', 'pass');	

INSERT INTO student_1 (name, mob, age, college_id, email, status)
VALUES ('John', 1234567890, 20, 1, 'john@example.com', 'pass');

-- Change college_id from 1 to 2
UPDATE student SET college_id = 2 WHERE id = 1;

-- Change status to pass
UPDATE student SET status = 'pass' WHERE id = 1;

--delete record.
DELETE FROM student WHERE id = 1;

--truncate table
TRUNCATE TABLE student;

--select statement
SELECT * FROM student_1;
select * from college_1;

---------------------------END TASK-8--------------------------------------















