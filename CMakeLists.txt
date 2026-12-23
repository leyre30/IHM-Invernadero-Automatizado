
cmake_minimum_required(VERSION 3.16)

project(INVERNADERO VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 Sql)

qt_standard_project_setup(REQUIRES 6.10)

# Singleton de estilos (práctica S8 / S9)
set_source_files_properties(components/Estilo.qml PROPERTIES
    QT_QML_SINGLETON_TYPE TRUE
)

# Contenido importado
if (EXISTS "${CMAKE_CURRENT_LIST_DIR}/importedcontent/CMakeLists.txt")
    add_subdirectory(${CMAKE_CURRENT_LIST_DIR}/importedcontent)
endif()

# Ejecutable principal
qt_add_executable(appINVERNADERO
    main.cpp

    # LÓGICA
    src/Supervisor.h
    src/Supervisor.cpp
    src/Historico.h
    src/Historico.cpp

    # SIMULADOR
    simulador/SimuladorInvernadero.h
    simulador/SimuladorInvernadero.cpp
)

target_include_directories(appINVERNADERO
    PRIVATE src simulador
)

# Archivos QML de la aplicación
qt_add_qml_module(appINVERNADERO
    URI INVERNADERO
    VERSION 1.0

    QML_FILES
        Main.qml

        # PANTALLAS
        pages/Principal.qml
        pages/Invernadero.qml
        pages/RiegoyClima.qml
        pages/Actuadores.qml
        pages/Alarmas.qml
        pages/DetalleAlarma.qml
        pages/HistoricosAmbientales.qml
        pages/HistoricoIncidencias.qml
        pages/Configuracion.qml

        # COMPONENTES
        components/Estilo.qml
        components/BotonApp.qml
        components/PestanaCarpeta.qml
        components/Cabecera.qml
        components/Navegacion.qml
        components/TarjetaInvernadero.qml
        components/SelectorInvernadero.qml
        components/PanelSimulador.qml
)

set_target_properties(appINVERNADERO PROPERTIES
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING
        ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(appINVERNADERO
    PRIVATE Qt6::Quick Qt6::QuickControls2 Qt6::Sql
)

install(TARGETS appINVERNADERO
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
