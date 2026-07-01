-- Esquema relacional de ACME (probado en SQLiteOnline; equivalente en Amazon RDS/MySQL)
CREATE TABLE usuarios (
  id        INTEGER PRIMARY KEY,
  nombre    TEXT NOT NULL,
  correo    TEXT NOT NULL UNIQUE,
  password  TEXT NOT NULL
);

CREATE TABLE productos (
  id      INTEGER PRIMARY KEY,
  nombre  TEXT NOT NULL,
  precio  REAL NOT NULL,
  stock   INTEGER NOT NULL
);

CREATE TABLE pedidos (
  id          INTEGER PRIMARY KEY,
  usuario_id  INTEGER NOT NULL,
  fecha       TEXT NOT NULL,
  monto_total REAL NOT NULL,
  FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
);

-- 1) Alta de datos de ejemplo
INSERT INTO usuarios VALUES (1,'Ana Perez','ana@acme.cl','***');
INSERT INTO productos VALUES (1,'Licencia Pro',49990,8);
INSERT INTO pedidos  VALUES (1,1,'2026-06-01',49990);

-- 2) Pedidos con el nombre del usuario (JOIN)
SELECT p.id, u.nombre, p.fecha, p.monto_total
FROM pedidos p JOIN usuarios u ON u.id = p.usuario_id;

-- 3) Total facturado por usuario (agregacion)
SELECT u.nombre, SUM(p.monto_total) AS total
FROM usuarios u JOIN pedidos p ON p.usuario_id = u.id
GROUP BY u.nombre ORDER BY total DESC;

-- 4) Productos con stock bajo (filtro)
SELECT nombre, stock FROM productos WHERE stock < 10;

-- 5) Pedidos en un rango de fechas
SELECT * FROM pedidos
WHERE fecha BETWEEN '2026-06-01' AND '2026-06-30';
