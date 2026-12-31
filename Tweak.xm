#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <substrate.h>
#import <dlfcn.h>

static NSString * const VXPrefsPath = @"/var/mobile/Library/Preferences/com.versionx.manager.plist";

static NSString *VXReadValue(NSString *key) {
    NSDictionary *prefs = [NSDictionary dictionaryWithContentsOfFile:VXPrefsPath];
    id value = prefs[key];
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
            return CFRetain((__bridge CFStringRef)replacement);
        }
    }

    return origMGCopyAnswer ? origMGCopyAnswer(key) : NULL;
}

%ctor {
    @autoreleasepool {
        void *handle = dlopen("/System/Library/PrivateFrameworks/MobileGestalt.framework/MobileGestalt", RTLD_LAZY);
        if (!handle) {
            handle = dlopen("/var/jb/System/Library/PrivateFrameworks/MobileGestalt.framework/MobileGestalt", RTLD_LAZY);
        }
        void *symbol = handle ? dlsym(handle, "MGCopyAnswer") : NULL;
        if (symbol) {
            MSHookFunction(symbol, (void *)&VXMGCopyAnswer, (void **)&origMGCopyAnswer);
        }
    }
}
