-- Schema and sample data for person-sample-webapp (MySQL 8.0+ / 9.x).
-- Drops and recreates the `crud` database.
--
-- The app has its own account, `person` (see WEB-INF/jdbc.properties). Create it once as root.
-- Choose a password (openssl rand -hex 24) and put the same value in .env (copy .env.example):
--   CREATE USER 'person'@'%' IDENTIFIED BY '<password>' REQUIRE SSL;
--   GRANT ALL PRIVILEGES ON crud.* TO 'person'@'%';
--
-- '%' rather than 'localhost': connections into the MySQL container arrive from Docker's network.

DROP DATABASE IF EXISTS crud;
CREATE DATABASE crud CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE crud;

CREATE TABLE tbl_person
(
    id     BIGINT AUTO_INCREMENT PRIMARY KEY,
    name   VARCHAR(50),
    gender CHAR(1),
    dob    DATE
);

INSERT INTO tbl_person (name, gender, dob)
VALUES ('henrihnr', 'm', '1985-09-09'),
       ('name_001', 'm', '1990-01-01'),
       ('name_002', 'f', '2000-01-01'),
       ('name_003', 'm', '2000-02-02'),
       ('name_005', 'm', '2000-04-04'),
       ('name_006', 'f', '2000-05-05'),
       ('name_007', 'm', '2000-06-06'),
       ('name_008', 'f', '2000-07-07'),
       ('name_009', 'm', '2000-08-08'),
       ('name_010', 'f', '2000-09-09'),
       ('name_011', 'm', '2000-10-10'),
       ('name_012', 'f', '2000-11-11'),
       ('name_013', 'm', '2000-12-12'),
       ('name_014', 'f', '2001-01-01'),
       ('name_015', 'm', '2001-02-02'),
       ('name_016', 'm', '2001-03-03'),
       ('name_017', 'm', '2001-04-04'),
       ('name_018', 'm', '2001-05-05'),
       ('name_019', 'm', '2001-06-06'),
       ('name_020', 'm', '2001-07-07'),
       ('name_021', 'm', '2001-08-08'),
       ('name_022', 'm', '2001-09-09'),
       ('name_023', 'm', '2001-10-10'),
       ('name_024', 'm', '2001-11-11'),
       ('name_025', 'm', '2001-12-12');
