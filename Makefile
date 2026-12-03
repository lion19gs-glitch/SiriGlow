ARCHS = arm64 arm64e
TARGET = iphone:clang:latest:12.0
# Rootful is the default package scheme. Do not set THEOS_PACKAGE_SCHEME=rootful.

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = SiriGlow
SiriGlow_FILES = Tweak.xm
SiriGlow_FRAMEWORKS = UIKit QuartzCore
SiriGlow_CFLAGS = -fobjc-arc
SiriGlow_INSTALL_PATH = /Library/MobileSubstrate/DynamicLibraries

BUNDLE_NAME = SiriGlowPrefs
SiriGlowPrefs_FILES = PrefsController.m
SiriGlowPrefs_FRAMEWORKS = UIKit
SiriGlowPrefs_PRIVATE_FRAMEWORKS = Preferences
SiriGlowPrefs_INSTALL_PATH = /Library/PreferenceBundles
SiriGlowPrefs_RESOURCE_DIRS = Resources

include $(THEOS_MAKE_PATH)/tweak.mk
include $(THEOS_MAKE_PATH)/bundle.mk
