# Android Studio 安装与配置指南

## 1. 下载 Android Studio

### 1.1 访问官方下载页面
- 打开浏览器，访问 [Android Studio 官方下载页](https://developer.android.com/studio/index.html?hl=zh-cn)
- 点击 "下载 Android Studio"

### 1.2 选择适合的版本
- 选择 "Windows" 平台
- 勾选 "我已阅读并同意上述条款及条件"
- 点击 "下载 Android Studio Electric Eel | 2022.1.1 Patch 2"

## 2. 安装 Android Studio

### 2.1 运行安装程序
- 找到下载的安装包（通常在 Downloads 文件夹中）
- 双击运行安装程序

### 2.2 安装向导
1. **欢迎界面**：点击 "Next"
2. **选择组件**：
   - 勾选 "Android Studio"
   - 勾选 "Android Virtual Device"（可选，用于创建模拟器）
   - 点击 "Next"
3. **安装位置**：
   - 建议安装到默认位置或没有中文和空格的路径（如 `D:\Android\Android Studio`）
   - 点击 "Next"
4. **开始菜单文件夹**：保持默认，点击 "Install"
5. **完成安装**：点击 "Finish"

## 3. 首次运行配置

### 3.1 启动 Android Studio
- 桌面会生成快捷方式，双击启动
- 或从开始菜单找到 "Android Studio"

### 3.2 导入设置
- 首次运行会询问是否导入之前的设置，选择 "Do not import settings"，点击 "OK"

### 3.3 安装向导
1. **欢迎界面**：点击 "Next"
2. **安装类型**：选择 "Standard"，点击 "Next"
3. **选择 UI 主题**：根据个人喜好选择 "Light" 或 "Dark"，点击 "Next"
4. **SDK 组件安装**：
   - 会显示将要安装的 SDK 组件和占用空间
   - 点击 "Next"
5. **许可证协议**：勾选所有协议，点击 "Finish"
6. **等待安装**：安装过程可能需要几分钟，取决于网络速度
7. **完成**：点击 "Finish"

## 4. 配置 Flutter 与 Android SDK

### 4.1 获取 Android SDK 路径
1. 打开 Android Studio
2. 点击 "More Actions" → "SDK Manager"
3. 在 "SDK Platforms" 标签页，记下 "Android SDK Location" 路径（如 `D:\Android\Sdk`）

### 4.2 配置 Flutter Android SDK 路径
- 打开终端，运行以下命令：
  ```bash
  flutter config --android-sdk "你的Android SDK路径"
  ```
  例如：
  ```bash
  flutter config --android-sdk "D:\Android\Sdk"
  ```

### 4.3 安装必要的 SDK 工具
1. 在 SDK Manager 中，切换到 "SDK Tools" 标签页
2. 勾选以下选项：
   - "Android SDK Build-Tools"
   - "Android SDK Platform-Tools"
   - "Android Emulator"
   - "Android SDK Command-line Tools (latest)"
3. 点击 "Apply" 安装

## 5. 配置 Android 许可证

- 打开终端，运行以下命令：
  ```bash
  flutter doctor --android-licenses
  ```
- 按照提示，输入 `y` 接受所有许可证

## 6. 创建 Android 虚拟设备 (AVD)

### 6.1 打开 AVD Manager
- 在 Android Studio 中，点击 "More Actions" → "AVD Manager"

### 6.2 创建 AVD
1. 点击 "Create Virtual Device..."
2. **选择设备**：选择一个适合的设备（如 Pixel 5），点击 "Next"
3. **选择系统镜像**：
   - 选择一个较新的 Android 版本（如 API 33 - Android 13.0）
   - 点击 "Download" 下载镜像（如果未下载）
   - 点击 "Next"
4. **配置 AVD**：保持默认设置，点击 "Finish"

## 7. 验证配置

- 打开终端，运行 `flutter doctor`
- 检查输出，确保 Android toolchain 部分显示为 `[√]`

## 8. 运行 Flutter 应用

### 8.1 连接设备
- 可以使用物理 Android 设备（需要开启 USB 调试）或虚拟设备

### 8.2 运行应用
- 在项目目录中，运行以下命令：
  ```bash
  flutter run
  ```
- 或在 Android Studio 中，点击绿色运行按钮

## 注意事项

1. **路径问题**：确保所有安装路径都没有中文和空格
2. **磁盘空间**：Android Studio 和 SDK 需要至少 10GB 可用空间
3. **网络问题**：安装过程需要稳定的网络连接
4. **性能问题**：虚拟设备需要足够的 RAM 和 CPU 资源

## 常见问题解决

### 问题 1：无法下载 SDK 组件
- 解决方案：配置 Android Studio 代理或使用国内镜像源

### 问题 2：虚拟设备运行缓慢
- 解决方案：启用 CPU 虚拟化（在 BIOS 中开启），或使用物理设备测试

### 问题 3：Flutter 无法识别 Android 设备
- 解决方案：确保 USB 调试已开启，或重新安装 USB 驱动

完成以上步骤后，您就可以在 Android 设备上开发和测试 Flutter 应用了！