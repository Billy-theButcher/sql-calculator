

CREATE DATABASE IF NOT EXISTS calc_db;
USE calc_db;

-- ---------- 1. TABLE ----------
CREATE TABLE IF NOT EXISTS calculations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    num1 DECIMAL(15,4) NOT NULL,
    num2 DECIMAL(15,4) NOT NULL,
    operator CHAR(1) NOT NULL,
    result DECIMAL(30,4),
    status VARCHAR(40),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ---------- 2. PROCEDURE: calculate ----------
DROP PROCEDURE IF EXISTS calculate;

DELIMITER $$

CREATE PROCEDURE calculate(
    IN  p_num1   DECIMAL(15,4),
    IN  p_num2   DECIMAL(15,4),
    IN  p_op     CHAR(1),
    OUT p_result DECIMAL(30,4),
    OUT p_status VARCHAR(40)
)
BEGIN
    SET p_result = NULL;
    SET p_status = 'OK';

    CASE p_op
        WHEN '+' THEN
            SET p_result = p_num1 + p_num2;
        WHEN '-' THEN
            SET p_result = p_num1 - p_num2;
        WHEN '*' THEN
            SET p_result = p_num1 * p_num2;
        WHEN '/' THEN
            IF p_num2 = 0 THEN
                SET p_status = 'ERROR: Divide by zero';
            ELSE
                SET p_result = p_num1 / p_num2;
            END IF;
        WHEN '%' THEN
            IF p_num2 = 0 THEN
                SET p_status = 'ERROR: Modulo by zero';
            ELSE
                SET p_result = MOD(p_num1, p_num2);
            END IF;
        ELSE
            SET p_status = 'ERROR: Invalid operator';
    END CASE;
END$$

DELIMITER ;

-- ---------- 3. TRIGGER: auto-calculate on insert ----------
DROP TRIGGER IF EXISTS before_calc_insert;

DELIMITER $$

CREATE TRIGGER before_calc_insert
BEFORE INSERT ON calculations
FOR EACH ROW
BEGIN
    DECLARE v_result DECIMAL(30,4);
    DECLARE v_status VARCHAR(40);

    CALL calculate(NEW.num1, NEW.num2, NEW.operator, v_result, v_status);

    SET NEW.result = v_result;
    SET NEW.status = v_status;
END$$

DELIMITER ;

-- ---------- 4. CURSOR: summary of all calculations ----------
DROP PROCEDURE IF EXISTS calculation_summary;

DELIMITER $$

CREATE PROCEDURE calculation_summary()
BEGIN
    DECLARE v_op CHAR(1);
    DECLARE v_result DECIMAL(30,4);
    DECLARE v_status VARCHAR(40);
    DECLARE done INT DEFAULT 0;

    DECLARE total_count INT DEFAULT 0;
    DECLARE success_count INT DEFAULT 0;
    DECLARE error_count INT DEFAULT 0;
    DECLARE total_sum DECIMAL(30,4) DEFAULT 0;

    DECLARE cur CURSOR FOR
        SELECT operator, result, status FROM calculations;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

    OPEN cur;

    read_loop: LOOP
        FETCH cur INTO v_op, v_result, v_status;

        IF done = 1 THEN
            LEAVE read_loop;
        END IF;

        SET total_count = total_count + 1;

        IF v_status = 'OK' THEN
            SET success_count = success_count + 1;
            SET total_sum = total_sum + v_result;
        ELSE
            SET error_count = error_count + 1;
        END IF;
    END LOOP;

    CLOSE cur;

    SELECT total_count   AS total_calculations,
           success_count AS successful,
           error_count   AS failed,
           total_sum     AS sum_of_results,
           IF(success_count > 0, ROUND(total_sum / success_count, 4), 0) AS average_result;
END$$

DELIMITER ;

-- ---------- 5. TEST DATA ----------
INSERT INTO calculations (num1, num2, operator) VALUES (10, 5, '+');
INSERT INTO calculations (num1, num2, operator) VALUES (20, 4, '/');
INSERT INTO calculations (num1, num2, operator) VALUES (7, 0, '/');
INSERT INTO calculations (num1, num2, operator) VALUES (9, 3, '^');

SELECT * FROM calculations;
CALL calculation_summary();