-- denegacion_insert.sql
-- Un usuario de solo lectura puede consultar el DW pero no insertar.
USE DW_LigasdeAscenso;
GO

IF USER_ID('lector_prueba') IS NOT NULL
    DROP USER lector_prueba;
GO

CREATE USER lector_prueba WITHOUT LOGIN;
ALTER ROLE db_datareader ADD MEMBER lector_prueba;
GO

EXECUTE AS USER = 'lector_prueba';

-- 1. La consulta debe funcionar
SELECT COUNT_BIG(*) AS FilasLeidas FROM dbo.FactVentas;

-- 2. La inserción debe ser rechazada (error 229)
BEGIN TRY
    INSERT INTO dbo.DimClub (IDClub, NombreClub, Departamento, Provincia)
    VALUES (999999, 'Club de prueba', 'Lima', 'Lima');
    PRINT 'ERROR: la insercion fue permitida';
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS NumeroError, ERROR_MESSAGE() AS Mensaje;
END CATCH;

REVERT;
GO

-- Limpieza
DROP USER lector_prueba;
GO