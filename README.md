# 一键解锁助手

一个轻量的 macOS AppleScript 工具，用于移除用户选定项目上的 <code>com.apple.quarantine</code> 扩展属性，并尝试打开或挂载对应项目。

## 使用前请了解

macOS 的隔离标记用于提示文件来自互联网。移除它会绕过 Gatekeeper 的这项下载来源提示；这**不代表文件已经安全**。只对你信任、且确认来源的文件使用本工具。选择普通文件时，工具只处理该文件；选择文件夹时，会递归处理其中的项目。DMG、ZIP、PKG 和 XIP 等容器作为单个文件处理，不会检查或修改容器内部内容。挂载 DMG 后，如果里面的 App 仍显示隔离提示，请单独选择该 App 处理。请勿对来源不明的软件运行此工具。

该项目目前使用本机 ad-hoc 签名，不提供 Developer ID 签名或 Apple 公证。首次打开时，macOS 可能仍会显示安全提示；请根据你对文件来源的判断决定是否继续。

## 获取和构建

要求 macOS 11 或更新版本。仓库发布源码，你可以在自己的 Mac 上构建：

    git clone https://github.com/overspread/macos-quarantine-unlocker.git
    cd macos-quarantine-unlocker
    ./build.sh

构建结果位于 <code>dist/</code>：

- <code>一键解锁助手.app</code>
- <code>一键解锁助手-macOS.zip</code>

也可以从 GitHub Actions 最近一次成功的构建下载 ZIP artifact。
GitHub Release 中的版本下载包使用 ASCII 文件名：<code>quarantine-unlocker-macos-vX.Y.Z.zip</code>。

## 使用

双击应用后，从列表选择已安装的 App，或选择“浏览文件…”来挑选一个或多个文件。要处理文件夹，请将文件夹拖到应用图标上。也可以拖入 App、DMG、ZIP、PKG 或 XIP 文件。应用会尝试打开 <code>.app</code>、挂载 <code>.dmg</code>、用系统默认应用打开 <code>.zip</code>，或在所选文件夹中查找并打开 App。

每个项目开始处理前，应用都会显示路径并要求你确认。确认后，普通文件仅移除自身的隔离标记；文件夹会递归移除自身及其子项目的隔离标记。DMG、ZIP、PKG 和 XIP 内部内容不会被检查或修改。处理后，应用会尝试打开或挂载所选项目。

## 开发和检查

    ./build.sh
    /usr/bin/codesign --verify --deep --strict "dist/一键解锁助手.app"

## 许可

本项目以 MIT License 发布，详见 [LICENSE](LICENSE)。

---

# One-click Quarantine Unlocker

A small macOS AppleScript utility that removes the <code>com.apple.quarantine</code> extended attribute from a selected item, then attempts to open or mount it.

## Read before use

macOS quarantine metadata helps warn you that a file came from the internet. Removing it bypasses that download-origin warning from Gatekeeper; it **does not make a file safe**. Use this tool only with files whose source you trust and have verified. A regular file is processed on its own; a selected folder is processed recursively. DMG, ZIP, PKG, and XIP containers are treated as single files, and their contents are not inspected or changed. If an app inside a mounted DMG still shows a quarantine warning, select that app separately. Do not use this tool to run software from an unknown source.

This project currently uses an ad-hoc local signature. It is not signed with a Developer ID certificate or notarized by Apple. macOS may still show a security warning the first time you open it; decide whether to continue based on the file's source.

## Get and build

Requires macOS 11 or later. The repository distributes source code; build it on your Mac:

    git clone https://github.com/overspread/macos-quarantine-unlocker.git
    cd macos-quarantine-unlocker
    ./build.sh

The build creates these files under <code>dist/</code>:

- <code>一键解锁助手.app</code>
- <code>一键解锁助手-macOS.zip</code>

You can also download the ZIP artifact from the latest successful GitHub Actions build.
Versioned GitHub Release downloads use the ASCII filename <code>quarantine-unlocker-macos-vX.Y.Z.zip</code>.

## Use

Open the app and choose an installed app from the list, or choose “Browse…” to select one or more files. To process a folder, drop it onto the app icon. You can also drop an app, DMG, ZIP, PKG, or XIP file onto the icon. The app attempts to open <code>.app</code> files, mount <code>.dmg</code> images, open <code>.zip</code> files with the default system app, or find and open an app inside a selected folder.

Before processing each item, the app shows its path and asks you to confirm. After confirmation, it removes quarantine metadata from a regular file itself, or recursively from a selected folder and its children. It does not inspect or modify the contents of DMG, ZIP, PKG, or XIP containers. It then attempts to open or mount the selected item.

## Development and verification

    ./build.sh
    /usr/bin/codesign --verify --deep --strict "dist/一键解锁助手.app"

## License

Released under the MIT License; see [LICENSE](LICENSE).
