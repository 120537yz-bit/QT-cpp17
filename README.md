# DailyKit 记事本

<p align="center">
  <img src="https://raw.githubusercontent.com/120537yz-bit/Qt6.5.3/main/1.png" width="700">
</p>


一个可运行的 Qt 6.5 / C++17 / Qt Quick 记事本示例，使用 SQLite 在本机保存笔记。
支持桌面端 window, linux, macos,  移动端: 安卓系统，苹果系统，鸿蒙系统(需要在qt6.12版本及以上进行编译)   

## 功能
- 新建笔记
- 查看笔记列表
- 编辑并保存笔记
- 删除笔记
- 重启程序后笔记仍然保留

## 环境
- Qt 6.5 或更高版本
- Qt Creator
- C++17 编译器（当前可使用 MSVC 2019 64-bit）
- Qt 模块：Quick、Quick Controls 2、Sql
- SQLite 驱动：QSQLITE（通常随 Qt SQL 模块提供）

## 打开和编译
1. 解压项目。
2. Qt Creator 选择“打开文件或项目”。
3. 选择根目录下的 `CMakeLists.txt`。
4. 选择已安装的 Desktop Qt 6.5 MSVC 2019 64-bit Kit。
5. 等待 CMake 配置完成，点击运行。

## 数据库位置
程序通过 `QStandardPaths::AppDataLocation` 获取应用数据目录，数据库文件名为 `notes.db`。
Windows 下实际目录由 Qt 根据组织名和应用名决定。

## Android / iOS
本工程当前以桌面 Kit 验证。后续配置 Android / iOS Kit 后，可继续适配移动端；iOS 正式构建和签名需要 macOS + Xcode。
