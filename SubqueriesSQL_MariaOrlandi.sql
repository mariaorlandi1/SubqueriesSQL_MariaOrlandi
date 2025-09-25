USE w3schools;
 
SELECT COUNT(DISTINCT o.customer_id) AS clientes_con_shipped
FROM orders o
WHERE o.status = 'Shipped';
 
SELECT c.customer_name, o.order_id, o.order_date, o.status,
       CONCAT(e.first_name, ' ', e.last_name) AS empleado
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
LEFT JOIN employees e ON o.employee_id = e.employee_id;
 
SELECT c.customer_name, COUNT(o.order_id) AS total_pedidos
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id
HAVING COUNT(o.order_id) > 3;
 
SELECT c.customer_name, COUNT(o.order_id) AS total_pedidos
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id;

USE AppleDB;
-- 1) Subquery: clientes que han realizado al menos una venta
SELECT c.cliente_id, c.nombre
FROM clientes c
WHERE EXISTS (
  SELECT 1
  FROM ventas v
  WHERE v.cliente_id = c.cliente_id
);
-- 2. Subquery en FROM: total de compras por cliente y producto en el último mes
SELECT t.cliente_id,
       t.producto_id,
       t.cant_total,
       t.importe_total
FROM (
  SELECT v.cliente_id,
         v.producto_id,
         SUM(v.cantidad)                       AS cant_total,
         SUM(v.cantidad * p.precio)            AS importe_total
  FROM ventas v
  JOIN productos p ON p.producto_id = v.producto_id
  WHERE v.fecha_venta BETWEEN '2024-10-01' AND '2024-10-31'
  GROUP BY v.cliente_id, v.producto_id
) AS t
ORDER BY t.cliente_id, t.producto_id;
-- 3a. Con 1 JOIN (mostrando cliente_id)
SELECT DISTINCT v.cliente_id
FROM ventas v
JOIN productos p ON p.producto_id = v.producto_id
WHERE p.categoria = 'Electrónica'
ORDER BY v.cliente_id;
-- 3b. Con 2 JOINs mostrando el nombre del cliente
SELECT DISTINCT c.cliente_id, c.nombre
FROM ventas v
JOIN productos p ON p.producto_id = v.producto_id
JOIN clientes  c ON c.cliente_id = v.cliente_id
WHERE p.categoria = 'Electrónica'
ORDER BY c.cliente_id;
-- 3c. con subquery
SELECT c.cliente_id, c.nombre
FROM clientes c
WHERE c.cliente_id IN (
  SELECT v.cliente_id
  FROM ventas v
  JOIN productos p ON p.producto_id = v.producto_id
  WHERE p.categoria = 'Electrónica'
)
ORDER BY c.cliente_id;
-- 4. Promedio global (solo productos que tuvieron ventas)
SELECT AVG(p.precio) AS precio_promedio_vendido
FROM productos p
WHERE EXISTS (
  SELECT 1
  FROM ventas v
  WHERE v.producto_id = p.producto_id
);
-- (Opcional) Promedio por categoría (solo categorías con ventas)
SELECT p.categoria,
       AVG(p.precio) AS precio_promedio_vendido
FROM productos p
WHERE EXISTS (
  SELECT 1
  FROM ventas v
  WHERE v.producto_id = p.producto_id
)
GROUP BY p.categoria
ORDER BY p.categoria;