
CREATE TABLE IF NOT EXISTS animales (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    especie VARCHAR(50) NOT NULL
);

INSERT INTO animales (nombre, especie) VALUES
('Toby', 'Perro'),
('Luna', 'Gato'),
('Max', 'Perro');
