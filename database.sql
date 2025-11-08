CREATE DATABASE skill_exchange;
USE skill_exchange;

CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE skills (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    skill_name VARCHAR(100) NOT NULL,
    skill_type ENUM('teach', 'learn') NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

INSERT INTO users (username, password, email) VALUES
('john', 'pass123', 'john@email.com'),
('jane', 'pass123', 'jane@email.com');

INSERT INTO skills (user_id, skill_name, skill_type) VALUES
(1, 'Java', 'teach'), (1, 'Photoshop', 'learn'),
(2, 'Photoshop', 'teach'), (2, 'Java', 'learn');