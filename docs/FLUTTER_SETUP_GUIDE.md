# Flutter开发环境配置指南

## 1. 必须安装的软件

### 1.1 Flutter SDK
- 下载地址：https://flutter.dev/docs/get-started/install
- 安装步骤：
  1. 下载适合你操作系统的Flutter SDK压缩包
  2. 解压到你选择的目录（例如：C:\src\flutter）
  3. 将Flutter的bin目录添加到系统环境变量Path中

### 1.2 开发工具（二选一）
- **Android Studio**（推荐）：https://developer.android.com/studio
  - 安装后需要安装Flutter和Dart插件
- **VS Code**：https://code.visualstudio.com/
  - 安装后需要安装Flutter和Dart扩展

### 1.3 平台依赖

#### iOS开发（仅Mac系统可用）
- Xcode 13.0或更高版本
- CocoaPods

#### Android开发
- Android Studio中的Android SDK
- Android NDK
- Java JDK 8或更高版本

## 2. 配置步骤

### 2.1 运行Flutter Doctor
安装完成后，打开终端运行以下命令检查环境配置：
```bash
flutter doctor
```

### 2.2 解决依赖问题
根据`flutter doctor`的输出，解决所有依赖问题：
- 安装缺失的插件
- 配置Android许可证
- 安装CocoaPods（iOS开发）

## 3. 初始化项目

环境配置完成后，在项目目录中运行：
```bash
flutter create .
```

## 4. 运行项目

### iOS（仅Mac）
```bash
flutter run -d ios
```

### Android
```bash
flutter run -d android
```

## 注意事项
- iOS开发必须使用Mac系统，因为需要Xcode
- Android开发可以在Windows、Mac或Linux系统上进行
- 首次运行可能需要下载大量依赖，时间较长

请先完成上述环境配置，然后继续开发。