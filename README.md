# ⚽ Plataforma de Inteligencia Deportiva y Big Data - Ligas de Ascenso del Perú (Liga 2 y Copa Perú)

![SQL Server](https://img.shields.io/badge/SQL_Server_2022-CC292B?style=for-the-badge&logo=microsoftsqlserver&logoColor=white)
![SSIS](https://img.shields.io/badge/SSIS-Visual_Studio-0078D4?style=for-the-badge&logo=microsoft&logoColor=white)
![Databricks](https://img.shields.io/badge/Databricks-PySpark-FF3621?style=for-the-badge&logo=databricks&logoColor=white)
![Power BI](https://img.shields.io/badge/Power_BI-Desktop-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)
![License](https://img.shields.io/badge/Academic_Project-UPN-green?style=for-the-badge)

Proyecto académico integrador para la gestión, procesamiento y análisis analítico de datos de asistencia, taquilla y rendimiento operativo en el fútbol de ascenso peruano (**Liga 2 y Copa Perú**). 

La solución resuelve la fragmentación de información entre la Federación Peruana de Fútbol (FPF), los clubes y los administradores de los estadios, ofreciendo una arquitectura dual basada en **Business Intelligence (SQL Server + SSIS + Power BI)** para análisis multidimensional tradicional, y un **Pipeline de Big Data (Databricks + PySpark)** para procesamiento masivo distribuido.

---

## 📌 Descripción del Proyecto

En el fútbol de ascenso peruano, los datos transaccionales de venta de boletos, recaudación e ingresos por recinto deportivo suelen gestionarse de forma desarticulada. Esta plataforma transforma **3,014 registros consolidados (43 columnas)** de partidos, asistencias, precios y estadios en indicadores verificables de toma de decisiones.

Permite responder preguntas clave de negocio:
- ¿Cuáles son los estadios con mayor porcentaje de ocupación y tasa de rendimiento por taquilla?
- ¿Qué combinaciones de clubes y competiciones (Liga 2 vs. Copa Perú) generan los mayores ingresos?
- ¿Cómo optimizar el tiempo de respuesta en consultas analíticas complejas (OLAP) mediante indexación, compresión y arquitecturas de Big Data?

---

## ✨ Características Principales

- **Data Warehouse Dimensional en SQL Server (`DW_LigasdeAscenso`):** Diseñado bajo la metodología de Ralph Kimball mediante un esquema estrella compuesto por 2 tablas de hechos (`FactVentas` y `FactAsistencia`) y 6 dimensiones.
- **Pipeline ETL Integrado en SSIS (`ETL_LigasAscenso`):** Proceso automatizado de Extracción, Transformación y Carga desde la base transaccional (`LigasdeAscenso`), pasando por una base de área de preparación (`Staging_Ligas`) con limpieza y validación de nulos, hasta la carga final en el DW.
- **Dashboard Interactivo en Power BI (`LigasAscenso_actualizado.pbix`):** Panel analítico con indicadores clave (KPI) de recaudación, asistencia promedio por estadio, análisis temporal y filtros OLAP multinivel.
- **Pipeline Big Data Medallion en Databricks (PySpark):** Arquitectura por capas para ingesta y procesamiento distribuido:
  - **Bronze Layer (`proyectoT4.ligas`):** Ingesta cruda desde archivos consolidados CSV/Delta.
  - **Silver Layer:** Limpieza de datos, tipado estricto, manejo de valores ausentes/cero y deduplicación.
  - **Gold Layer Data Marts (`gold_asistencia_estadio`, `gold_ingresos_estadio`, `gold_ocupacion_estadio`):** Tablas agregadas optimizadas para consultas analíticas de alto nivel.
- **Experimentación Técnica Reproducible:** Documentación de 4 experimentos clave sobre rendimiento (EXP-01 a EXP-04 / BD-01 a BD-04) evaluando volúmenes, compresión de almacenamiento (`stg_Boletos`), índices SQL Server, funciones Window, caché y particionamiento en PySpark (incluyendo clústeres Delta sobre estadios específicos como el *Estadio Max Agustín*).

---

## 🛠️ Tecnologías Utilizadas

- **Motor de Base de Datos:** Microsoft SQL Server 2019 / 2022
- **Administración y Consultas:** SQL Server Management Studio (SSMS) v20
- **Integración ETL:** Visual Studio Community + SQL Server Integration Services (SSIS - `Package.dtsx`)
- **Visualización Analítica:** Power BI Desktop
- **Big Data & Cloud Analytics:** Databricks (Serverless / Unity Catalog), Apache Spark (PySpark, SparkSQL, RDDs/DataFrames)
- **Formato de Almacenamiento Big Data:** Delta Lake
- **Control de Versiones:** Git & GitHub

---

## 🗂️ Modelo de Datos

### 1. Data Warehouse en SQL Server (`DW_LigasdeAscenso`)
El modelo dimensional se estructura en torno a las siguientes entidades:

* **Tablas de Hechos:**
  * `FactVentas`: Registra las transacciones individuales de venta de boletos, precios unitarios e importes totales por partido.
  * `FactAsistencia`: Registra el aforo permitido, la asistencia real registrada y el cálculo del porcentaje de ocupación por estadio.
* **Tablas de Dimensiones:**
  * `DimTiempo`: Jerarquías temporales (Año, Mes, Día, Día de la Semana).
  * `DimPartido`: Información de los cotejos disputados.
  * `DimEstadio`: Datos geográficos y de capacidad de los recintos deportivos.
  * `DimClub`: Equipos participantes en la Liga 2 y Copa Perú.
  * `DimCompeticion`: Categorías y etapas de los torneos de ascenso.
  * `DimTipoEntrada`: Clasificación de localidades (Tribuna Occidente, Oriente, Popular, VIP, etc.).

### 2. Arquitectura Medallion en Databricks
```text
[ CSV / Data Source (3,014 filas) ]
               │
               ▼
   [ Capa Bronze: retail / ligas (Raw Data) ]
               │
               ▼
   [ Capa Silver: Data Cleaning & Normalization ]
               │
               ▼
   [ Capa Gold: Data Marts Agregados (Asistencia, Ingresos, Ocupación) ]
