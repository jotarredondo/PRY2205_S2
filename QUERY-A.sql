//CASO 1
SELECT
numfactura AS "N° Factura",
RPAD(TO_CHAR(fecha, 'DD "de" FMMonth'),15)|| LPAD(TO_CHAR(fecha,'YYYY'),4)AS "Fecha Emisión",
LPAD(rutcliente, 10, '0') AS "RUT Cliente",
TO_CHAR(neto, '$99G999G999') AS "Monto Neto",
TO_CHAR(iva, '$99G999G999') AS "Monto Iva",
TO_CHAR(total,'$99G999G999') AS "Monto Total",
  CASE
    WHEN total BETWEEN 0 AND 50000 THEN 'Bajo'
    WHEN total BETWEEN 50001 AND 100000 THEN 'Medio'
    WHEN total > 100000 THEN 'Alto'
  END AS "Categoría Monto",
  CASE
    WHEN codpago = 1 THEN 'EFECTIVO'
    WHEN codpago = 2 THEN 'TARJETA DEBITO'
    WHEN codpago = 3 THEN 'TARJETA CREDITO'
    ELSE 'CHEQUE'
  END AS "Forma de pago"
FROM factura
WHERE fecha >= TRUNC(ADD_MONTHS(SYSDATE, -12), 'YYYY')
AND fecha <  TRUNC(SYSDATE, 'YYYY')
ORDER BY numfactura DESC, neto DESC;

// CASO 2
SELECT
LPAD (rutcliente, 10,'*') AS "RUT",
INITCAP (nombre) AS "Cliente",
NVL(TO_CHAR(telefono), 'Sin Telefono') AS "TELÉFONO",
NVL(TO_CHAR(codcomuna), 'Sin comuna') AS "COMUNA",
estado AS "ESTADO",
  CASE
    WHEN credito > 0 AND (saldo / credito) < 0.5
      THEN 'Bueno ( '   || TO_CHAR(credito - saldo, '$999G999G999', 'NLS_NUMERIC_CHARACTERS=.,') || ' )'
    WHEN credito > 0 AND (saldo / credito) <= 0.8
      THEN 'Regular ( ' || TO_CHAR(saldo, '$999G999G999', 'NLS_NUMERIC_CHARACTERS=.,') || ' )'
    ELSE 'Crítico'
  END AS "Estado Crédito",
  CASE
    WHEN mail IS NULL OR INSTR(mail, '@') = 0
      THEN 'Correo no registrado'
    ELSE UPPER(SUBSTR(mail, INSTR(mail, '@') + 1))
  END AS "Dominio Correo"
FROM cliente
WHERE estado='A' AND credito > 0;
//CASO 3
UNDEFINE TIPOCAMBIO_DOLAR;
UNDEFINE UMBRAL_BAJO;
UNDEFINE UMBRAL_ALTO;

SELECT
codproducto AS "ID Producto",
INITCAP (descripcion) AS "Descripción de Producto",
NVL( TO_CHAR(valorcompradolar, '$999G999D00', 'NLS_NUMERIC_CHARACTERS=.,') || 'USD', 'Sin registro') AS "Compra en USD",
  CASE
    WHEN valorcompradolar IS NULL THEN 'Sin registro'
    ELSE TO_CHAR(valorcompradolar * &&TIPOCAMBIO_DOLAR,
                 '$999G999G999',
                 'NLS_NUMERIC_CHARACTERS=.,') || 'PESOS'
  END AS "USD convertido",
NVL(TO_CHAR(totalstock), 'Sin datos')      AS "stk",
  CASE
    WHEN totalstock IS NULL THEN 'Sin datos'
    WHEN totalstock <  &&UMBRAL_BAJO THEN '¡ALERTA stock muy bajo!'
    WHEN totalstock BETWEEN &&UMBRAL_BAJO AND &&UMBRAL_ALTO THEN '¡Reabastecer pronto!'
    ELSE 'OK'
  END                                        AS "Alerta Stock",
  CASE
    WHEN totalstock > 80 THEN
      TO_CHAR( (vunitario * 0.90), 'FM$999G999G999', 'NLS_NUMERIC_CHARACTERS=.,')
    ELSE 'N/A'
  END AS "Precio Oferta"
FROM producto
WHERE INSTR(LOWER(TRIM(descripcion)), 'zapato') > 0
  AND NVL(TRIM(LOWER(procedencia)), '-') = 'i'
ORDER BY codproducto DESC;
