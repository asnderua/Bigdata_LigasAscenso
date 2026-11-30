-- verificacion.sql
-- Duplicados, claves huérfanas y huella de las tablas de hechos.
USE DW_LigasdeAscenso;
GO

-- 1. Duplicados por clave de grano (deben devolver 0 filas)
SELECT IDPartido, IDTipoEntrada, COUNT(*) AS Veces
FROM dbo.FactVentas
GROUP BY IDPartido, IDTipoEntrada
HAVING COUNT(*) > 1;

SELECT IDPartido, COUNT(*) AS Veces
FROM dbo.FactAsistencia
GROUP BY IDPartido
HAVING COUNT(*) > 1;

-- 2. Claves huérfanas (deben devolver 0 filas)
SELECT 'FactVentas' AS Tabla, f.IDPartido
FROM dbo.FactVentas f
WHERE NOT EXISTS (SELECT 1 FROM dbo.DimTipoEntrada d WHERE d.IDTipoEntrada = f.IDTipoEntrada)
   OR NOT EXISTS (SELECT 1 FROM dbo.DimTiempo d WHERE d.IDTiempo = f.IDTiempoPartido)
   OR NOT EXISTS (SELECT 1 FROM dbo.DimTemporada d WHERE d.IDTemporada = f.IDTemporada)
   OR NOT EXISTS (SELECT 1 FROM dbo.DimEstadio d WHERE d.IDEstadio = f.IDEstadio)
   OR NOT EXISTS (SELECT 1 FROM dbo.DimCompeticion d WHERE d.IDEtapa = f.IDEtapa)
   OR NOT EXISTS (SELECT 1 FROM dbo.DimClub d WHERE d.IDClub = f.IDClubLocal)
UNION ALL
SELECT 'FactAsistencia', f.IDPartido
FROM dbo.FactAsistencia f
WHERE NOT EXISTS (SELECT 1 FROM dbo.DimTiempo d WHERE d.IDTiempo = f.IDTiempoPartido)
   OR NOT EXISTS (SELECT 1 FROM dbo.DimTemporada d WHERE d.IDTemporada = f.IDTemporada)
   OR NOT EXISTS (SELECT 1 FROM dbo.DimEstadio d WHERE d.IDEstadio = f.IDEstadio)
   OR NOT EXISTS (SELECT 1 FROM dbo.DimCompeticion d WHERE d.IDEtapa = f.IDEtapa)
   OR NOT EXISTS (SELECT 1 FROM dbo.DimClub d WHERE d.IDClub = f.IDClubLocal);

-- 3. Huella de las tablas de hechos (para comparar dos cargas)
SELECT
  (SELECT COUNT_BIG(*) FROM dbo.FactVentas) AS FilasFactVentas,
  (SELECT SUM(CONVERT(bigint, BoletosVendidos)) FROM dbo.FactVentas) AS BoletosVendidos,
  (SELECT SUM(IngresosTaquilla) FROM dbo.FactVentas) AS Ingresos,
  (SELECT CHECKSUM_AGG(BINARY_CHECKSUM(*)) FROM dbo.FactVentas) AS ChecksumVentas,
  (SELECT COUNT_BIG(*) FROM dbo.FactAsistencia) AS FilasFactAsistencia,
  (SELECT SUM(CONVERT(bigint, AsistenciaRegistrada)) FROM dbo.FactAsistencia) AS Asistencia,
  (SELECT CHECKSUM_AGG(BINARY_CHECKSUM(*)) FROM dbo.FactAsistencia) AS ChecksumAsistencia;