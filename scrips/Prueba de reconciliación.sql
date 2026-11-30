-- reconciliacion.sql
-- Reconciliación: filas ORIGINALES del origen (sin las filas del experimento
-- EXP300K) frente a staging y DW.

;WITH PartidosOriginales AS (
    SELECT p.IDpartido
    FROM LigasdeAscenso.dbo.Partido AS p
    WHERE NOT EXISTS (
        SELECT 1
        FROM LigasdeAscenso.dbo.Arbitro AS a
        WHERE a.IDarbitro = p.IDArbitro
          AND a.CodigoArbitro LIKE 'EXP300K-%'
    )
)
-- A. Boletos pagados e ingresos
SELECT 'Origen (sin ampliación)' AS Capa,
       COUNT_BIG(*) AS BoletosPagados,
       SUM(b.PrecioPagado) AS Ingresos
FROM LigasdeAscenso.dbo.Boleto AS b
JOIN PartidosOriginales AS po ON po.IDpartido = b.IDpartido
WHERE b.EstadoPago = 'Pagado'
UNION ALL
SELECT 'Staging',
       COUNT_BIG(*),
       SUM(PrecioPagado)
FROM Staging_Ligas.dbo.stg_Boletos
WHERE EstadoPago = 'Pagado'
UNION ALL
SELECT 'DW (FactVentas)',
       SUM(CONVERT(bigint, BoletosVendidos)),
       SUM(IngresosTaquilla)
FROM DW_LigasdeAscenso.dbo.FactVentas;

-- B. Partidos por capa
SELECT 'Origen (sin ampliación)' AS Capa, COUNT_BIG(*) AS Partidos
FROM LigasdeAscenso.dbo.Partido AS p
WHERE NOT EXISTS (
    SELECT 1 FROM LigasdeAscenso.dbo.Arbitro AS a
    WHERE a.IDarbitro = p.IDArbitro AND a.CodigoArbitro LIKE 'EXP300K-%')
UNION ALL
SELECT 'Staging', COUNT_BIG(*) FROM Staging_Ligas.dbo.stg_Partidos
UNION ALL
SELECT 'DW (FactAsistencia)', COUNT_BIG(*) FROM DW_LigasdeAscenso.dbo.FactAsistencia;
