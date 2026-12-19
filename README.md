
# Invernadero automatizado – Proyecto IHM

## Descripción del proyecto

Proyecto desarrollado para la asignatura de Interacción
Hombre-Máquina (IHM).

La aplicación permite supervisar y gestionar tres
invernaderos automatizados desde una interfaz gráfica
adaptada a las necesidades del responsable agrícola
y del técnico de automatización.

## Funcionalidades

- Supervisión general de los tres invernaderos.
- Consulta de las condiciones ambientales.
- Configuración del riego y del clima.
- Supervisión y control de actuadores.
- Consulta y reconocimiento de alarmas.
- Consulta de históricos ambientales mediante gráficas.
- Consulta y filtrado del histórico de incidencias.

## Tecnologías utilizadas

- Qt 6.10.
- Qt Quick y QML.
- C++.
- CMake.
- Qt Creator.
- Figma para el diseño del prototipo.
- GitHub para el control de versiones.

## Resoluciones de pantalla

La interfaz está diseñada para adaptarse a dos
entornos de utilización:

- Panel táctil de 1024 × 600 píxeles.
- Ordenador de oficina de 1920 × 1080 píxeles.

## Estructura del proyecto

- Main.qml: ventana principal y navegación.
- main.cpp: punto de entrada de la aplicación.
- CMakeLists.txt: configuración de compilación.
- components/: componentes gráficos reutilizables.
- pages/: pantallas de la aplicación.

## Instrucciones de compilación y ejecución

1. Descargar o clonar este repositorio.
2. Abrir Qt Creator.
3. Seleccionar File > Open File or Project.
4. Abrir el archivo CMakeLists.txt.
5. Seleccionar un kit compatible con Qt 6.10.
6. Pulsar Configure Project.
7. Compilar y ejecutar la aplicación mediante
   el botón Run o Ctrl + R.

## Estado del desarrollo

Actualmente se dispone de un prototipo navegable
con las siete pantallas principales implementadas
en QML y datos de demostración.

Queda pendiente la integración con el simulador C++,
el almacenamiento persistente del histórico de
incidencias y la evaluación con usuarios.

## Mejoras de usabilidad e interfaz

Tras una revisión heurística y de los criterios de diseño
de interfaces industriales, se han incorporado las siguientes
mejoras:

- Unificación de colores, botones y componentes.
- Uso de fondos neutros y colores asociados a estados del sistema.
- Adaptación de los controles a pantallas táctiles.
- Validación de horarios, consignas y valores introducidos.
- Confirmación de operaciones antes de aplicar cambios.
- Bloqueo de controles no disponibles.
- Gestión de alarmas según su prioridad y reconocimiento.
- Información sobre causas, consecuencias y actuaciones.
- Gráficas ambientales interactivas.
- Filtrado y consulta del histórico de incidencias.

## Estado actual del desarrollo

La interfaz QML está implementada y permite navegar entre
las siete pantallas y realizar operaciones con datos de
demostración.

Quedan pendientes:

- Integración con el simulador mediante C++.
- Sincronización de datos entre pantallas.
- Almacenamiento persistente de históricos.
- Validación final en ambas resoluciones.
- Pruebas de los cuatro escenarios de fallo.
- Evaluación con usuarios.
