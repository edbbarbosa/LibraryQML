cmake_minimum_required(VERSION 3.16)

project(LibraryQML VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick Sql LinguistTools)

qt_standard_project_setup(REQUIRES 6.10)

# Content of downloaded design from Figma to Qt or similar
if (EXISTS "${CMAKE_CURRENT_LIST_DIR}/importedcontent/CMakeLists.txt")
    add_subdirectory(${CMAKE_CURRENT_LIST_DIR}/importedcontent)
endif()

qt_add_executable(appLibraryQML
    src/main.cpp
)

qt_add_qml_module(appLibraryQML
    URI LibraryQML
    QML_FILES
        src/Main.qml
        src/AddBookWindow.qml
        src/ConfigWindow.qml
    SOURCES
        src/config.h
        src/config.cpp
        src/db.h
        src/db.cpp
)

qt_add_translations(appLibraryQML
    TS_FILES
        translations/LibraryQML_pt.ts
    RESOURCE_PREFIX "/i18n"
    LUPDATE_OPTIONS -no-obsolete
)

target_include_directories(appLibraryQML
    PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/src
)

# Qt for iOS sets MACOSX_BUNDLE_GUI_IDENTIFIER automatically since Qt 6.1.
# If you are developing for iOS or macOS you should consider setting an
# explicit, fixed bundle identifier manually though.
set_target_properties(appLibraryQML PROPERTIES
#    MACOSX_BUNDLE_GUI_IDENTIFIER com.example.appLibraryQML
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(appLibraryQML
    PRIVATE Qt6::Quick Qt6::Sql
)

install(TARGETS appLibraryQML
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
