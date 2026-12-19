
cmake_minimum_required(VERSION 3.16)

project(INVERNADERO VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick)

qt_standard_project_setup(REQUIRES 6.10)

# Contenido importado
if (EXISTS "${CMAKE_CURRENT_LIST_DIR}/importedcontent/CMakeLists.txt")
    add_subdirectory(${CMAKE_CURRENT_LIST_DIR}/importedcontent)
endif()

# Ejecutable principal
qt_add_executable(appINVERNADERO
    main.cpp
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

        # COMPONENTES
        components/Cabecera.qml
        components/Navegacion.qml
        components/TarjetaInvernadero.qml
        components/SelectorInvernadero.qml
)

set_target_properties(appINVERNADERO PROPERTIES
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING
        ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(appINVERNADERO
    PRIVATE Qt6::Quick
)

install(TARGETS appINVERNADERO
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
