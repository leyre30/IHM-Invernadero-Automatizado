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
- Qt SQL (SQLite).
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

- main.cpp: crea el simulador y la lógica, y carga la interfaz.
- Main.qml: ventana principal y navegación.
- components/: componentes gráficos reutilizables.
- pages/: pantallas de la aplicación.
- src/Supervisor: lógica en C++. Lee el simulador, aplica el
  control automático y detecta las alarmas.
- src/Historico: guarda incidencias, eventos, medidas y ajustes
  en un fichero SQLite.
- simulador/SimuladorInvernadero: simulador **provisional** hecho
  por el grupo.
- CMakeLists.txt: configuración de compilación.

La clase Supervisor es la única que habla con el simulador. Para
usar otro simulador solo hay que adaptar esa clase y la ventana
PanelSimulador.qml.

## Instrucciones de compilación y ejecución

1. Descargar o clonar este repositorio.
2. Abrir Qt Creator.
3. Seleccionar File > Open File or Project.
4. Abrir el archivo CMakeLists.txt.
5. Seleccionar un kit compatible con Qt 6.10.
6. Pulsar Configure Project.
7. Compilar y ejecutar la aplicación mediante
   el botón Run o Ctrl + R.

## Cómo provocar los fallos

Al ejecutar la aplicación se abre también la ventana
«Simulador · provocar fallos» (si se cierra, vuelve con F2).
Se elige el invernadero y se activa el fallo:

| Fallo | Qué debe pasar |
|---|---|
| Helada | En unos 30 segundos la temperatura baja de 2 °C y salta una alarma crítica. |
| Bomba averiada | Alarma alta. La bomba se para y su control se bloquea. |
| Sensor sin datos | Alarma alta. La temperatura interior muestra «Sin datos». |
| Corte de agua | Alarma crítica. El riego aparece como interrumpido. |

Al desactivar el fallo, la alarma desaparece y queda como
«Finalizada» en el histórico de incidencias.

## Dónde se guarda el histórico

En el fichero historico.sqlite, dentro de la carpeta de datos del
usuario. La ruta exacta aparece en la consola de Qt Creator al
iniciar la aplicación.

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

La aplicación está conectada a un simulador provisional y responde
a los cuatro fallos.

Quedan pendientes:

- Sustituir el simulador provisional por el de la asignatura.
- Evaluación con usuarios.

## Uso de herramientas de IA

Se ha utilizado Claude (Anthropic) para programar el simulador
provisional, las clases Supervisor e Historico, la ventana
PanelSimulador.qml y la conexión de las pantallas QML con C++.
