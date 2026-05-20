DROP DATABASE final_review;
CREATE DATABASE final_review;
USE final_review;

CREATE TABLE teams (
	team_id INT PRIMARY KEY AUTO_INCREMENT,
    team_name VARCHAR(100) NOT NULL,
    hq_country VARCHAR(50) NOT NULL,
    budget_cap DECIMAL(15,2) NOT NULL,
    current_rank INT DEFAULT 0
);

CREATE TABLE drivers (
	driver_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    driver_number INT NOT NULL UNIQUE,
    nationality VARCHAR(50) NOT NULL,
    annual_salary DECIMAL(12,2) NOT NULL,
    team_id INT,
    
    FOREIGN KEY (team_id) REFERENCES teams(team_id)
);


CREATE TABLE constructors_championship (
	championship_id INT PRIMARY KEY AUTO_INCREMENT,
    season_year YEAR NOT NULL,
    team_id INT,
    total_points DECIMAL(5,1) DEFAULT 0.0,
    
    FOREIGN KEY (team_id) REFERENCES teams(team_id)
);

CREATE TABLE races (
	race_id INT PRIMARY KEY AUTO_INCREMENT,
    race_name VARCHAR(100) NOT NULL,
    circuit_name VARCHAR(100) NOT NULL,
    race_date DATETIME NOT NULL,
    race_status VARCHAR(30) DEFAULT 'Scheduled'
);

CREATE TABLE race_results (
	result_id INT PRIMARY KEY AUTO_INCREMENT,
    driver_id INT,
    race_id INT,
    grid_position INT NOT NULL,
    finish_position INT,
    points_earned DECIMAL(4,1) DEFAULT 0.0,
    fastest_lap_speed DECIMAL(5,2) DEFAULT 0.00,
    
    FOREIGN KEY (driver_id) REFERENCES drivers(driver_id),
    FOREIGN KEY (race_id) REFERENCES races(race_id)
);

INSERT INTO teams(team_name, hq_country, budget_cap, current_rank)
VALUES 
('Red Bull Racing', 'Austria', 145000000.00, 1),
('Meredes', 'Germany', 145000000.00, 2),
('Ferrari', 'Italy', 145000000.00, 3),
('McLaren', 'UK', 145000000.00, 4),
('Aston Martin', 'UK', 145000000.00, 5);

INSERT INTO drivers(full_name, driver_number, nationality, annual_salary, team_id)
VALUES
('Max Verstappen', 1, 'Netherlands', 50000000.00, 1),
('Lewis Hamilton', 44, 'UK', 55000000.00, 2),
('Charles Leclerc', 16, 'Monaco', 25000000.00, 3),
('Lando Norris', 4, 'UK', 20000000.00, 4),
('Fernando Alonso', 14, 'Spain', 15000000.00, 5);


INSERT INTO constructors_championship (season_year, team_id, total_points)
VALUES
(2026, 1, 250.5),
(2026, 2, 200.0),
(2026, 3, 180.5),
(2026, 4, 150.0),
(2026, 5, 120.0);

INSERT INTO races (race_name, circuit_name, race_date, race_status)
VALUES
('Bahrain GP', 'Sakhir Circuit', '2026-03-15 15:00:00', 'Finished'),
('Monaco GP', 'Monte Carlo Circuit', '2026-05-24 14:00:00', 'Finished'),
('Silverstone GP', 'Silverstone Circuit', '2026-07-12 15:00:00', 'Scheduled'),
('Suzuka GP', 'Suzuka Circuit', '2026-10-04 14:00:00', 'Scheduled'),
('Monza GP', 'Monza Circuit', '2026-09-06 15:00:00', 'Scheduled');

INSERT INTO race_results (driver_id, race_id, grid_position, finish_position, points_earned, fastest_lap_speed)
VALUES
(1, 1, 1, 1, 25.0, 241.50), 
(2, 1, 2, 2, 18.0, 239.80), 
(3, 1, 4, NULL, 0.0, 0.0),  
(4, 1, 5, 4, 12.0, 240.20),
(5, 1, 3, 3, 15.0, 238.00);

-- PHẦN 2:
-- CÂU 1-- 
SET SQL_SAFE_UPDATES = 0;
UPDATE drivers d
INNER JOIN race_results r
ON r.driver_id = d.driver_id
SET annual_salary = annual_salary * 1.1
WHERE nationality = 'British'
AND points_earned > 15.0;

-- CÂU 2:
DELETE FROM race_results
WHERE finish_position > 20;


-- PHẦN 3: TRUY VẤN CƠ BẢN
-- CÂU 1: 
SELECT full_name, driver_number, nationality
FROM drivers
WHERE (annual_salary > 20) OR  nationality = 'Dutch';

-- câu 2: 
SELECT team_name, hq_country
FROM teams
WHERE (current_rank BETWEEN 1 AND 3)
AND hq_country LIKE 'M%' OR hq_country LIKE 'G%';

-- CÂU 3:

SELECT race_id , race_name, race_date
FROM races
ORDER BY race_date DESC
LIMIT 2 OFFSET 2;

-- PHẦN 4: TRUY VẤN NÂNG CAO
-- CÂU 1: 
SELECT d.full_name, t.team_name, cc.total_points, rr.fastest_lap_speed
FROM drivers AS d
INNER JOIN teams AS t
ON t.team_id = d.team_id
INNER JOIN constructors_championship AS cc
ON cc.team_id = t.team_id
INNER JOIN race_results AS rr
ON rr.driver_id = d.driver_id;

-- CÂU 2;
SELECT t.team_name, SUM(rr.points_earned) AS Total_score
FROM teams AS t
INNER JOIN drivers AS d
ON d.team_id = t.team_id
INNER JOIN race_results AS rr
ON rr.driver_id = d.driver_id
GROUP BY t.team_name
HAVING Total_score > 50;


-- CÂU 3:
SELECT driver_id, full_name, annual_salary
FROM drivers
WHERE annual_salary = (SELECT MAX(annual_salary) FROM drivers);

-- PHẦN 6: 
-- CÂU 1:
DELIMITER //
CREATE TRIGGER after_race_bonus
AFTER INSERT ON race_results
FOR EACH ROW
	BEGIN
		IF NEW.points_earned > 25 THEN
        UPDATE drivers
        SET annual_salary = annual_salary + 50000
        WHERE driver_id = NEW.driver_id;
        END IF;
    END //
DELIMITER ;

INSERT INTO race_results(driver_id, race_id, grid_position, finish_position, points_earned, fastest_lap_speed)
VALUES (1,1,3,1,26.0,241.50);

-- CÂU 2:
DELIMITER //
CREATE TRIGGER after_update_races
AFTER UPDATE ON races
FOR EACH ROW
	BEGIN 
		DECLARE v_team_id INT;
        IF NEW.race_status = 'Finished' THEN
			SELECT d.team_id
			INTO v_team_id
            FROM drivers d
            INNER JOIN race_results rr
            ON rr.driver_id = d.driver_id
            WHERE rr.race_id = OLD.race_id
            AND rr.finish_position = 1
            LIMIT 1;
            
            UPDATE constructors_championship
            SET total_points = total_points + 10
            WHERE team_id = v_team_id;
		END IF;
    END //
DELIMITER ;

DROP TRIGGER after_update_races;

UPDATE races 
SET race_status = 'Finished'
WHERE race_id = 7;



-- PHẦN 7:
-- Câu 1: 
DELIMITER //

CREATE PROCEDURE proc_evaluate_driver (IN p_driver_id INT)
BEGIN 
	DECLARE v_points_earned DECIMAL(4,1);
    
    SELECT SUM(points_earned)
    INTO v_points_earned
    FROM race_results
    WHERE driver_id = p_driver_id;
    
    IF v_points_earned > 100 THEN 
    SELECT 'World Champion Class' AS MESSAGE;
    ELSEIF v_points_earned BETWEEN 50 AND 100 THEN
    SELECT 'Podium Contender' AS MESSAGE;
    ELSE 
	SELECT 'Midfield Driver' AS MESSAGE;
    END IF;
END //
DELIMITER ;

CALL proc_evaluate_driver(5);

-- CÂU 2

CREATE TABLE IF NOT EXISTS driver_transfer_history(
    transfer_id INT AUTO_INCREMENT PRIMARY KEY,
    driver_id INT,
    old_team_id INT,
    new_team_id INT,
    transfer_date DATETIME
);

DELIMITER //

CREATE PROCEDURE proc_transfer_driver (IN p_driver_id INT, IN p_team_id INT )
BEGIN 
	DECLARE v_annual_salary DECIMAL(12,2);
	DECLARE v_budget_cap DECIMAL(12,2);
    DECLARE v_old_team_id INT;
    DECLARE v_driver_count INT;
    DECLARE v_team_count INT;
	START TRANSACTION;
		SELECT COUNT(*)
        INTO v_driver_count
        FROM drivers
        WHERE driver_id = p_driver_id;
        IF v_driver_count = 0 THEN 
			ROLLBACK;
            SELECT'TAY ĐUA KO TỒN TẠI !' AS MESSAGE;
		END IF;
        
        SELECT COUNT(*)
        INTO v_team_count 
        FROM teams
        WHERE team_id = p_team_id;
        IF v_team_count = 0 THEN 
			ROLLBACK;
            SELECT'ĐỘI ĐUA KO TỒN TẠI!' AS MESSAGE;
		END IF ;
        
		SELECT annual_salary,team_id
        INTO v_annual_salary , v_old_team_id
        FROM drivers
        WHERE driver_id = p_driver_id;
        
        SELECT budget_cap
        INTO v_budget_cap
        FROM teams
        WHERE team_id = p_team_id;
        
        IF v_annual_salary > v_budget_cap THEN 
			ROLLBACK;
			SELECT'VƯỢT QUA MỨC LƯƠNG TRẦN !' AS MESSAGE;

		ELSE 
        
			UPDATE drivers
			SET team_id = p_team_id
			WHERE driver_id = p_driver_id;
			            
            INSERT INTO driver_transfer_history(driver_id, old_team_id, new_team_id, transfer_date)
                VALUES( p_driver_id, v_old_team_id, p_team_id, NOW());
            COMMIT;
            SELECT'GIAO DỊCH HOÀN TẤT!' AS MESSAGE;
		END IF;
	
END //

DELIMITER ;
DROP PROCEDURE proc_transfer_driver;
CALL proc_transfer_driver(1, 3);