TARGET := iphone:clang:latest:14.0
ARCHS := arm64 arm64e

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = ClownEditPrefs

ClownEditPrefs_FILES = CERootListController.m CELogViewController.m CEStatusViewController.m
ClownEditPrefs_FRAMEWORKS = UIKit
ClownEditPrefs_INSTALL_PATH = /Library/PreferenceBundles
ClownEditPrefs_CFLAGS = -fobjc-arc -Wno-deprecated-declarations -Wno-error
ClownEditPrefs_LDFLAGS = -undefined dynamic_lookup

include $(THEOS_MAKE_PATH)/bundle.mk

# Dong goi entry PreferenceLoader HAI LOP: lop 1 la file
# layout/Library/PreferenceLoader/Preferences/ClownEdit.plist o goc du an,
# lop 2 chep tu entry.plist cua chinh prefs vao staging. Loi chep chi in
# canh bao, khong lam chet build.
after-stage::
	$(ECHO_NOTHING)mkdir -p "$(THEOS_STAGING_DIR)/Library/PreferenceLoader/Preferences"$(ECHO_END)
	$(ECHO_NOTHING)cp entry.plist "$(THEOS_STAGING_DIR)/Library/PreferenceLoader/Preferences/ClownEdit.plist" && echo "ClownEditPrefs: da chep entry PreferenceLoader (lop 2)" || echo "ClownEditPrefs: CANH BAO khong chep duoc entry PreferenceLoader"$(ECHO_END)
