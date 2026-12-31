THEOS ?= $(HOME)/theos
ARCHS = arm64
TARGET = iphone:clang:latest:15.0
THEOS_PACKAGE_SCHEME = rootless
INSTALL_TARGET_PROCESSES = SpringBoard Preferences

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = VersionX
VersionX_FILES = Tweak.xm
VersionX_CFLAGS = -fobjc-arc
VersionX_FRAMEWORKS = Foundation UIKit
VersionX_LIBRARIES = substrate
VersionX_INSTALL_PATH = /Library/MobileSubstrate/DynamicLibraries

APPLICATION_NAME = VersionXApp
VersionXApp_FILES = main.m AppDelegate.m ViewController.m
VersionXApp_FRAMEWORKS = UIKit Foundation
VersionXApp_CFLAGS = -fobjc-arc
VersionXApp_INFO_PLIST = Info.plist
VersionXApp_CODESIGN_FLAGS = -Sentitlements.plist
VersionXApp_INSTALL_PATH = /Applications

include $(THEOS_MAKE_PATH)/tweak.mk
include $(THEOS_MAKE_PATH)/application.mk

BUNDLE_NAME = VersionXPrefs
VersionXPrefs_FILES = prefs/VXPrefsRoot.m
VersionXPrefs_RESOURCE_DIRS = prefs/Resources
VersionXPrefs_FRAMEWORKS = UIKit
VersionXPrefs_PRIVATE_FRAMEWORKS = Preferences
VersionXPrefs_CFLAGS = -fobjc-arc
VersionXPrefs_INSTALL_PATH = /Library/PreferenceBundles

include $(THEOS_MAKE_PATH)/bundle.mk

after-install::
	install.exec "sbreload"

