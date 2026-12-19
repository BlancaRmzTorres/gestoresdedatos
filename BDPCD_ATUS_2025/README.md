# BDPCD — Análisis de accidentes de tránsito terrestre en México, ATUS 2025

## Descripción

Proyecto de análisis de los registros de Accidentes de Tránsito Terrestre (ATUS) 2025 del INEGI. Integra preparación de datos con Python, almacenamiento documental en MongoDB Atlas, consultas analíticas y un dashboard interactivo en Streamlit con visualización geográfica mediante cartografía GeoJSON del INEGI.

## 1. Ejecución del proyecto en otra computadora (Windows)

### Requisitos

- Windows 10/11 de 64 bits (se recomienda x64). Se admiten Python 3.11, 3.12 o 3.13 de 64 bits; la versión original del proyecto fue Python 3.11. **No es necesario instalar Python previamente si WinGet está disponible**: el iniciador ofrece instalar Python 3.13 para el usuario actual.
- Para la instalación automática de Python se requiere WinGet (Instalador de aplicaciones de Windows), acceso a su fuente y permiso para instalar programas. Si está ausente o bloqueado, se indica la instalación manual.
- Conexión a Internet para instalar las dependencias, consultar MongoDB Atlas y cargar el mapa base.
- URI válida de conexión a MongoDB. El responsable del proyecto debe proporcionarla **por un canal privado** y autorizar previamente la IP pública de la computadora evaluadora en Atlas. Se recomienda una cuenta de base de datos con permiso de solo lectura sobre `bdpcd_atus`.
- Extraer el ZIP completo en una carpeta propia, o descargar la carpeta del proyecto desde GitHub. Conservar la estructura de archivos y subcarpetas.

**No se requiere instalar MongoDB Server, descargar nuevamente los datos ATUS, ejecutar el pipeline ni reconstruir los catálogos para evaluar el dashboard.** Se consulta la base existente en Atlas.

### Inicio rápido (recomendado)

1. Abrir la carpeta extraída y ejecutar `iniciar_dashboard.bat` con doble clic.
2. El iniciador verifica si existe un entorno virtual válido o una versión compatible de Python. Si no encuentra ninguno, solicita autorización mediante `S/N`: escribe `S` para instalar Python 3.13 mediante WinGet o `N` para cancelar. No cambia ni desinstala una versión existente.
3. El programa crea el entorno virtual si no existe e instala o verifica las dependencias de `requirements.txt`. Si el entorno anterior está dañado, solicita renombrar la carpeta `.venv` antes de reintentar, sin borrarla.
4. Si no existe la variable `MONGODB_URI`, pegar la URI facilitada de forma privada cuando se solicite y presionar Enter; la entrada no muestra los caracteres. No introducir la URI en el código ni en GitHub.
5. El programa comprueba la conexión, los conteos de las tres colecciones y una agregación de lectura. Si todo está disponible, inicia Streamlit.
6. Abrir `http://localhost:8501` si el navegador no se inicia automáticamente; si la terminal indica otro puerto, utilizar la URL mostrada allí.
7. Mantener la terminal abierta mientras se utiliza el dashboard. Para detenerlo, presionar Ctrl+C.

La URI ingresada de forma interactiva solo está disponible durante la ejecución del programa y su proceso hijo; no se guarda en archivos ni se pasa como argumento de consola.

### Si Python no está instalado y WinGet no funciona

Si el instalador automático falla, descarga Python 3.13 de 64 bits desde [Python.org](https://www.python.org/downloads/windows/), instálalo para el usuario actual y habilita su acceso desde la terminal. Cierra la ventana del iniciador y vuelve a ejecutarlo. Si la computadora tiene restricciones institucionales de instalación, solicita autorización al administrador. El iniciador no intenta eludirlas.

Referencia del instalador automático: [comando winget install (Microsoft Learn)](https://learn.microsoft.com/es-es/windows/package-manager/winget/install).

### Inicio manual (PowerShell)

Desde la raíz del proyecto (la carpeta que contiene `app.py`), ejecutar:

```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe verificar_conexion.py --iniciar
```

No es necesario activar el entorno virtual ni modificar la política de ejecución de PowerShell. Si el comando `python` no existe, utilizar `py -3.11`, `py -3.12` o `py -3.13` según la versión instalada, para crear el entorno.

## 2. Verificar la conexión y ejecutar consultas

Desde la misma carpeta, con las dependencias instaladas:

```powershell
.\.venv\Scripts\python.exe verificar_conexion.py
```

Si no hay una URI configurada se solicitará de forma oculta. Se esperan los siguientes conteos de referencia (se muestran los conteos reales y se avisa si cambiaron):

| Colección dentro de `bdpcd_atus` | Documentos de referencia |
| --- | ---: |
| `accidentes_2025` | 379,643 |
| `catalogo_entidades` | 32 |
| `catalogo_municipios` | 2,478 |

Además se comprueba `ping`, una agregación de lectura y la existencia de los 33 archivos GeoJSON. No se realizan operaciones de escritura.

Para ejecutar el conjunto de consultas analíticas existente, sin exponer la URI en comandos:

```powershell
.\.venv\Scripts\python.exe verificar_conexion.py --consultas
```

También se puede ejecutar `consultas_atus.py` directamente con el Python del entorno virtual si ya está configurada la variable `MONGODB_URI`.

## 3. Dashboard e integración con la base de datos

- Indicador de conexión basado en el ping y conteo real de la colección, con los conteos de catálogos.
- Indicadores de accidentes, fallecidos, lesionados y registros de vehículos.
- Filtros por mes, entidad federativa, tipo, causa registrada y detalle municipal.
- Gráficas de distribución por mes, tipo, entidad y causa; víctimas y vehículos.
- Mapas coropléticos por entidad y municipio mediante polígonos GeoJSON; no muestran la ubicación exacta de accidentes.
- Tablas de los resultados por tipo y víctimas.

Los filtros generan consultas sobre las colecciones MongoDB existentes; las cifras no proceden de tablas estáticas del informe. Los nombres geográficos se obtienen de los catálogos. Las geometrías se leen desde `data/geografia/`.

**Prueba sugerida para la evaluación:** iniciar el dashboard, comprobar el indicador verde de conexión y el conteo general, cambiar el mes o la entidad y verificar que los indicadores y gráficas se actualizan; seleccionar un estado en el detalle municipal para visualizar su mapa.

## 4. Componentes y estructura

```text
BDPCD_ATUS_2025/
├── app.py
├── iniciar_dashboard.bat
├── verificar_conexion.py
├── consultas_atus.py
├── requirements.txt
├── README.md
├── .gitignore
├── EVIDENCIAS.md
├── INFORME_TERCERA_ENTREGA.md
├── diccionario_datos.md
├── modelo_nosql.md
├── resultados_consultas_atus.txt
├── importar_catalogos_inegi.py
├── reconstruir_catalogos_inegi.py
├── data/
│   ├── geografia/
│   │   ├── entidades.geojson
│   │   └── municipios_01.geojson ... municipios_32.geojson
│   └── processed/
│       └── reporte_calidad.json
└── scripts/
    ├── pipeline_atus.py
    └── descargar_geometrias_inegi.py
```

Documentación complementaria:
- [Informe de resultados](INFORME_TERCERA_ENTREGA.md).
- [Diccionario de datos](diccionario_datos.md).
- [Modelo NoSQL](modelo_nosql.md).
- [Evidencias](EVIDENCIAS.md).
- [Salida de consultas](resultados_consultas_atus.txt).
- [Reporte de calidad](data/processed/reporte_calidad.json).

## 5. Datos, cartografía y mantenimiento (no requerido para ejecutar)

Los archivos originales y procesados de ATUS no se versionan por su tamaño. Para reproducir el procesamiento, el CSV oficial debe ubicarse en `data/raw/atus_anual_2025.csv`.

- `scripts/pipeline_atus.py`: prepara, limpia, valida y exporta datos; con la URI configurada puede eliminar datos de la colección destino antes de recargarla.
- `importar_catalogos_inegi.py`: importador original; incluye geometrías en MongoDB y puede superar la cuota del clúster.
- `reconstruir_catalogos_inegi.py`: sustituye ambas colecciones de catálogos por versiones ligeras.
- `scripts/descargar_geometrias_inegi.py`: descarga geometrías a archivos locales; no modifica MongoDB. Si falta cartografía, se puede recuperar con:

```powershell
.\.venv\Scripts\python.exe scripts/descargar_geometrias_inegi.py
```

**No ejecutar los scripts de carga o de reconstrucción durante la evaluación.** Se conservan para documentar el proceso, no forman parte del inicio del dashboard.

## 6. Solución de problemas y seguridad

| Problema | Acción recomendada |
| --- | --- |
| No se reconoce Python | Ejecutar el iniciador y autorizar la instalación automática. Si no funciona, instalar Python 3.13 de 64 bits desde Python.org y reabrir el iniciador. |
| Entorno virtual inválido | Renombrar `.venv` como `.venv_anterior` y ejecutar de nuevo. No se borran archivos automáticamente. |
| Error de instalación | Revisar Internet y ejecutar nuevamente el iniciador. |
| Timeout o error DNS | Comprobar Internet, resolución DNS, disponibilidad de Atlas e IP autorizada. |
| Error de autenticación o permisos | Confirmar la URI y el usuario de lectura con el responsable del proyecto. |
| Falta el mapa | Extraer todos los GeoJSON en `data/geografia/` y verificar Internet para el mapa base. |
| No aparecen registros | Ejecutar el verificador; comprobar colecciones y filtros. |

- No versionar `.venv/`, credenciales, archivos `.env`, CSV/ZIP originales ni archivos JSONL de gran tamaño.
- Mantener las credenciales fuera del repositorio; entregarlas solo por un canal privado.
- Conservar los GeoJSON: el archivo estatal supera 25 MB, por lo que conviene subir la carpeta mediante Git (en un clon del repositorio correcto), no desde el cargador web si este rechaza el archivo.
- Los resultados reportados corresponden a la ejecución analítica documentada; las discrepancias de variables y las limitaciones se describen en el informe y el diccionario.

## Fuente

Instituto Nacional de Estadística y Geografía (INEGI), Accidentes de Tránsito Terrestre en Zonas Urbanas y Suburbanas (ATUS), año 2025.
