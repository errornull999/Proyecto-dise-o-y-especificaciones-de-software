CREATE DATABASE LaCosecha;
USE LaCosecha;

CREATE TABLE inicio_sesion (
id_usuario INT PRIMARY KEY AUTO_INCREMENT,
nombre_usuario VARCHAR(50) NOT NULL UNIQUE,
contrasena VARCHAR(64) NOT NULL,
fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE inventario (
id_producto INT PRIMARY KEY AUTO_INCREMENT,
nombre_producto VARCHAR(100) NOT NULL,
precio DECIMAL(10,2) NOT NULL,
cantidad INT NOT NULL,
unidad VARCHAR(20),
fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE clientes (
id_cliente INT PRIMARY KEY AUTO_INCREMENT,
nombre VARCHAR(100) NOT NULL,
apellido VARCHAR(100) NOT NULL,
telefono VARCHAR(20),
correo VARCHAR(100),
direccion TEXT,
fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE ventas (
id_venta INT PRIMARY KEY AUTO_INCREMENT,
id_cliente INT,
id_usuario INT,
fecha_venta TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
total DECIMAL(10,2) DEFAULT 0,
FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente),
FOREIGN KEY (id_usuario) REFERENCES inicio_sesion(id_usuario)
);

CREATE TABLE detalle_venta (
id_detalle INT PRIMARY KEY AUTO_INCREMENT,
id_venta INT,
id_producto INT,
cantidad INT NOT NULL,
precio_unitario DECIMAL(10,2),
subtotal DECIMAL(10,2) GENERATED ALWAYS AS (cantidad * precio_unitario) STORED,
FOREIGN KEY (id_venta) REFERENCES ventas(id_venta),
FOREIGN KEY (id_producto) REFERENCES inventario(id_producto)
);

CREATE TABLE pedidos (
id_pedido INT PRIMARY KEY AUTO_INCREMENT,
proveedor VARCHAR(100),
fecha_pedido TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
estado VARCHAR(50),
total DECIMAL(10,2) DEFAULT 0
);

CREATE TABLE detalle_pedido (
id_detalle INT PRIMARY KEY AUTO_INCREMENT,
id_pedido INT,
id_producto INT,
cantidad INT NOT NULL,
precio_compra DECIMAL(10,2),
FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido),
FOREIGN KEY (id_producto) REFERENCES inventario(id_producto)
);

CREATE TABLE registros_compra (
id_compra INT PRIMARY KEY AUTO_INCREMENT,
id_pedido INT,
fecha_compra TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
total DECIMAL(10,2),
FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido)
);

DELIMITER $$

CREATE TRIGGER calcular_total_venta
AFTER INSERT ON detalle_venta
FOR EACH ROW
BEGIN
UPDATE ventas
SET total = (
SELECT IFNULL(SUM(subtotal),0)
FROM detalle_venta
WHERE id_venta = NEW.id_venta
)
WHERE id_venta = NEW.id_venta;
END$$

CREATE TRIGGER actualizar_inventario
AFTER INSERT ON detalle_venta
FOR EACH ROW
BEGIN
UPDATE inventario
SET cantidad = cantidad - NEW.cantidad
WHERE id_producto = NEW.id_producto;
END$$

CREATE TRIGGER calcular_total_pedido
AFTER INSERT ON detalle_pedido
FOR EACH ROW
BEGIN
UPDATE pedidos
SET total = (
SELECT IFNULL(SUM(precio_compra),0)
FROM detalle_pedido
WHERE id_pedido = NEW.id_pedido
)
WHERE id_pedido = NEW.id_pedido;
END$$

CREATE TRIGGER asignar_precio_unitario
BEFORE INSERT ON detalle_venta
FOR EACH ROW
BEGIN
SET NEW.precio_unitario = (
SELECT precio
FROM inventario
WHERE id_producto = NEW.id_producto
);
END$$

DELIMITER ;

INSERT INTO inicio_sesion (nombre_usuario, contrasena)
VALUES
('JPerez', 'Jp#2026!xA'),
('RTorres', 'Rt$9920&Ke');

INSERT INTO inventario (nombre_producto, precio, cantidad, unidad)
VALUES
('Tomate', 60.00, 30, 'kg'),
('Manzana', 26.00, 20, 'kg'),
('Aguacate', 48.00, 18, 'kg'),
('Sandía', 20.00, 50, 'kg');

INSERT INTO clientes (nombre, apellido, telefono, correo, direccion)
VALUES
('Carlos', 'Sánchez', '8112345678', 'carlosscz@gmail.com', 'Monterrey'),
('María', 'López', '8187654321', 'marialpz@gmail.com', 'San Nicolás');

INSERT INTO ventas (id_cliente, id_usuario)
VALUES
(1, 1),
(2, 2);

INSERT INTO detalle_venta (id_venta, id_producto, cantidad)
VALUES
(1, 1, 2),
(1, 2, 1),
(2, 4, 4);

INSERT INTO pedidos (proveedor, estado, total)
VALUES
('La Esperanza', 'recibido', 1000.00),
('Huerta El Mirador', 'pendiente', 875.00);

INSERT INTO detalle_pedido (id_pedido, id_producto, cantidad, precio_compra)
VALUES
(1, 1, 50, 450.00),
(1, 3, 10, 150.00),
(1, 4, 20, 400.00),
(2, 2, 20, 475.00),
(2, 3, 20, 400.00);

INSERT INTO registros_compra (id_pedido, total)
VALUES
(1, 1000.00),
(2, 875.00);