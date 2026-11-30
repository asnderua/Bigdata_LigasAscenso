-- Agrega 300.000 filas sintéticas directamente a LigasdeAscenso.
-- Inserta 25.000 filas nuevas en cada una de las 12 tablas.
-- Ejecutar completo en una ventana nueva de SSMS, con el ETL detenido.
USE [LigasdeAscenso];
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

IF DB_NAME() <> N'LigasdeAscenso'
    THROW 51000, 'Selecciona LigasdeAscenso.', 1;

IF @@TRANCOUNT <> 0
    THROW 51001, 'Abre una ventana sin transacciones pendientes.', 1;

DECLARE @FilasPorTabla int = 25000;
DECLARE @BaseID bigint;
DECLARE @Bloqueo int;
DECLARE @IdentidadActiva sysname;
DECLARE @Control TABLE (
    Orden int PRIMARY KEY,
    Tabla sysname,
    FilasAntes bigint,
    FilasDespues bigint
);

DROP TABLE IF EXISTS #DatosExperimento;

BEGIN TRY
    BEGIN TRANSACTION;

    EXEC @Bloqueo = sys.sp_getapplock
        @Resource = N'LigasdeAscenso.Experimento300K',
        @LockMode = 'Exclusive',
        @LockOwner = 'Transaction',
        @LockTimeout = 0;

    IF @Bloqueo < 0
        THROW 51002, 'Ya se está ejecutando la ampliación.', 1;

    IF EXISTS (SELECT 1 FROM dbo.Arbitro WHERE CodigoArbitro = 'EXP300K-1')
        THROW 51003, 'Este experimento ya se ejecutó en la base.', 1;

    INSERT INTO @Control (Orden, Tabla, FilasAntes)
    VALUES
        ( 1, N'Competicion', (SELECT COUNT_BIG(*) FROM dbo.Competicion)),
        ( 2, N'Ubicacion', (SELECT COUNT_BIG(*) FROM dbo.Ubicacion)),
        ( 3, N'temporada', (SELECT COUNT_BIG(*) FROM dbo.temporada)),
        ( 4, N'Etapas', (SELECT COUNT_BIG(*) FROM dbo.Etapas)),
        ( 5, N'TipoEntrada', (SELECT COUNT_BIG(*) FROM dbo.TipoEntrada)),
        ( 6, N'Estadio', (SELECT COUNT_BIG(*) FROM dbo.Estadio)),
        ( 7, N'Club', (SELECT COUNT_BIG(*) FROM dbo.Club)),
        ( 8, N'Arbitro', (SELECT COUNT_BIG(*) FROM dbo.Arbitro)),
        ( 9, N'Partido', (SELECT COUNT_BIG(*) FROM dbo.Partido)),
        (10, N'Boleto', (SELECT COUNT_BIG(*) FROM dbo.Boleto)),
        (11, N'AsistenciaPartido', (SELECT COUNT_BIG(*) FROM dbo.AsistenciaPartido)),
        (12, N'RendimientoEquipoPartido', (SELECT COUNT_BIG(*) FROM dbo.RendimientoEquipoPartido));

    -- Usa un rango de IDs superior a todos los IDs que ya existen.
    SELECT @BaseID = COALESCE(MAX(v.ID), 0)
    FROM (VALUES
        ((SELECT CONVERT(bigint, MAX(IDcompeticion)) FROM dbo.Competicion)),
        ((SELECT CONVERT(bigint, MAX(IDubicacion)) FROM dbo.Ubicacion)),
        ((SELECT CONVERT(bigint, MAX(IDtemporada)) FROM dbo.temporada)),
        ((SELECT CONVERT(bigint, MAX(IDetapa)) FROM dbo.Etapas)),
        ((SELECT CONVERT(bigint, MAX(IDtipoEntrada)) FROM dbo.TipoEntrada)),
        ((SELECT CONVERT(bigint, MAX(IDestadio)) FROM dbo.Estadio)),
        ((SELECT CONVERT(bigint, MAX(IDclub)) FROM dbo.Club)),
        ((SELECT CONVERT(bigint, MAX(IDarbitro)) FROM dbo.Arbitro)),
        ((SELECT CONVERT(bigint, MAX(IDpartido)) FROM dbo.Partido)),
        ((SELECT CONVERT(bigint, MAX(IDboleto)) FROM dbo.Boleto))
    ) AS v(ID);

    IF @BaseID + @FilasPorTabla > 2147483647
        THROW 51004, 'El rango de identificadores excede INT.', 1;

    -- Un número vincula las filas nuevas de las distintas tablas.
    ;WITH Digitos AS (
        SELECT d FROM (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) AS v(d)
    ), Numeros AS (
        SELECT 10000 * a.d + 1000 * b.d + 100 * c.d + 10 * d.d + e.d + 1 AS Numero
        FROM Digitos AS a
        CROSS JOIN Digitos AS b
        CROSS JOIN Digitos AS c
        CROSS JOIN Digitos AS d
        CROSS JOIN Digitos AS e
    )
    SELECT
        Numero,
        CONVERT(int, @BaseID + Numero) AS IDNuevo,
        CONVERT(int, @BaseID + Numero - (Numero - 1) % 2) AS IDCompeticion,
        CONVERT(int, @BaseID + Numero + CASE WHEN Numero % 2 = 1 THEN 1 ELSE -1 END)
            AS IDVisitante,
        2010 + Numero % 16 AS Anio,
        DATEADD(day, (13 * Numero) % 365,
            CONVERT(datetime2(0), DATEFROMPARTS(2010 + Numero % 16, 1, 1))) AS FechaPartido,
        CONVERT(decimal(10,2), 20 + Numero % 41) AS Precio,
        7000 + (Numero % 25) * 200 AS Aforo
    INTO #DatosExperimento
    FROM Numeros
    WHERE Numero <= @FilasPorTabla;

    SET IDENTITY_INSERT dbo.Competicion ON;
    SET @IdentidadActiva = N'Competicion';

    INSERT INTO dbo.Competicion (
        IDcompeticion, NombreCompeticion, Organizador, Nivelcompeticion
    )
    SELECT n.IDNuevo, CASE WHEN n.Numero % 4 IN (1, 2) THEN 'Liga 2' ELSE 'Copa Perú' END,
           'Federación Peruana de Fútbol',
           CASE WHEN n.Numero % 4 IN (1, 2) THEN 'Profesional' ELSE 'Amateur' END
    FROM #DatosExperimento AS n;

    SET IDENTITY_INSERT dbo.Competicion OFF;
    SET @IdentidadActiva = NULL;

    SET IDENTITY_INSERT dbo.Ubicacion ON;
    SET @IdentidadActiva = N'Ubicacion';

    INSERT INTO dbo.Ubicacion (
        IDubicacion, Departamento, Provincia, Distrito, Region
    )
    SELECT n.IDNuevo, 'Lima', 'Lima', CONCAT('Distrito de prueba ', n.Numero), 'Costa'
    FROM #DatosExperimento AS n;

    SET IDENTITY_INSERT dbo.Ubicacion OFF;
    SET @IdentidadActiva = NULL;

    SET IDENTITY_INSERT dbo.temporada ON;
    SET @IdentidadActiva = N'temporada';

    INSERT INTO dbo.temporada (
        IDtemporada, Anio, FechaInicio, FechaFinal
    )
    SELECT n.IDNuevo, n.Anio, DATEFROMPARTS(n.Anio, 1, 1), DATEFROMPARTS(n.Anio, 12, 31)
    FROM #DatosExperimento AS n;

    SET IDENTITY_INSERT dbo.temporada OFF;
    SET @IdentidadActiva = NULL;

    SET IDENTITY_INSERT dbo.Etapas ON;
    SET @IdentidadActiva = N'Etapas';

    INSERT INTO dbo.Etapas (
        IDetapa, IDcompeticion, nombreEtapa, nivelEtapa, FactorPrecio
    )
    SELECT n.IDNuevo, n.IDCompeticion, 'Fase Regular', 1, 1.00
    FROM #DatosExperimento AS n;

    SET IDENTITY_INSERT dbo.Etapas OFF;
    SET @IdentidadActiva = NULL;

    SET IDENTITY_INSERT dbo.TipoEntrada ON;
    SET @IdentidadActiva = N'TipoEntrada';

    INSERT INTO dbo.TipoEntrada (
        IDtipoEntrada, nombreTE, PrecioBase
    )
    SELECT n.IDNuevo,
           CASE n.Numero % 4 WHEN 0 THEN 'Tribuna Norte' WHEN 1 THEN 'Tribuna Sur'
                WHEN 2 THEN 'Tribuna Oriente' ELSE 'Tribuna Occidente' END,
           n.Precio
    FROM #DatosExperimento AS n;

    SET IDENTITY_INSERT dbo.TipoEntrada OFF;
    SET @IdentidadActiva = NULL;

    SET IDENTITY_INSERT dbo.Estadio ON;
    SET @IdentidadActiva = N'Estadio';

    INSERT INTO dbo.Estadio (
        IDestadio, NombreEstadio, IDubicacion, Categoria, MaxAforo
    )
    SELECT n.IDNuevo, CONCAT('Estadio de prueba ', n.Numero), n.IDNuevo, 'MEDIANO', n.Aforo
    FROM #DatosExperimento AS n;

    SET IDENTITY_INSERT dbo.Estadio OFF;
    SET @IdentidadActiva = NULL;

    SET IDENTITY_INSERT dbo.Club ON;
    SET @IdentidadActiva = N'Club';

    INSERT INTO dbo.Club (
        IDclub, NombreClub, IDubicacion, IDcompeticion, AnioFundacion
    )
    SELECT n.IDNuevo, CONCAT('Club de prueba ', n.Numero), n.IDNuevo,
           n.IDCompeticion, 1950 + n.Numero % 60
    FROM #DatosExperimento AS n;

    SET IDENTITY_INSERT dbo.Club OFF;
    SET @IdentidadActiva = NULL;

    SET IDENTITY_INSERT dbo.Arbitro ON;
    SET @IdentidadActiva = N'Arbitro';

    INSERT INTO dbo.Arbitro (
        IDarbitro, CodigoArbitro, CategoriaArbitro
    )
    SELECT n.IDNuevo, CONCAT('EXP300K-', n.Numero), 'Nacional'
    FROM #DatosExperimento AS n;

    SET IDENTITY_INSERT dbo.Arbitro OFF;
    SET @IdentidadActiva = NULL;

    SET IDENTITY_INSERT dbo.Partido ON;
    SET @IdentidadActiva = N'Partido';

    INSERT INTO dbo.Partido (
        IDpartido, IDtemporada, IDetapa, IDestadio, IDequipoLocal,
        IDequipoVisitante, IDArbitro, FechaHora, Jornada, GolesLocal, GolesVisita, EstadoPartido
    )
    SELECT n.IDNuevo, n.IDNuevo, n.IDNuevo, n.IDNuevo, n.IDNuevo,
           n.IDVisitante, n.IDNuevo, n.FechaPartido, 1 + n.Numero % 34, 2, 1, 'Finalizado'
    FROM #DatosExperimento AS n;

    SET IDENTITY_INSERT dbo.Partido OFF;
    SET @IdentidadActiva = NULL;

    SET IDENTITY_INSERT dbo.Boleto ON;
    SET @IdentidadActiva = N'Boleto';

    INSERT INTO dbo.Boleto (
        IDboleto, IDpartido, IDtipoEntrada, FechaVenta, CanalVenta, MetodoPago,
        EstadoPago, PrecioPagado
    )
    SELECT n.IDNuevo, n.IDNuevo, n.IDNuevo, DATEADD(day, -1, n.FechaPartido), 'Taquilla', 'Efectivo',
           CASE WHEN n.Numero % 5 = 0 THEN 'Pendiente' ELSE 'Pagado' END,
           CASE WHEN n.Numero % 5 <> 0 THEN n.Precio END
    FROM #DatosExperimento AS n;

    SET IDENTITY_INSERT dbo.Boleto OFF;
    SET @IdentidadActiva = NULL;

    INSERT INTO dbo.AsistenciaPartido (
        IDpartido, AsistenciaRegistrada, AforoEstadio
    )
    SELECT n.IDNuevo, n.Aforo * (40 + n.Numero % 51) / 100, n.Aforo
    FROM #DatosExperimento AS n;

    INSERT INTO dbo.RendimientoEquipoPartido (
        IDpartido, IDclub, Condicion, Goles, Tiros, TirosAlArco, PosesionPct, Faltas,
        Amarillas, Rojas, Corners
    )
    SELECT n.IDNuevo, n.IDNuevo, 'Local', 2, 10, 5, 55, 10, 2, 0, 4
    FROM #DatosExperimento AS n;

    UPDATE c SET FilasDespues = v.Filas
    FROM @Control AS c
    JOIN (VALUES
        ( 1, (SELECT COUNT_BIG(*) FROM dbo.Competicion)),
        ( 2, (SELECT COUNT_BIG(*) FROM dbo.Ubicacion)),
        ( 3, (SELECT COUNT_BIG(*) FROM dbo.temporada)),
        ( 4, (SELECT COUNT_BIG(*) FROM dbo.Etapas)),
        ( 5, (SELECT COUNT_BIG(*) FROM dbo.TipoEntrada)),
        ( 6, (SELECT COUNT_BIG(*) FROM dbo.Estadio)),
        ( 7, (SELECT COUNT_BIG(*) FROM dbo.Club)),
        ( 8, (SELECT COUNT_BIG(*) FROM dbo.Arbitro)),
        ( 9, (SELECT COUNT_BIG(*) FROM dbo.Partido)),
        (10, (SELECT COUNT_BIG(*) FROM dbo.Boleto)),
        (11, (SELECT COUNT_BIG(*) FROM dbo.AsistenciaPartido)),
        (12, (SELECT COUNT_BIG(*) FROM dbo.RendimientoEquipoPartido))
    ) AS v(Orden, Filas) ON v.Orden = c.Orden;

    IF EXISTS (SELECT 1 FROM @Control WHERE FilasDespues - FilasAntes <> @FilasPorTabla)
        THROW 51005, 'El aumento no coincide con las 25000 filas previstas por tabla.', 1;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    IF @IdentidadActiva IS NOT NULL
    BEGIN
        DECLARE @Desactivar nvarchar(300) =
            N'SET IDENTITY_INSERT dbo.' + QUOTENAME(@IdentidadActiva) + N' OFF;';
        EXEC sys.sp_executesql @Desactivar;
    END;

    THROW;
END CATCH;

SELECT Tabla, FilasAntes, FilasDespues,
       FilasDespues - FilasAntes AS FilasAgregadas
FROM @Control
ORDER BY Orden;

SELECT SUM(FilasDespues - FilasAntes) AS TotalFilasAgregadas
FROM @Control;

DROP TABLE IF EXISTS #DatosExperimento;