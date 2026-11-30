USE [DW_LigasdeAscenso];
GO

SET NOCOUNT ON;
GO

-- ============================================================================
-- EXP: Análisis del comportamiento de los partidos sin asistencia registrada
-- - Prueba A: Calcular indicadores considerando únicamente partidos con
--             asistencia registrada (AsistenciaRegistrada IS NOT NULL)
-- - Prueba B: Incluir también los partidos sin asistencia registrada,
--             manteniendo los valores NULL (sin convertirlos a 0)
-- - Medir: Cantidad de partidos considerados, asistencia total y % ocupación
-- ============================================================================

-- 1. Diagnóstico previo: partidos con asistencia vs. sin asistencia (NULL)
SELECT
    COUNT_BIG(*) AS TotalPartidosEnFactAsistencia,
    SUM(CASE WHEN AsistenciaRegistrada IS NOT NULL THEN 1 ELSE 0 END) AS PartidosConAsistencia,
    SUM(CASE WHEN AsistenciaRegistrada IS NULL THEN 1 ELSE 0 END) AS PartidosSinAsistencia_NULL,
    SUM(CASE WHEN AsistenciaRegistrada = 0 THEN 1 ELSE 0 END) AS PartidosConAsistenciaCero,
    SUM(CASE WHEN AsistenciaRegistrada IS NOT NULL AND AforoEstadio > 0 THEN 1 ELSE 0 END) AS PartidosValidosOcupacion
FROM dbo.FactAsistencia;
GO

-- 2. Comparación directa: Prueba A (solo con asistencia) vs. Prueba B (incluyendo NULLs)
WITH PruebaA AS (
    SELECT
        'Prueba A - Solo partidos con asistencia registrada' AS Escenario,
        COUNT_BIG(*) AS PartidosConsiderados,
        COUNT_BIG(CASE WHEN AsistenciaRegistrada IS NOT NULL AND AforoEstadio > 0 THEN 1 END) AS PartidosValidosOcupacion,
        COALESCE(SUM(AsistenciaRegistrada), 0) AS AsistenciaTotal,
        COALESCE(SUM(CASE WHEN AsistenciaRegistrada IS NOT NULL AND AforoEstadio > 0 THEN AforoEstadio ELSE 0 END), 0) AS AforoTotalValido,
        CAST(AVG(CAST(AsistenciaRegistrada AS FLOAT)) AS DECIMAL(18,2)) AS AsistenciaPromedio,
        CAST(
            100.0 * COALESCE(SUM(CASE WHEN AsistenciaRegistrada IS NOT NULL AND AforoEstadio > 0 THEN AsistenciaRegistrada ELSE 0 END), 0)
            / NULLIF(SUM(CASE WHEN AsistenciaRegistrada IS NOT NULL AND AforoEstadio > 0 THEN AforoEstadio ELSE 0 END), 0)
            AS DECIMAL(7,2)
        ) AS PorcentajeOcupacion
    FROM dbo.FactAsistencia
    WHERE AsistenciaRegistrada IS NOT NULL
),
PruebaB AS (
    SELECT
        'Prueba B - Todos los partidos (manteniendo NULLs)' AS Escenario,
        COUNT_BIG(*) AS PartidosConsiderados,
        COUNT_BIG(CASE WHEN AsistenciaRegistrada IS NOT NULL AND AforoEstadio > 0 THEN 1 END) AS PartidosValidosOcupacion,
        -- SUM() en SQL ignora NULLs sin alterar el total real; AVG() sobre la columna con NULLs bajaría si se tratara como 0
        COALESCE(SUM(AsistenciaRegistrada), 0) AS AsistenciaTotal,
        COALESCE(SUM(CASE WHEN AsistenciaRegistrada IS NOT NULL AND AforoEstadio > 0 THEN AforoEstadio ELSE 0 END), 0) AS AforoTotalValido,
        -- Promedio sobre partidos con dato registrado (regla del KPI) vs. promedio bruto si se dividiera entre todos
        CAST(AVG(CAST(AsistenciaRegistrada AS FLOAT)) AS DECIMAL(18,2)) AS AsistenciaPromedio_SoloRegistrados,
        CAST(
            COALESCE(SUM(AsistenciaRegistrada), 0) * 1.0 / NULLIF(COUNT_BIG(*), 0)
            AS DECIMAL(18,2)
        ) AS PromedioBrutoSiDividieraEntreTodos,
        -- Ocupación calculada bajo la regla del KPI (solo asistencia registrada y aforo > 0)
        CAST(
            100.0 * COALESCE(SUM(CASE WHEN AsistenciaRegistrada IS NOT NULL AND AforoEstadio > 0 THEN AsistenciaRegistrada ELSE 0 END), 0)
            / NULLIF(SUM(CASE WHEN AsistenciaRegistrada IS NOT NULL AND AforoEstadio > 0 THEN AforoEstadio ELSE 0 END), 0)
            AS DECIMAL(7,2)
        ) AS PorcentajeOcupacion_ReglaKPI,
        -- Ocupación ingenua (si se sumara el aforo de partidos sin asistencia registrada)
        CAST(
            100.0 * COALESCE(SUM(AsistenciaRegistrada), 0)
            / NULLIF(SUM(CASE WHEN AforoEstadio > 0 THEN AforoEstadio ELSE 0 END), 0)
            AS DECIMAL(7,2)
        ) AS PorcentajeOcupacion_SiSumaraTodoAforo
    FROM dbo.FactAsistencia
)
SELECT
    Escenario,
    PartidosConsiderados,
    PartidosValidosOcupacion,
    AsistenciaTotal,
    AforoTotalValido,
    AsistenciaPromedio_SoloRegistrados AS AsistenciaPromedio,
    PorcentajeOcupacion_ReglaKPI AS PorcentajeOcupacion
FROM (
    SELECT
        Escenario,
        PartidosConsiderados,
        PartidosValidosOcupacion,
        AsistenciaTotal,
        AforoTotalValido,
        AsistenciaPromedio,
        PorcentajeOcupacion
    FROM PruebaA
    UNION ALL
    SELECT
        Escenario,
        PartidosConsiderados,
        PartidosValidosOcupacion,
        AsistenciaTotal,
        AforoTotalValido,
        AsistenciaPromedio_SoloRegistrados,
        PorcentajeOcupacion_ReglaKPI
    FROM PruebaB
) AS Consolidado;

-- Detalle informativo de cómo se comportan los promedios y la ocupación en Prueba B
SELECT
    PartidosConsiderados,
    PartidosValidosOcupacion,
    AsistenciaTotal,
    AsistenciaPromedio_SoloRegistrados,
    PromedioBrutoSiDividieraEntreTodos,
    PorcentajeOcupacion_ReglaKPI,
    PorcentajeOcupacion_SiSumaraTodoAforo
FROM PruebaB;
GO

-- 3. Desglose por estado de partido para los registros sin asistencia (NULL)
SELECT
    EstadoPartido,
    COUNT_BIG(*) AS PartidosSinAsistencia,
    SUM(CASE WHEN AforoEstadio IS NULL THEN 1 ELSE 0 END) AS SinAforo,
    SUM(CASE WHEN AforoEstadio > 0 THEN 1 ELSE 0 END) AS ConAforoPositivo
FROM dbo.FactAsistencia
WHERE AsistenciaRegistrada IS NULL
GROUP BY EstadoPartido
ORDER BY PartidosSinAsistencia DESC;
GO
