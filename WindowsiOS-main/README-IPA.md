# WindowsiOS 未签名 IPA 构建

源项目：Leviidev / ammaar 的 WindowsiOS（Windows 11 24H2 ARM64 在非越狱 iOS 上以 JIT 速度运行）。

本仓库仅做一件事：在 GitHub macOS runner 上完成交叉编译依赖 → 编译 C 引擎 → 生成 Xcode 工程 → 打包未签名 ipa。

## 构建链

1. \`scripts/build_ios_deps.sh\`：交叉编译 libffi 3.5.0、glib 2.83.0、libslirp 4.9.1 为 arm64-apple-ios 静态库到 \`ios/deps/\`
2. \`make ios-lib\`：编译 core/host/devices 的 C 代码为 \`build/ios/libwinvm.a\`
3. \`xcodegen generate\`：按 \`ios/project.yml\` 生成 \`WindowsiOS.xcodeproj\`
4. \`xcodebuild archive\`：Release / iphoneos / 不签名
5. 组 Payload + zip → \`WindowsiOS-unsigned.ipa\`

## 签名改动

原 \`project.yml\` 绑定作者自己的开发者证书和 "WindowsiOS Duo Dev" 描述文件，已改为：
- \`CODE_SIGNING_ALLOWED: NO\`
- \`CODE_SIGNING_REQUIRED: NO\`
- 移除 \`DEVELOPMENT_TEAM\` / \`PROVISIONING_PROFILE_SPECIFIER\`

产物是未签名 ipa，用 TrollStore 直接装，或 Sideloadly / AltStore 自签。

## 运行前提（重要）

这个 App 是虚拟机，JIT 需要 debugger 附着：

- **iOS 26/27 TXM 设备**：需要 StikDebug 等工具附着，App 内 \`requestStikDebugJIT()\` 会通过 \`stikjit://\` URL scheme 唤起
- **TrollStore 设备**：可以直接跑，但 JIT 仍需 \`get-task-allow\`（entitlements 已保留）
- 未签名安装后若提示 "Waiting for TXM JIT"，说明需要先启动 StikDebug / LLDB

## 产物

Actions → 最近一次 run → Artifacts → \`WindowsiOS-ipa\`
