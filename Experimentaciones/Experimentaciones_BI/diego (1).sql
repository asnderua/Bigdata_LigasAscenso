USE [LigasdeAscenso];
GO

SET NOCOUNT ON;

-- 1. RESUMEN GENERAL POR ESTADO DE PAGO (REAL VS. PENDIENTE / ANULADO / REEMBOLSADO)
SELECT
    EstadoPago,
    COUNT(*) AS CantidadBoletos,
    SUM(CASE WHEN EstadoPago = 'Pagado' THEN ISNULL(PrecioPagado, 0) ELSE 0 END) AS IngresoRealCobrado,
    SUM(ISNULL(PrecioPagado, 0)) AS SumaPrecioPagadoEnEstado,
    SUM(CAST(ROUND(te.PrecioBase * et.FactorPrecio, 2) AS decimal(12,2))) AS ValorTeoricoEstimado
FROM dbo.Boleto AS b
INNER JOIN dbo.TipoEntrada AS te
    ON te.IDtipoEntrada = b.IDtipoEntrada
INNER JOIN dbo.Partido AS p
    ON p.IDpartido = b.IDpartido
INNER JOIN dbo.Etapas AS et
    ON et.IDetapa = p.IDetapa
GROUP BY EstadoPago
ORDER BY CantidadBoletos DESC;
GO

-- 2. INGRESO REAL VS. POTENCIAL POR CANAL DE VENTA Y MÉTODO DE PAGO
SELECT
    b.CanalVenta,
    b.MetodoPago,
    COUNT(*) AS TotalBoletos,
    SUM(CASE WHEN b.EstadoPago = 'Pagado' THEN 1 ELSE 0 END) AS BoletosPagados,
    SUM(CASE WHEN b.EstadoPago = 'Pagado' THEN ISNULL(b.PrecioPagado, 0) ELSE 0 END) AS IngresoCobrado,
    SUM(CASE WHEN b.EstadoPago = 'Pendiente' THEN ISNULL(b.PrecioPagado, 0) ELSE 0 END) AS MontoPendiente,
    CAST(
        100.0 * SUM(CASE WHEN b.EstadoPago = 'Pagado' THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0)
        AS decimal(5,2)
    ) AS PctConversionPago
FROM dbo.Boleto AS b
GROUP BY b.CanalVenta, b.MetodoPago
ORDER BY IngresoCobrado DESC, TotalBoletos DESC;
GO

-- 3. COMPARATIVA POR COMPETICIÓN Y ETAPA
SELECT
    c.NombreCompeticion,
    et.nombreEtapa,
    COUNT(b.IDboleto) AS BoletosEmitidos,
    SUM(CASE WHEN b.EstadoPago = 'Pagado' THEN ISNULL(b.PrecioPagado, 0) ELSE 0 END) AS IngresoCobrado,
    SUM(CAST(ROUND(te.PrecioBase * et.FactorPrecio, 2) AS decimal(12,2))) AS IngresoTeoricoTotal,
    SUM(CASE WHEN b.EstadoPago = 'Pagado' THEN ISNULL(b.PrecioPagado, 0) ELSE 0 END)
      - SUM(CAST(ROUND(te.PrecioBase * et.FactorPrecio, 2) AS decimal(12,2))) AS DiferenciaVsTeorico
FROM dbo.Boleto AS b
INNER JOIN dbo.TipoEntrada AS te
    ON te.IDtipoEntrada = b.IDtipoEntrada
INNER JOIN dbo.Partido AS p
    ON p.IDpartido = b.IDpartido
INNER JOIN dbo.Etapas AS et
    ON et.IDetapa = p.IDetapa
INNER JOIN dbo.Competicion AS c
    ON c.IDcompeticion = et.IDcompeticion
GROUP BY c.NombreCompeticion, et.nombreEtapa
ORDER BY c.NombreCompeticion, IngresoCobrado DESC;
GO