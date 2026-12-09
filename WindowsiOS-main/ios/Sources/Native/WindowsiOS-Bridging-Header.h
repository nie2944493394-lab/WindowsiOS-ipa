/* SPDX-License-Identifier: GPL-2.0-or-later */
#import "winios_bridge.h"
#include "winios_jit.h"

/// 动态安装 UIHingeInteraction（iOS 27.1+ 才存在的类型，运行时探测）。
/// 成功返回非 nil 的 interaction 对象，失败返回 nil。
id _Nullable WinIOSInstallHingeInteraction(id _Nullable view, void (^ _Nonnull callback)(int status, double angleDegrees));
