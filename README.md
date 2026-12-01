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

   📁 Estructura del Repositorio
    Plaintext
├── dataset/
│   ├── BD_Origen_Consolidado_3014Filas.csv   # Dataset consolidado transaccional
│   └── Tablas_Origen_12Archivos/            # CSVs origen (Boleto, Partido, Estadio, Club, etc.)
│
├── sql-server/
│   ├── 01_DDL_LigasdeAscenso.sql            # Creación de base de datos transaccional origen
│   ├── 02_DDL_Staging_Ligas.sql             # Base de staging intermediaria
│   ├── 03_DDL_DW_LigasdeAscenso.sql         # Data Warehouse dimensional (Kimball)
│   ├── 04_Procedimientos_ETL.sql            # Scripts T-SQL y procedimientos almacenados
│   └── Experimentos_Rendimiento_SQL.sql     # Consultas de prueba EXP-01 a EXP-04 (Índices, COUNT_BIG)
│
├── ssis-etl/
│   └── ETL_LigasAscenso/                    # Proyecto de Visual Studio SSIS
│       ├── Package.dtsx                     # Paquete principal con Flujo de Control y Datos
│       ├── Preparar_Staging.sql             # Tareas de preparación de staging
│       ├── Liberar_Staging.sql              # Tareas de limpieza de tablas intermedias
│       └── Verificar_ETL.sql                # Scripts de validación de carga exitosa
│
├── databricks/
│   ├── Notebook_BigData_LigasAscenso.py    # Pipeline PySpark (Bronze, Silver, Gold, Medallion)
│   └── Experimentos_PySpark_Performance.py  # Pruebas de volumen, cacheo, particiones y Delta Lake
│
├── power-bi/
│   └── LigasAscenso_actualizado.pbix       # Dashboard analítico interactivo
│
├── documentacion/
│   ├── Informe_Final_Proyecto_BASAV.docx    # Informe académico completo
│   ├── Informe_Final_Proyecto_BASAV.pdf     # Documento final en formato PDF
│   ├── Word_Evidencias_Proyecto.docx        # Capturas de ejecución organizadas por código (E-01 a E-16)
│   ├── Guia_Replicacion_Paso_a_Paso.docx    # Manual paso a paso para desplegar la solución
│   └── Explicacion_Experimentos_BI_BD.docx  # Detalle metodológico y métricas de los experimentos
│
└── README.md                                # Documentación principal del repositorio


🚀 Requisitos e Instalación
Prerrequisitos
SQL Server 2019 o superior con autenticación de Windows configurada.

SQL Server Management Studio (SSMS).

Visual Studio con la extensión de SQL Server Integration Services (SSIS).

Power BI Desktop.

Cuenta de Databricks (Community Edition o Workspace empresarial con soporte para Unity Catalog / Volúmenes).

🛠️ Guía de Despliegue y Replicación
1. Configuración del Entorno de Business Intelligence (SQL Server + SSIS)
Clonar el repositorio:
git clone [https://github.com/asnderua/Bigdata_LigasAscenso.git](https://github.com/asnderua/Bigdata_LigasAscenso.git)
cd Bigdata_LigasAscenso

Crear las bases de datos en SQL Server:
Abre SSMS y ejecuta en orden:
sql-server/01_DDL_LigasdeAscenso.sql
sql-server/02_DDL_Staging_Ligas.sql
sql-server/03_DDL_DW_LigasdeAscenso.sql

Ejecutar el proceso ETL con SSIS:
Abre el proyecto ssis-etl/ETL_LigasAscenso en Visual Studio.
Configura los administradores de conexiones OLE DB apuntando a tu servidor local (local) usando autenticación de Windows.
Ejecuta Package.dtsx para cargar las dimensiones y tablas de hechos.
Verifica la correcta carga ejecutando ssis-etl/ETL_LigasAscenso/Verificar_ETL.sql en SSMS.

Visualización en Power BI:
Abre power-bi/LigasAscenso_actualizado.pbix en Power BI Desktop.
Si es necesario, actualiza las credenciales de origen de datos en Inicio > Transformar datos > Configuración de origen de datos indicando tu servidor SQL local.

2. Configuración del Pipeline de Big Data en Databricks
Preparar el entorno de almacenamiento (Unity Catalog / Volumes):
En tu espacio de trabajo de Databricks, crea la estructura de volumen:
/Volumes/workspace/online_retail/a/Onlineretail/
Sube el archivo dataset/BD_Origen_Consolidado_3014Filas.csv a dicha ruta.

Importar y ejecutar el Notebook:
Ve a la sección Workspace en Databricks y selecciona Import.
Sube el archivo databricks/Notebook_BigData_LigasAscenso.py.
Asigna un cluster activo (Spark 3.x+) y ejecuta Run All.
El script ejecutará la ingesta cruda, las transformaciones de la capa Silver, la creación de las tablas Gold Delta y la suite de benchmarking (EXP-01 a EXP-04).

Experimentos de Rendimiento Documentados
EXP-01
Entorno: SQL Server
Descripción del Experimento: Creación y evaluación de Índices Clustered vs Non-Clustered en FactVentas.
Objetivo de Evaluación: Optimizar tiempos de respuesta en agregaciones de taquilla.

EXP-02
Entorno: SQL Server
Descripción del Experimento: Compresión de filas/páginas en tabla stg_Boletos y verificación de espacio.
Objetivo de Evaluación: Reducir el I/O en disco durante la fase de Staging.

EXP-03
Entorno: Databricks
Descripción del Experimento: Evaluación de caché y persistencia en memoria de DataFrames grandes en PySpark.
Objetivo de Evaluación: Medir la aceleración en consultas repetitivas de agregación.

EXP-04
Entorno: Databricks
Descripción del Experimento: Particionamiento y optimización de tablas Delta por estadio (Estadio Max Agustín).
Objetivo de Evaluación: Comparar escaneo completo de tabla vs. partition pruning.

👥 Equipo de Trabajo
Proyecto desarrollado para la carrera de Ingeniería de Sistemas — Universidad Privada del Norte (UPN, Sede Los Olivos):

Anderson Bartolomé Valencia (@asnderua)
Diego Huamanccoli Chavez
Zbinher Irigoin Tamara
Juan Taculi Galindo
