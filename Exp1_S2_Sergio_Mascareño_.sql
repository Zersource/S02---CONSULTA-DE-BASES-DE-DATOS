-- ================================================================
-- PROYECTO: ShiverSale - Consultas con Funciones SQL
-- SEMANA: 2 
-- ACTIVIDAD: Creando consultas utilizando funciones SQL
-- ================================================================
-- Empresa: ShiverSale (PYME chilena de venta de calzados)
-- ================================================================

-- ================================================================
-- CASO 1: ANÁLISIS DE FACTURAS
-- ================================================================
-- Objetivo: Clasificación de ventas para módulo contable
-- Tabla: FACTURA
-- Filtro: Facturas del año anterior al año de ejecución
-- ================================================================

SELECT 
    LPAD(TO_CHAR(rut_cliente), 10, '0') AS "RUT CLIENTE",
    TO_CHAR(fecha_factura, 'DD/MM/YYYY') AS "FECHA FACTURA",
    TO_CHAR(monto_neto, '999,999,999') AS "MONTO NETO",
    CASE 
        WHEN monto_neto BETWEEN 0 AND 50000 THEN 'Bajo'
        WHEN monto_neto BETWEEN 50001 AND 100000 THEN 'Medio'
        WHEN monto_neto > 100000 THEN 'Alto'
    END AS "CLASIFICACION MONTO",
    CASE codigo_forma_pago
        WHEN 1 THEN 'EFECTIVO'
        WHEN 2 THEN 'TARJETA DEBITO'
        WHEN 3 THEN 'TARJETA CREDITO'
        ELSE 'CHEQUE'
    END AS "FORMA PAGO"
FROM factura
WHERE EXTRACT(YEAR FROM fecha_factura) = EXTRACT(YEAR FROM SYSDATE) - 1
ORDER BY fecha_factura DESC, monto_neto DESC;

-- ================================================================
-- CASO 2: CLASIFICACIÓN DE CLIENTES
-- ================================================================
-- Objetivo: Reporte de clientes con categorización de crédito
-- Tabla: CLIENTE
-- Filtro: Estado 'A' y crédito mayor a 0
-- ================================================================

SELECT 
    LPAD(TO_CHAR(rut), 10, '0') AS "RUT",
    UPPER(nombre) AS "NOMBRE CLIENTE",
    TO_CHAR(monto_credito, '999,999,999') AS "CREDITO",
    TO_CHAR(monto_deuda, '999,999,999') AS "DEUDA",
    CASE 
        WHEN monto_deuda IS NULL OR monto_credito IS NULL OR monto_credito = 0 THEN 'Sin datos'
        WHEN (monto_deuda / monto_credito) * 100 <= 50 THEN 'Normal'
        WHEN (monto_deuda / monto_credito) * 100 BETWEEN 51 AND 80 THEN 'Observación'
        WHEN (monto_deuda / monto_credito) * 100 > 80 THEN 'Crítico'
    END AS "ESTADO CREDITO",
    NVL(TO_CHAR(fono), 'Teléfono no registrado') AS "TELEFONO"
FROM cliente
WHERE estado = 'A' AND monto_credito > 0
ORDER BY nombre ASC;

-- ================================================================
-- CASO 3: STOCK DE PRODUCTOS
-- ================================================================
-- Objetivo: Reporte de productos con alertas de stock y rentabilidad
-- Tabla: PRODUCTO
-- Filtro: Productos con "zapato" en descripción y procedencia 'i'
-- Variables: TIPOCAMBIO_DOLAR, UMBRAL_BAJO, UMBRAL_ALTO
-- ================================================================

-- Definición de variables de sustitución
ACCEPT TIPOCAMBIO_DOLAR PROMPT 'Ingrese tipo de cambio USD a CLP: '
ACCEPT UMBRAL_BAJO PROMPT 'Ingrese umbral de stock bajo: '
ACCEPT UMBRAL_ALTO PROMPT 'Ingrese umbral de stock alto: '

SELECT 
    id_producto AS "ID PRODUCTO",
    UPPER(descripcion) AS "DESCRIPCION",
    NVL(TO_CHAR(valor_compra_usd, '999.99'), 'Sin registro') AS "VALOR COMPRA USD",
    CASE 
        WHEN valor_compra_usd IS NOT NULL THEN 
            TO_CHAR(valor_compra_usd * &TIPOCAMBIO_DOLAR, '999,999,999')
        ELSE 'Sin registro'
    END AS "VALOR COMPRA CLP",
    CASE 
        WHEN totalstock IS NULL THEN 'Sin datos'
        WHEN totalstock < &UMBRAL_BAJO THEN '¡ALERTA stock muy bajo!'
        WHEN totalstock BETWEEN &UMBRAL_BAJO AND &UMBRAL_ALTO THEN '¡Reabastecer pronto!'
        WHEN totalstock > &UMBRAL_ALTO THEN 'OK'
    END AS "ALERTA STOCK",
    NVL(TO_CHAR(totalstock), '0') AS "STOCK ACTUAL",
    CASE 
        WHEN totalstock > 80 THEN 
            TO_CHAR(ROUND(valor_unitario * 0.10), '999,999')
        ELSE TO_CHAR(0, '999,999')
    END AS "DESCUENTO APLICABLE"
FROM producto
WHERE LOWER(descripcion) LIKE '%zapato%' 
  AND LOWER(procedencia) = 'i'
ORDER BY id_producto DESC;

-- ================================================================
-- FIN DEL SCRIPT
-- ================================================================
-- ================================================================

PROMPT '=== EJECUCIÓN COMPLETADA ==='
PROMPT 'Script ejecutado exitosamente para ShiverSale'
PROMPT 'Casos resueltos: Análisis de Facturas, Clasificación de Clientes, Stock de Productos'