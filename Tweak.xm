#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <substrate.h>
#import <dlfcn.h>

static NSString * const VXDomain = @"com.versionx.manager";
static NSString * const VXPrefsPath = @"/var/mobile/Library/Preferences/com.versionx.manager.plist";
static NSString * const VXStatusPath = @"/var/mobile/versionx_status.txt";

static void VXWriteStatus(NSString *text) {
    [text writeToFile:VXStatusPath atomically:YES encoding:NSUTF8StringEncoding error:nil];
}

static NSString *VXReadValue(NSString *key) {
    // Сначала cfprefsd (то, что пишет экран настроек), затем файл как запасной вариант.
    CFPropertyListRef cfValue = CFPreferencesCopyAppValue((__bridge CFStringRef)key, (__bridge CFStringRef)VXDomain);
    id value = (__bridge_transfer id)cfValue;
    if (![value isKindOfClass:[NSString class]]) {
        NSDictionary *prefs = [NSDictionary dictionaryWithContentsOfFile:VXPrefsPath];
        value = prefs[key];
    }
    if (![value isKindOfClass:[NSString class]] || [(NSString *)value length] == 0) {
        return nil;
    }
    return value;
}

typedef CFTypeRef (*MGCopyAnswerFunc)(CFStringRef);
static MGCopyAnswerFunc origMGCopyAnswer = NULL;

static CFTypeRef VXMGCopyAnswer(CFStringRef key) {
    if (key && CFGetTypeID(key) == CFStringGetTypeID()) {
        NSString *name = (__bridge NSString *)key;
        NSString *replacement = nil;

        if ([name isEqualToString:@"ProductVersion"]) {
            replacement = VXReadValue(@"ProductVersion");
        } else if ([name isEqualToString:@"ProductBuildVersion"]) {
            replacement = VXReadValue(@"ProductBuildVersion");
        }

        if (replacement) {
            VXWriteStatus([NSString stringWithFormat:@"OK: %@ -> %@ in %@", name, replacement, [[NSBundle mainBundle] bundleIdentifier]]);
            return (__bridge_retained CFTypeRef)[replacement copy];
        }
    }

    return origMGCopyAnswer ? origMGCopyAnswer(key) : NULL;
}

%ctor {
    @autoreleasepool {
        void *handle = dlopen("/usr/lib/libMobileGestalt.dylib", RTLD_LAZY);
        if (!handle) {
            handle = dlopen("/System/Library/PrivateFrameworks/MobileGestalt.framework/MobileGestalt", RTLD_LAZY);
        }
        void *symbol = handle ? dlsym(handle, "MGCopyAnswer") : NULL;
        if (symbol) {
            MSHookFunction(symbol, (void *)&VXMGCopyAnswer, (void **)&origMGCopyAnswer);
            NSLog(@"[VersionX] MGCopyAnswer hook installed in %@", [[NSBundle mainBundle] bundleIdentifier]);
            VXWriteStatus([NSString stringWithFormat:@"hook installed in %@ (waiting for a query)", [[NSBundle mainBundle] bundleIdentifier]]);
        } else {
            NSLog(@"[VersionX] MGCopyAnswer not found, hook NOT installed");
            VXWriteStatus(@"hook NOT installed: MGCopyAnswer symbol not found");
        }
    }
}
