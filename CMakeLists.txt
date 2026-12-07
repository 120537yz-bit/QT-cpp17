





# 项目	当前状态
# 工程名称	DailyKitNotepad
# 产品名称	DailyKit
# 版本号	1.0.0
# C++ 标准	C++17
# Qt 模块	Quick、QuickControls2、Sql
# 构建系统	CMake
# 数据库	Qt SQL / SQLite

# 我建议正式发布时使用下面的配置：
# 配置	建议值
# 应用名称	DailyKit
# 中文名称	DailyKit 记事本
# 包名	com.yunsdr.dailykit
# 版本号	1.0.0
# Version Code	1
# 开发者名称	你自己的开发者名称


# DailyKit
# 推荐方案
# 应用名称：DailyKit笔记

# 搜索关键词：
# - 极简记事
# - 简洁记事本
# - 离线笔记
# - 本地记事本
# - 日常记录
# 一句话简介： 简洁、轻量、无需联网的本地记事工具。



cmake_minimum_required(VERSION 3.21)

project(DailyKitNotepad VERSION 1.0.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.5 REQUIRED COMPONENTS Quick QuickControls2 Sql)

qt_standard_project_setup()

qt_add_executable(DailyKitNotepad
    main.cpp
    src/core/NoteController.h
    src/core/NoteController.cpp
)

qt_add_qml_module(DailyKitNotepad
    URI DailyKit
    VERSION 1.0
    QML_FILES
        qml/Main.qml
        RESOURCES android/AndroidManifest.xml android/build.gradle android/res/values/libs.xml
        RESOURCES android/AndroidManifest.xml android/build.gradle android/res/values/libs.xml
        RESOURCES android/AndroidManifest.xml android/build.gradle android/res/values/libs.xml android/gradle/wrapper/gradle-wrapper.jar android/gradle/wrapper/gradle-wrapper.properties android/gradle.properties android/gradlew android/gradlew.bat
        RESOURCES android/AndroidManifest.xml android/build.gradle android/res/values/libs.xml
        RESOURCES android/AndroidManifest.xml android/build.gradle android/res/values/libs.xml
        RESOURCES android/AndroidManifest.xml android/build.gradle android/res/values/libs.xml
)

target_include_directories(DailyKitNotepad PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/src
)

target_link_libraries(DailyKitNotepad PRIVATE
    Qt6::Quick
    Qt6::QuickControls2
    Qt6::Sql
)

set_target_properties(DailyKitNotepad PROPERTIES
    WIN32_EXECUTABLE TRUE
)

if(ANDROID)
    set_target_properties(DailyKitNotepad PROPERTIES
        QT_ANDROID_PACKAGE_SOURCE_DIR
            "${CMAKE_CURRENT_SOURCE_DIR}/android"
        QT_ANDROID_MIN_SDK_VERSION 23
        QT_ANDROID_TARGET_SDK_VERSION 35
        QT_ANDROID_VERSION_CODE 1
        QT_ANDROID_VERSION_NAME "1.0.0"
    )
endif()

# qt_finalize_executable(DailyKitNotepad)

