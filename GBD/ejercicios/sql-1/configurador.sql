-- Configurador de equipos · GBD 1.º ASIR · modelo propuesto con los datos cargados
-- Crea la base configurador con las tablas del modelo (ver sql-1-configurador.md) y el catálogo
-- del proveedor ya repartido en ellas. Origen de los datos: catalogo-componentes.csv y
-- compatibilidad-chipset.csv.
-- En DBeaver: abrir este fichero en un editor SQL de la conexión y ejecutar como script (Alt+X).

DROP DATABASE IF EXISTS configurador;
CREATE DATABASE configurador CHARACTER SET utf8mb4 COLLATE utf8mb4_spanish_ci;
USE configurador;

CREATE TABLE proveedor (
  id_proveedor  INT AUTO_INCREMENT PRIMARY KEY,
  nombre        VARCHAR(40) NOT NULL UNIQUE,
  telefono      VARCHAR(15) NOT NULL
);

CREATE TABLE componente (
  referencia    VARCHAR(10) PRIMARY KEY,
  tipo          VARCHAR(20) NOT NULL,
  marca         VARCHAR(30) NOT NULL,
  modelo        VARCHAR(60) NOT NULL,
  estado        VARCHAR(20) NOT NULL,
  precio_eur    DECIMAL(7,2) NOT NULL,
  consumo_w     INT NOT NULL DEFAULT 0,
  id_proveedor  INT NOT NULL,
  FOREIGN KEY (id_proveedor) REFERENCES proveedor (id_proveedor)
);

CREATE TABLE familia (
  nombre  VARCHAR(20) PRIMARY KEY,
  socket  VARCHAR(10) NOT NULL
);

CREATE TABLE chipset (
  nombre      VARCHAR(10) PRIMARY KEY,
  fabricante  VARCHAR(10) NOT NULL,
  socket      VARCHAR(10) NOT NULL,
  permite_oc  BOOLEAN NOT NULL
);

CREATE TABLE compatible (
  chipset          VARCHAR(10),
  familia          VARCHAR(20),
  actualizar_bios  BOOLEAN NOT NULL,
  PRIMARY KEY (chipset, familia),
  FOREIGN KEY (chipset) REFERENCES chipset (nombre),
  FOREIGN KEY (familia) REFERENCES familia (nombre)
);

CREATE TABLE cpu (
  referencia   VARCHAR(10) PRIMARY KEY,
  familia      VARCHAR(20) NOT NULL,
  rendimiento  INT NOT NULL,
  FOREIGN KEY (referencia) REFERENCES componente (referencia),
  FOREIGN KEY (familia) REFERENCES familia (nombre)
);

CREATE TABLE placa (
  referencia  VARCHAR(10) PRIMARY KEY,
  chipset     VARCHAR(10) NOT NULL,
  tipo_ram    VARCHAR(5) NOT NULL,
  formato     VARCHAR(5) NOT NULL,
  ranuras_m2  INT NOT NULL,
  FOREIGN KEY (referencia) REFERENCES componente (referencia),
  FOREIGN KEY (chipset) REFERENCES chipset (nombre)
);

CREATE TABLE ram (
  referencia    VARCHAR(10) PRIMARY KEY,
  tipo_ram      VARCHAR(5) NOT NULL,
  capacidad_gb  INT NOT NULL,
  FOREIGN KEY (referencia) REFERENCES componente (referencia)
);

CREATE TABLE grafica (
  referencia   VARCHAR(10) PRIMARY KEY,
  vram_gb      INT NOT NULL,
  rendimiento  INT NOT NULL,
  FOREIGN KEY (referencia) REFERENCES componente (referencia)
);

CREATE TABLE fuente (
  referencia  VARCHAR(10) PRIMARY KEY,
  potencia_w  INT NOT NULL,
  FOREIGN KEY (referencia) REFERENCES componente (referencia)
);

CREATE TABLE almacenamiento (
  referencia    VARCHAR(10) PRIMARY KEY,
  interfaz      VARCHAR(5) NOT NULL,
  capacidad_gb  INT NOT NULL,
  FOREIGN KEY (referencia) REFERENCES componente (referencia)
);

INSERT INTO proveedor (id_proveedor, nombre, telefono) VALUES
  (1, 'Componentes Ebro', '976 112 233'),
  (2, 'InfoHuesca', '974 220 410'),
  (3, 'Segunda Vida Teruel', '978 600 125');

INSERT INTO familia (nombre, socket) VALUES
  ('Core 12.ª', 'LGA1700'),
  ('Core 13.ª', 'LGA1700'),
  ('Core 14.ª', 'LGA1700'),
  ('Core 4.ª', 'LGA1150'),
  ('Core 6.ª', 'LGA1151'),
  ('Core 7.ª', 'LGA1151'),
  ('Core 8.ª', 'LGA1151'),
  ('FX', 'AM3+'),
  ('Ryzen 5000', 'AM4'),
  ('Ryzen 7000', 'AM5'),
  ('Ryzen 9000', 'AM5');

INSERT INTO chipset (nombre, fabricante, socket, permite_oc) VALUES
  ('B450', 'AMD', 'AM4', TRUE),
  ('B550', 'AMD', 'AM4', TRUE),
  ('B650', 'AMD', 'AM5', TRUE),
  ('B760', 'Intel', 'LGA1700', FALSE),
  ('H110', 'Intel', 'LGA1151', FALSE),
  ('H610', 'Intel', 'LGA1700', FALSE),
  ('H81', 'Intel', 'LGA1150', FALSE),
  ('X670E', 'AMD', 'AM5', TRUE),
  ('Z790', 'Intel', 'LGA1700', TRUE);

INSERT INTO compatible (chipset, familia, actualizar_bios) VALUES
  ('B450', 'Ryzen 5000', TRUE),
  ('B550', 'Ryzen 5000', FALSE),
  ('B650', 'Ryzen 7000', FALSE),
  ('B650', 'Ryzen 9000', TRUE),
  ('B760', 'Core 12.ª', FALSE),
  ('B760', 'Core 13.ª', FALSE),
  ('B760', 'Core 14.ª', TRUE),
  ('H110', 'Core 6.ª', FALSE),
  ('H110', 'Core 7.ª', TRUE),
  ('H610', 'Core 12.ª', FALSE),
  ('H610', 'Core 13.ª', TRUE),
  ('H610', 'Core 14.ª', TRUE),
  ('H81', 'Core 4.ª', FALSE),
  ('X670E', 'Ryzen 7000', FALSE),
  ('X670E', 'Ryzen 9000', TRUE),
  ('Z790', 'Core 12.ª', FALSE),
  ('Z790', 'Core 13.ª', FALSE),
  ('Z790', 'Core 14.ª', TRUE);

INSERT INTO componente (referencia, tipo, marca, modelo, estado, precio_eur, consumo_w, id_proveedor) VALUES
  ('CPU-001', 'CPU', 'AMD', 'Ryzen 5 5600', 'nuevo', 95.00, 65, 1),
  ('CPU-002', 'CPU', 'AMD', 'Ryzen 7 5700X', 'nuevo', 140.00, 65, 1),
  ('CPU-003', 'CPU', 'AMD', 'Ryzen 7 5800X3D', 'nuevo', 260.00, 105, 1),
  ('CPU-004', 'CPU', 'AMD', 'Ryzen 5 7600', 'nuevo', 190.00, 65, 1),
  ('CPU-005', 'CPU', 'AMD', 'Ryzen 7 7700X', 'nuevo', 280.00, 105, 2),
  ('CPU-006', 'CPU', 'AMD', 'Ryzen 7 7800X3D', 'nuevo', 380.00, 120, 2),
  ('CPU-007', 'CPU', 'AMD', 'Ryzen 9 7950X', 'nuevo', 520.00, 170, 2),
  ('CPU-008', 'CPU', 'Intel', 'Core i3-12100F', 'nuevo', 80.00, 58, 1),
  ('CPU-009', 'CPU', 'Intel', 'Core i5-12400F', 'nuevo', 115.00, 65, 1),
  ('CPU-010', 'CPU', 'Intel', 'Core i5-13600K', 'nuevo', 290.00, 125, 2),
  ('CPU-011', 'CPU', 'Intel', 'Core i7-14700K', 'nuevo', 400.00, 125, 2),
  ('CPU-012', 'CPU', 'Intel', 'Core i5-4590', 'reacondicionado', 15.00, 84, 3),
  ('CPU-013', 'CPU', 'Intel', 'Core i7-4790', 'reacondicionado', 30.00, 84, 3),
  ('CPU-014', 'CPU', 'Intel', 'Core i5-6500', 'reacondicionado', 20.00, 65, 3),
  ('CPU-015', 'CPU', 'AMD', 'FX-8350', 'reacondicionado', 20.00, 125, 3),
  ('CPU-016', 'CPU', 'AMD', 'Ryzen 5 5500', 'nuevo', 75.00, 65, 1),
  ('CPU-017', 'CPU', 'AMD', 'Ryzen 5 9600X', 'nuevo', 280.00, 65, 2),
  ('CPU-018', 'CPU', 'Intel', 'Core i5-14400F', 'nuevo', 170.00, 65, 1),
  ('CPU-019', 'CPU', 'Intel', 'Core i5-7500', 'reacondicionado', 25.00, 65, 3),
  ('CPU-020', 'CPU', 'Intel', 'Core i5-8400', 'reacondicionado', 35.00, 65, 3),
  ('FUE-001', 'Fuente', 'Tacens', 'Radix ECO 450 W', 'nuevo', 35.00, 0, 1),
  ('FUE-002', 'Fuente', 'Corsair', 'CV550 550 W', 'nuevo', 55.00, 0, 1),
  ('FUE-003', 'Fuente', 'Corsair', 'CX650 650 W', 'nuevo', 70.00, 0, 1),
  ('FUE-004', 'Fuente', 'Seasonic', 'Focus GX-750 750 W', 'nuevo', 110.00, 0, 2),
  ('FUE-005', 'Fuente', 'be quiet!', 'Pure Power 12 M 850 W', 'nuevo', 130.00, 0, 2),
  ('FUE-006', 'Fuente', 'Corsair', 'RM1000e 1000 W', 'nuevo', 165.00, 0, 2),
  ('FUE-007', 'Fuente', 'Genérica', 'ATX 400 W', 'reacondicionado', 10.00, 0, 3),
  ('GPU-001', 'Gráfica', 'ASUS', 'GeForce RTX 3050 8 GB', 'nuevo', 220.00, 130, 1),
  ('GPU-002', 'Gráfica', 'MSI', 'GeForce RTX 4060 8 GB', 'nuevo', 300.00, 115, 1),
  ('GPU-003', 'Gráfica', 'Gigabyte', 'GeForce RTX 4060 Ti 8 GB', 'nuevo', 400.00, 160, 2),
  ('GPU-004', 'Gráfica', 'ASUS', 'GeForce RTX 4070 SUPER 12 GB', 'nuevo', 620.00, 220, 2),
  ('GPU-005', 'Gráfica', 'MSI', 'GeForce RTX 4080 SUPER 16 GB', 'nuevo', 1050.00, 320, 2),
  ('GPU-006', 'Gráfica', 'Sapphire', 'Radeon RX 7600 8 GB', 'nuevo', 270.00, 165, 1),
  ('GPU-007', 'Gráfica', 'PowerColor', 'Radeon RX 7800 XT 16 GB', 'nuevo', 500.00, 263, 2),
  ('GPU-008', 'Gráfica', 'Sapphire', 'Radeon RX 7900 XTX 24 GB', 'nuevo', 950.00, 355, 2),
  ('GPU-009', 'Gráfica', 'Gigabyte', 'GeForce GTX 1050 Ti 4 GB', 'reacondicionado', 60.00, 75, 3),
  ('PLA-001', 'Placa base', 'MSI', 'B550-A PRO', 'nuevo', 120.00, 40, 1),
  ('PLA-002', 'Placa base', 'ASUS', 'PRIME B450M-A II', 'nuevo', 75.00, 35, 1),
  ('PLA-003', 'Placa base', 'Gigabyte', 'B650M DS3H', 'nuevo', 140.00, 40, 2),
  ('PLA-004', 'Placa base', 'ASUS', 'TUF GAMING B650-PLUS', 'nuevo', 190.00, 45, 2),
  ('PLA-005', 'Placa base', 'MSI', 'PRO B760M-A DDR4', 'nuevo', 130.00, 40, 1),
  ('PLA-006', 'Placa base', 'ASUS', 'PRIME Z790-P', 'nuevo', 200.00, 50, 2),
  ('PLA-007', 'Placa base', 'Gigabyte', 'H610M S2H', 'nuevo', 85.00, 35, 1),
  ('PLA-008', 'Placa base', 'ASUS', 'H81M-K', 'reacondicionado', 25.00, 30, 3),
  ('PLA-009', 'Placa base', 'Gigabyte', 'H110M-S2H', 'reacondicionado', 30.00, 30, 3),
  ('PLA-010', 'Placa base', 'MSI', 'MAG X670E TOMAHAWK', 'nuevo', 300.00, 50, 2),
  ('RAM-001', 'RAM', 'Kingston', 'FURY Beast 2x8 GB DDR4-3200', 'nuevo', 45.00, 6, 1),
  ('RAM-002', 'RAM', 'Corsair', 'Vengeance LPX 2x16 GB DDR4-3200', 'nuevo', 75.00, 6, 1),
  ('RAM-003', 'RAM', 'G.Skill', 'Flare X5 2x8 GB DDR5-5600', 'nuevo', 60.00, 8, 2),
  ('RAM-004', 'RAM', 'Kingston', 'FURY Beast 2x16 GB DDR5-6000', 'nuevo', 105.00, 8, 2),
  ('RAM-005', 'RAM', 'Corsair', 'Vengeance 2x32 GB DDR5-5600', 'nuevo', 190.00, 10, 2),
  ('RAM-006', 'RAM', 'Kingston', 'ValueRAM 2x4 GB DDR3-1600', 'reacondicionado', 8.00, 5, 3),
  ('RAM-007', 'RAM', 'Crucial', '2x8 GB DDR3-1600', 'reacondicionado', 15.00, 5, 3),
  ('SSD-001', 'Almacenamiento', 'Crucial', 'BX500 480 GB SATA', 'nuevo', 30.00, 4, 1),
  ('SSD-002', 'Almacenamiento', 'Kingston', 'NV2 500 GB NVMe', 'nuevo', 35.00, 5, 1),
  ('SSD-003', 'Almacenamiento', 'Samsung', '980 1 TB NVMe', 'nuevo', 75.00, 6, 2),
  ('SSD-004', 'Almacenamiento', 'WD', 'Black SN850X 2 TB NVMe', 'nuevo', 160.00, 7, 2),
  ('SSD-005', 'Almacenamiento', 'Seagate', 'Barracuda 500 GB HDD', 'reacondicionado', 10.00, 6, 3);

INSERT INTO cpu (referencia, familia, rendimiento) VALUES
  ('CPU-001', 'Ryzen 5000', 100),
  ('CPU-002', 'Ryzen 5000', 125),
  ('CPU-003', 'Ryzen 5000', 145),
  ('CPU-004', 'Ryzen 7000', 135),
  ('CPU-005', 'Ryzen 7000', 165),
  ('CPU-006', 'Ryzen 7000', 190),
  ('CPU-007', 'Ryzen 7000', 240),
  ('CPU-008', 'Core 12.ª', 75),
  ('CPU-009', 'Core 12.ª', 105),
  ('CPU-010', 'Core 13.ª', 170),
  ('CPU-011', 'Core 14.ª', 210),
  ('CPU-012', 'Core 4.ª', 40),
  ('CPU-013', 'Core 4.ª', 50),
  ('CPU-014', 'Core 6.ª', 45),
  ('CPU-015', 'FX', 35),
  ('CPU-016', 'Ryzen 5000', 85),
  ('CPU-017', 'Ryzen 9000', 160),
  ('CPU-018', 'Core 14.ª', 140),
  ('CPU-019', 'Core 7.ª', 50),
  ('CPU-020', 'Core 8.ª', 60);

INSERT INTO placa (referencia, chipset, tipo_ram, formato, ranuras_m2) VALUES
  ('PLA-001', 'B550', 'DDR4', 'ATX', 2),
  ('PLA-002', 'B450', 'DDR4', 'mATX', 1),
  ('PLA-003', 'B650', 'DDR5', 'mATX', 2),
  ('PLA-004', 'B650', 'DDR5', 'ATX', 3),
  ('PLA-005', 'B760', 'DDR4', 'mATX', 2),
  ('PLA-006', 'Z790', 'DDR5', 'ATX', 3),
  ('PLA-007', 'H610', 'DDR4', 'mATX', 1),
  ('PLA-008', 'H81', 'DDR3', 'mATX', 0),
  ('PLA-009', 'H110', 'DDR4', 'mATX', 0),
  ('PLA-010', 'X670E', 'DDR5', 'ATX', 4);

INSERT INTO ram (referencia, tipo_ram, capacidad_gb) VALUES
  ('RAM-001', 'DDR4', 16),
  ('RAM-002', 'DDR4', 32),
  ('RAM-003', 'DDR5', 16),
  ('RAM-004', 'DDR5', 32),
  ('RAM-005', 'DDR5', 64),
  ('RAM-006', 'DDR3', 8),
  ('RAM-007', 'DDR3', 16);

INSERT INTO grafica (referencia, vram_gb, rendimiento) VALUES
  ('GPU-001', 8, 60),
  ('GPU-002', 8, 100),
  ('GPU-003', 8, 120),
  ('GPU-004', 12, 165),
  ('GPU-005', 16, 225),
  ('GPU-006', 8, 105),
  ('GPU-007', 16, 160),
  ('GPU-008', 24, 215),
  ('GPU-009', 4, 25);

INSERT INTO fuente (referencia, potencia_w) VALUES
  ('FUE-001', 450),
  ('FUE-002', 550),
  ('FUE-003', 650),
  ('FUE-004', 750),
  ('FUE-005', 850),
  ('FUE-006', 1000),
  ('FUE-007', 400);

INSERT INTO almacenamiento (referencia, interfaz, capacidad_gb) VALUES
  ('SSD-001', 'SATA', 480),
  ('SSD-002', 'NVMe', 500),
  ('SSD-003', 'NVMe', 1000),
  ('SSD-004', 'NVMe', 2000),
  ('SSD-005', 'SATA', 500);

-- Comprobación · 3 proveedores, 11 familias, 9 chipsets, 18 compatibles, 58 componentes
SELECT (SELECT COUNT(*) FROM proveedor) AS proveedores, (SELECT COUNT(*) FROM familia) AS familias,
       (SELECT COUNT(*) FROM chipset) AS chipsets, (SELECT COUNT(*) FROM compatible) AS compatibles,
       (SELECT COUNT(*) FROM componente) AS componentes;
