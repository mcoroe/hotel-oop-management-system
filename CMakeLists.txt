cmake_minimum_required(VERSION 3.21)

project(co_hotel VERSION 1.0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_AUTOUIC ON)

find_package(Qt6 REQUIRED COMPONENTS Core Gui Qml Quick QuickControls2 Quick3D)

set(APP_ICON_RESOURCE "")
if(WIN32)
    set(APP_ICON_RESOURCE "${CMAKE_CURRENT_SOURCE_DIR}/app_icon.rc")
endif()

qt_add_executable(co_hotel
    MANUAL_FINALIZATION
    main.cpp
    src/hotelcore.h
    src/hotelbridge.h
    src/hotelbridge.cpp
    ${APP_ICON_RESOURCE}
)

qt_add_qml_module(co_hotel
    URI co_hotel
    VERSION 1.0
    QML_FILES
        qml/Main.qml
        qml/CoverView.qml
        qml/HotelScene.qml
        qml/GlbRuntimeLoader.qml
        qml/GlbRuntimeLoaderHelpers.qml
        qml/LoadingOverlay.qml
    RESOURCE_PREFIX "/"
)

target_include_directories(co_hotel PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/src)
target_compile_definitions(co_hotel PRIVATE CO_HOTEL_SOURCE_DIR="${CMAKE_SOURCE_DIR}")

target_link_libraries(co_hotel PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Qml
    Qt6::Quick
    Qt6::QuickControls2
    Qt6::Quick3D
)

# Copy 3D models next to the executable so RuntimeLoader can load them at runtime.
add_custom_command(TARGET co_hotel POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E make_directory "$<TARGET_FILE_DIR:co_hotel>/3d_modula"
    COMMAND ${CMAKE_COMMAND} -E copy_directory
        "${CMAKE_SOURCE_DIR}/3d_modula"
        "$<TARGET_FILE_DIR:co_hotel>/3d_modula"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_SOURCE_DIR}/3d_modula/man.glb"
        "$<TARGET_FILE_DIR:co_hotel>/3d_modula/man.glb"
    COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${CMAKE_SOURCE_DIR}/3d_modula/restaurant_in_the_evening.glb"
        "$<TARGET_FILE_DIR:co_hotel>/3d_modula/restaurant_in_the_evening.glb"
    COMMENT "Copying 3d_modula GLB assets next to co_hotel executable"
)

# Keep console visible in Debug for QML error diagnosis; hide in Release.
if(CMAKE_BUILD_TYPE STREQUAL "Release")
    set_target_properties(co_hotel PROPERTIES WIN32_EXECUTABLE TRUE)
else()
    set_target_properties(co_hotel PROPERTIES WIN32_EXECUTABLE FALSE)
endif()
set_target_properties(co_hotel PROPERTIES MACOSX_BUNDLE FALSE)

qt_finalize_executable(co_hotel)


