/* SPDX-License-Identifier: GPL-2.0-or-later
 *
 * UIHingeInteraction 只在 iOS 27.1+ SDK 中存在。
 * 为了让工程在 iOS 26.x SDK 上也能编译，这里完全用 ObjC 运行时动态构造，
 * 不引用任何编译期符号；运行时若类不存在则返回 nil。
 */
#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <objc/message.h>

typedef void (^WinIOSHingeCallback)(int status, double angleDegrees);

static void WinIOSDeliverHinge(id _Nullable update, WinIOSHingeCallback cb) {
    if (!cb) return;
    id hinge = nil;
    @try {
        if ([update respondsToSelector:NSSelectorFromString(@"valueForKey:")]) {
            hinge = [update valueForKey:@"hinge"];
        }
    } @catch (__unused NSException *e) { hinge = nil; }

    if (!hinge || hinge == [NSNull null]) {
        cb(0, -1.0);
        return;
    }

    int status = 0;
    double angle = 0.0;
    @try {
        id s = [hinge valueForKey:@"status"];
        if ([s respondsToSelector:NSSelectorFromString(@"intValue")]) status = [s intValue];
    } @catch (__unused NSException *e) {}
    @try {
        id a = [hinge valueForKey:@"angle"];
        if ([a respondsToSelector:NSSelectorFromString(@"doubleValue")]) angle = [a doubleValue];
    } @catch (__unused NSException *e) {}

    cb(status, angle * 180.0 / M_PI);
}

/// 动态创建 UIHingeInteraction 并挂到 view 上；SDK/设备不支持时返回 nil。
id _Nullable WinIOSInstallHingeInteraction(id _Nullable view, WinIOSHingeCallback callback) {
    if (!view || !callback) return nil;

    Class cls = NSClassFromString(@"UIHingeInteraction");
    if (!cls) return nil;

    void (^handler)(id, id) = ^(id interaction, id update) {
        WinIOSDeliverHinge(update, callback);
    };

    id made = nil;
    NSArray<NSString *> *ctorNames = @[
        @"initWithHandler:",
        @"initWithUpdateHandler:",
        @"initWithHingeHandler:",
        @"initWithCallback:",
    ];

    for (NSString *name in ctorNames) {
        SEL sel = NSSelectorFromString(name);
        if (![cls instancesRespondToSelector:sel]) continue;
        id (*send)(id, SEL, id) = (void *)objc_msgSend;
        @try {
            made = send([cls alloc], sel, handler);
        } @catch (__unused NSException *e) { made = nil; }
        if (made) break;
    }

    if (!made) {
        SEL initSel = NSSelectorFromString(@"init");
        if ([cls instancesRespondToSelector:initSel]) {
            id (*send0)(id, SEL) = (void *)objc_msgSend;
            @try { made = send0([cls alloc], initSel); } @catch (__unused NSException *e) { made = nil; }
            if (made) {
                for (NSString *name in @[@"setHandler:", @"setUpdateHandler:"]) {
                    SEL setSel = NSSelectorFromString(name);
                    if (![made respondsToSelector:setSel]) continue;
                    void (*send1)(id, SEL, id) = (void *)objc_msgSend;
                    @try { send1(made, setSel, handler); } @catch (__unused NSException *e) {}
                    break;
                }
            }
        }
    }

    if (!made) return nil;
    if (![made conformsToProtocol:NSProtocolFromString(@"UIInteraction")]) return nil;

    @try {
        if ([view respondsToSelector:NSSelectorFromString(@"addInteraction:")]) {
            void (*send2)(id, SEL, id) = (void *)objc_msgSend;
            send2(view, NSSelectorFromString(@"addInteraction:"), made);
        } else {
            return nil;
        }
    } @catch (__unused NSException *e) { return nil; }

    return made;
}
