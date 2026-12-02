CREATE TABLE categorias (
    id_categoria SERIAL PRIMARY KEY,
    nombre_categoria VARCHAR(100) NOT NULL
);

CREATE TABLE productos (
    id_producto SERIAL PRIMARY KEY,
    nombre_producto VARCHAR(100) NOT NULL,
    precio NUMERIC(10,2) NOT NULL,
    id_categoria INT REFERENCES categorias(id_categoria)
);

CREATE TABLE ventas (
    id_venta SERIAL PRIMARY KEY,
    id_producto INT REFERENCES productos(id_producto),
    cantidad INT NOT NULL,
    monto NUMERIC(10,2) NOT NULL,
    fecha DATE NOT NULL
);

INSERT INTO categorias (nombre_categoria)
VALUES
('Tecnología'),
('Hogar'),
('Deportes');

INSERT INTO productos (nombre_producto, precio, id_categoria)
VALUES
('Notebook', 1200, 1),
('Mouse', 25, 1),
('Licuadora', 80, 2),
('Aspiradora', 150, 2),
('Bicicleta', 500, 3),
('Pelota', 30, 3);

INSERT INTO ventas (id_producto, cantidad, monto, fecha)
VALUES
-- Enero
(1, 5, 6000, '2026-01-05'),
(2, 20, 500, '2026-01-10'),
(3, 10, 800, '2026-01-12'),
(4, 8, 1200, '2026-01-15'),
(5, 4, 2000, '2026-01-20'),
(6, 30, 900, '2026-01-25'),
-- Febrero
(1, 3, 3600, '2026-02-05'),
(2, 40, 1000, '2026-02-10'),
(3, 20, 1600, '2026-02-12'),
(4, 15, 2250, '2026-02-15'),
(5, 10, 5000, '2026-02-20'),
(6, 50, 1500, '2026-02-25'),
-- Marzo
(1, 8, 9600, '2026-03-05'),
(2, 60, 1500, '2026-03-10'),
(3, 30, 2400, '2026-03-12'),
(4, 20, 3000, '2026-03-15'),
(5, 6, 3000, '2026-03-20'),
(6, 40, 1200, '2026-03-25');

-- 1) Se calcula el total de ventas por año/mes y categoria.
WITH ventas_mensuales AS (
	SELECT
		  DATE_TRUNC('month', v.fecha) AS mes,
		  c.nombre_categoria AS categoria,
		  SUM(v.monto) AS total_ventas
	FROM ventas AS v
	INNER JOIN productos AS p
	ON v.id_producto = p.id_producto
	INNER JOIN categorias AS c
	ON p.id_categoria = c.id_categoria
	GROUP BY DATE_TRUNC('month', v.fecha), c.nombre_categoria	
),

-- 2) Se calcula el ranking mensual y ventas acumuladas por categoria
metricas_ventana AS (
	SELECT 
		  mes,
		  categoria,
		  total_ventas,
		  RANK () OVER (    --- ranking de las categorias mas vendidas por cada mes
				PARTITION BY mes
				ORDER BY total_ventas DESC 
		  )AS ranking,
		  SUM(total_ventas) OVER( -- total acumulado de ventas por categoría.
		  	    PARTITION BY categoria 
				ORDER BY mes
		  ) AS total_acumulado
	FROM ventas_mensuales		  
)

-- 3) Se compara las ventas mensuales con el promedio de ventas de cada categoria 
-- Si las ventas igualan o superan el promedio se considera un mes exitoso.
SELECT 
	mes,
	categoria,
	total_ventas,
	ranking,
	total_acumulado,
	CASE 
		WHEN total_ventas >= AVG(total_ventas) OVER( 
			PARTITION BY categoria
		)THEN 'Exitoso'
		ELSE 'Bajo el promedio'
	END AS comparacion 
FROM metricas_ventana
ORDER BY mes, ranking;
	
		
