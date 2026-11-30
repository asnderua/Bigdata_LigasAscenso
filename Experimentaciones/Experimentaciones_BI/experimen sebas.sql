USE [LigasdeAscenso];
GO

SET NOCOUNT ON;

-- 1. OCUPACIÓN REAL POR COMPETICIÓN Y CATEGORÍA DE ESTADIO
SELECT
    c.NombreCompeticion,
    e.Categoria AS CategoriaEstadio,
    COUNT(ap.IDpartido) AS PartidosConAsistencia,
    SUM(ISNULL(ap.AsistenciaRegistrada, 0)) AS AsistenciaTotal,
    SUM(ISNULL(COALESCE(NULLIF(ap.AforoEstadio, 0), e.MaxAforo), 0)) AS AforoTotalAcumulado,
    CAST(
        100.0 * SUM(ISNULL(ap.AsistenciaRegistrada, 0))
        / NULLIF(SUM(ISNULL(COALESCE(NULLIF(ap.AforoEstadio, 0), e.MaxAforo), 0)), 0)
        AS decimal(5,2)
    ) AS PctOcupacionGlobal,
    CAST(
        AVG(
            100.0 * CAST(ap.AsistenciaRegistrada AS float)
            / NULLIF(COALESCE(NULLIF(ap.AforoEstadio, 0), e.MaxAforo), 0)
        )
        AS decimal(5,2)
    ) AS PctOcupacionPromedioPartido,
    SUM(
        CASE
            WHEN (100.0 * CAST(ap.AsistenciaRegistrada AS float)
                  / NULLIF(COALESCE(NULLIF(ap.AforoEstadio, 0), e.MaxAforo), 0)) < 30.0
            THEN 1 ELSE 0
        END
    ) AS PartidosBajaOcupacion_Menor30Pct,
    SUM(
        CASE
            WHEN (100.0 * CAST(ap.AsistenciaRegistrada AS float)
                  / NULLIF(COALESCE(NULLIF(ap.AforoEstadio, 0), e.MaxAforo), 0)) >= 80.0
            THEN 1 ELSE 0
        END
    ) AS PartidosAltaOcupacion_MayorIgual80Pct
FROM dbo.AsistenciaPartido AS ap
INNER JOIN dbo.Partido AS p
    ON p.IDpartido = ap.IDpartido
INNER JOIN dbo.Estadio AS e
    ON e.IDestadio = p.IDestadio
INNER JOIN dbo.Etapas AS et
    ON et.IDetapa = p.IDetapa
INNER JOIN dbo.Competicion AS c
    ON c.IDcompeticion = et.IDcompeticion
WHERE ap.AsistenciaRegistrada IS NOT NULL
GROUP BY c.NombreCompeticion, e.Categoria
ORDER BY c.NombreCompeticion, PctOcupacionGlobal DESC;
GO

-- 2. OCUPACIÓN POR COMPETICIÓN Y ETAPA (PARA VER QUÉ INSTANCIAS LLENAN MÁS)
SELECT
    c.NombreCompeticion,
    et.nombreEtapa,
    COUNT(ap.IDpartido) AS PartidosEvaluados,
    AVG(ISNULL(ap.AsistenciaRegistrada, 0)) AS AsistenciaPromedio,
    CAST(
        100.0 * SUM(ISNULL(ap.AsistenciaRegistrada, 0))
        / NULLIF(SUM(ISNULL(COALESCE(NULLIF(ap.AforoEstadio, 0), e.MaxAforo), 0)), 0)
        AS decimal(5,2)
    ) AS PctOcupacionGlobal
FROM dbo.AsistenciaPartido AS ap
INNER JOIN dbo.Partido AS p
    ON p.IDpartido = ap.IDpartido
INNER JOIN dbo.Estadio AS e
    ON e.IDestadio = p.IDestadio
INNER JOIN dbo.Etapas AS et
    ON et.IDetapa = p.IDetapa
INNER JOIN dbo.Competicion AS c
    ON c.IDcompeticion = et.IDcompeticion
WHERE ap.AsistenciaRegistrada IS NOT NULL
GROUP BY c.NombreCompeticion, et.nombreEtapa
ORDER BY c.NombreCompeticion, PctOcupacionGlobal DESC;
GO

-- 3. TOP DE ESTADIOS CON MAYOR Y MENOR OCUPACIÓN PROMEDIO
SELECT TOP (10)
    e.NombreEstadio,
    e.Categoria,
    c.NombreCompeticion,
    COUNT(ap.IDpartido) AS Partidos,
    AVG(ISNULL(ap.AsistenciaRegistrada, 0)) AS AsistenciaPromedio,
    MAX(ISNULL(COALESCE(NULLIF(ap.AforoEstadio, 0), e.MaxAforo), 0)) AS AforoReferencia,
    CAST(
        AVG(
            100.0 * CAST(ap.AsistenciaRegistrada AS float)
            / NULLIF(COALESCE(NULLIF(ap.AforoEstadio, 0), e.MaxAforo), 0)
        )
        AS decimal(5,2)
    ) AS PctOcupacionPromedio
FROM dbo.AsistenciaPartido AS ap
INNER JOIN dbo.Partido AS p
    ON p.IDpartido = ap.IDpartido
INNER JOIN dbo.Estadio AS e
    ON e.IDestadio = p.IDestadio
INNER JOIN dbo.Etapas AS et
    ON et.IDetapa = p.IDetapa
INNER JOIN dbo.Competicion AS c
    ON c.IDcompeticion = et.IDcompeticion
WHERE ap.AsistenciaRegistrada IS NOT NULL
GROUP BY e.NombreEstadio, e.Categoria, c.NombreCompeticion
HAVING COUNT(ap.IDpartido) >= 1
ORDER BY PctOcupacionPromedio DESC;
GO