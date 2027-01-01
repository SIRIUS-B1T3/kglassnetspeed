cmake_minimum_required(VERSION 3.22)
project(kglassblur LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)

find_package(Qt6 REQUIRED COMPONENTS Core Gui Quick Qml)
find_package(KF6WindowSystem REQUIRED)

add_library(kglassblur MODULE
    plugin/kglassblurhelper.h
    plugin/kglassblurhelper.cpp
    plugin/kglassblurplugin.h
    plugin/kglassblurplugin.cpp
)

target_link_libraries(kglassblur PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Quick
    Qt6::Qml
    KF6::WindowSystem
)

set_target_properties(kglassblur PROPERTIES
    PREFIX "lib"
    LIBRARY_OUTPUT_DIRECTORY "${CMAKE_SOURCE_DIR}/contents/ui/kglassblur"
)
