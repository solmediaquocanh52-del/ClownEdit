// ClownEdit 1.0.37 — Messenger: soi model vong 2. Facebook:
// lop phu thanh GRADIENT doc tai tao tu nen that.
//
// MESSENGER (log vong 1, phien 19:17): MSGMessageRow khong co
// ivar ObjC nao cua rieng no (luu tru Swift/ke thua) nhung co
// 50 properties — trong do "message" va "messageBody" la hai
// ung vien truong chu; MSGMessageRowCell noi sang model qua
// _messageRowWithActionHandler (MSGMessageRowWithActionHandler)
// va _cachedObject (MSGMessageRowCachedObject). Vong 2 nay:
// dump ivar ca cac LOP CHA (toi 4 lop), ghi ATTRIBUTES cua cac
// property chua text/body/message (cho biet kieu + readonly),
// doc thu "message"/"messageBody" qua KVC roi dump doi tuong
// ben duoi, va dump ca handler + cached object cua cell.
// FACEBOOK: mau phang da on dinh nho ghim (bai thuong #252728,
// bai trang tri #D13D55) nhung tam mau phang van lo tren nen
// gradient/anh. Ban nay tai tao nen dang GRADIENT DOC: lay
// trung vi nen o hai dai ben cua khoi chu theo 6 soc ngang,
// dung CAGradientLayer lam nen lop phu (text nam tren), ghim
// ca duong soc theo chu goc; that bai thi lui ve mau phang.
// Log KHONG chua noi dung.

#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <unistd.h>
#import "CEIcon.h"

// ---------------------------------------------------------------------------
// Hang so
// ---------------------------------------------------------------------------
static NSString * const CEDomain = @"com.anhdang.clownedit";
static NSString * const CELogPathPrimary = @"/var/mobile/Library/Preferences/ClownEdit.log";
static NSString * const CELogPathFallback = @"/var/tmp/ClownEdit.log";
static NSString * const CEScanNotification = @"com.anhdang.clownedit.scan";
static NSString * const CEEditsNotification = @"com.anhdang.clownedit.editsChanged";
static NSString * const CEClearEditsNotification = @"com.anhdang.clownedit.clearEdits";
static NSString * const CEJBPlistPath = @"/var/jb/var/mobile/Library/Preferences/com.anhdang.clownedit.plist";
static NSString * const CERealPlistPath = @"/var/mobile/Library/Preferences/com.anhdang.clownedit.plist";
static NSString * const CETweakVersion = @"1.0.37";
static NSString * const CEEditsKeyMessenger = @"edits_messenger";

// ---------------------------------------------------------------------------
// Khai bao truoc — MOI ham C va giao dien ObjC deu khai bao truoc khi dung
// (bai hoc ZUS 1.4.29: dung truoc khai bao la loi cung -Werror).
// ---------------------------------------------------------------------------
static void CEEnsureState(void);
static UIImage *CEBrandImage(void);
static void CEAppendLogToPrefs(NSArray *formattedLines);
static void CEWriteLogLines(NSArray *lines);
static void CEWriteLogLine(NSString *line);
static BOOL CEPrefBool(NSString *key, BOOL defaultValue);
static NSString *CEShortNameForBundle(NSString *bundleID);
static NSString *CEPrefKeyForBundle(NSString *bundleID);
static void CEWriteHeartbeat(NSString *step);
static BOOL CEClassNameMatches(NSString *name);
static BOOL CEMethodNameMatches(NSString *selectorName);
static void CEProbeScanClasses(void);
static void CEWalkView(UIView *view, NSInteger depth, NSUInteger *nodeCount,
                       NSMutableDictionary *counts);
static BOOL CEVCNameIsInteresting(NSString *className);
static BOOL CEViewIsInsideCell(UIView *view);
static void CEAttachGesturesInView(UIView *view, NSInteger depth, NSUInteger *nodeCount);
static void CEDeepWalkLayer(CALayer *layer, NSInteger depth, NSMutableArray *lines);
static void CEDeepWalkView(UIView *view, NSInteger depth, NSMutableArray *path,
                           NSMutableArray *lines, NSUInteger *nodeCount);
static void CEProbeDeepWalkCellIfNeeded(UIView *cell);
static void CECollectTables(UIView *view, NSInteger depth, NSMutableArray *tables);
static void CECountLabelsInView(UIView *view, NSInteger depth, NSUInteger *count,
                                NSMutableArray *lines);
static void CECollectScrollViews(UIView *view, NSInteger depth, NSMutableArray *scrolls);
static void CEDumpClassLayout(id instance, NSString *label, NSMutableArray *lines);
static id CEIvarValue(id object, const char *ivarName);
static UILabel *CEFindBubbleLabel(UIView *view);
static void CEOpenEditorForBubbleLabel(UILabel *label, UIViewController *presenter,
                                       NSString *source);
@class CEEditorViewController;
static CEEditorViewController *CEBuildEditorForBubbleLabel(UILabel *label, NSString *source);
static void CEInstallEditPillIfNeeded(UIViewController *overlay);
static void CERemoveEditPill(void);
static UIWindow *CEKeyWindow(void);
static BOOL CEApplyStoredEditToLabel(UILabel *label);
static void CEApplyEditsInBodyViews(UIView *view, BOOL inBody, NSUInteger *applied);
static UIWindow *CEKeyWindow(void);
static UIWindow *CEPickBadgeWindow(NSMutableString *diag);
static void CEInstallBadgeIfNeeded(void);
static void CELoadSettingsFile(void);
static NSString *CEEditsFilePath(void);
static void CEReloadEdits(void);
static void CEPersistEdits(void);
static BOOL CEIsApplying(void);
static void CESetApplying(BOOL applying);
static void CEScanNotificationCallback(CFNotificationCenterRef center, void *observer,
                                       CFStringRef name, const void *object,
                                       CFDictionaryRef userInfo);
static void CEEditsNotificationCallback(CFNotificationCenterRef center, void *observer,
                                        CFStringRef name, const void *object,
                                        CFDictionaryRef userInfo);
static void CEClearEditsNotificationCallback(CFNotificationCenterRef center, void *observer,
                                             CFStringRef name, const void *object,
                                             CFDictionaryRef userInfo);

@interface CEProbeHelper : NSObject
+ (instancetype)sharedHandler;
- (void)dumpOverlayNow:(UIViewController *)controller;
- (void)delayedRewalkCell:(UIView *)cell;
- (void)applyEditsDelayed:(UIView *)cell;
- (void)editPillTapped;
- (void)walkFacebookRootView:(UIView *)rootView;
- (void)walkFacebookLayers:(UIView *)cell;
- (void)dumpSelectionVC:(UIViewController *)controller;
- (void)fbEditPillTapped;
- (void)applyFBCoversDelayed;
- (void)fitLabelDelayed:(UILabel *)label;
- (void)verifyFitDelayed:(UILabel *)label;
- (void)dumpMessageRow:(id)row;
@end

@interface CEEditGestureHandler : NSObject
+ (instancetype)sharedHandler;
- (void)handleLongPress:(UILongPressGestureRecognizer *)recognizer;
@end

@interface CEBadgeHandler : NSObject
@property (nonatomic, weak) UIButton *badge;
+ (instancetype)sharedHandler;
- (void)badgeTapped:(UIButton *)sender;
- (void)hideBadge;
@end

@interface CEPanelViewController : UIViewController
- (void)refreshContent;
- (void)closeTapped;
- (void)exportTapped;
- (void)scanTapped;
- (void)hideBadgeTapped;
- (void)panelEditSwitchChanged:(UISwitch *)sender;
@end

@interface CEEditorViewController : UIViewController
@property (nonatomic, weak) UILabel *targetLabel;
@property (nonatomic, copy) NSString *originalText;
@property (nonatomic, assign) BOOL isEdited;
- (instancetype)initWithLabel:(UILabel *)label
                 originalText:(NSString *)originalText
                  currentText:(NSString *)currentText
                     isEdited:(BOOL)isEdited;
- (void)saveTapped;
- (void)restoreTapped;
- (void)cancelTapped;
@end

// ---------------------------------------------------------------------------
// Trang thai toan cuc
// ---------------------------------------------------------------------------
static BOOL gCEEnabled = YES;            // cong tac tong && cong tac app
static BOOL gCEIsMessenger = NO;
static BOOL gCEIsFacebook = NO;
static BOOL gCEEditEnabled = NO;         // chi Messenger + cong tac bat
static NSString *gCEShortName = nil;     // messenger / whatsapp / ...
static NSString *gCEBundleID = nil;
static NSString *gCEAppVersion = nil;
static NSString *gCEAppBuild = nil;
static NSLock *gCELock = nil;
static NSLock *gCEFileLock = nil;
static NSLock *gCELogPrefsLock = nil;
static NSMutableSet *gCESeenClasses = nil;
static NSMutableSet *gCESeenVC = nil;
static NSMutableSet *gCESeenReload = nil;
static NSString *gCELogPathUsed = nil;   // duong dan ghi log thanh cong gan nhat
static NSString *gCELogError = nil;      // loi ghi dau tien (rong = khong loi)
static NSString *gCEHeartbeatStep = nil;
static NSMutableDictionary *gCEEdits = nil;  // Messenger: chu goc -> chu moi
static NSUInteger gCEGestureAttachCount = 0;
static NSMutableDictionary *gCEDeepWalkCounts = nil;  // lop cell -> so cell da do sau (1.0.7)
static NSUInteger gCEGestureFireCount = 0;            // so lan handler cu chi duoc goi (1.0.7)
static NSMutableDictionary *gCEDeepWalkLateCounts = nil;  // lop cell -> so cell da do TRE (1.0.8)
static BOOL gCEDeepWalkMarkCandidates = NO;  // bat: danh dau nhan font >= 15 (1.0.8)
// Trang thai module sua (1.0.9, don gian hoa o 1.0.10)
static __weak UIViewController *gCECurrentOverlay = nil;  // overlay an giu dang mo
static UIButton *gCEEditPill = nil;  // nut noi Sua hien thi (1.0.11: nam o tang cua so)
static NSMutableArray *gCELogBuffer = nil;   // log RAM — kenh chac chan, bang trong app doc thang
static BOOL gCEMasterOn = NO;                // gia tri cong tac DOC DUOC luc nap (cho bang bao lai)
static BOOL gCEAppOn = NO;
static BOOL gCEEditSwitchOn = NO;
static NSInteger gCEChanFilePrefs = -1;      // -1 chua thu, 0 that bai, 1 OK
static NSInteger gCEChanFileTmp = -1;
static NSInteger gCEChanFileDocs = -1;
static BOOL gCEBadgeInstalled = NO;
static BOOL gCEBadgeHidden = NO;
static NSUInteger gCEBadgeAttempts = 0;      // so lan thu gan nut (1.0.6)
static NSString *gCEBadgeLastDiag = nil;     // chan doan gan nut gan nhat da log (tiet che trung)
static NSDictionary *gCESettingsDict = nil;  // noi dung file cai dat doc thang (1.0.5)
static NSString *gCESettingsSource = nil;    // nguon cai dat da dung, bang bao lai
static BOOL gCEEditEffective = NO;           // edit_messenger sau ca ghi de tu bang
static char CEAssocGestureKey;

static void CEEnsureState(void) {
    if (!gCELock) {
        gCELock = [[NSLock alloc] init];
        gCEFileLock = [[NSLock alloc] init];
        gCELogPrefsLock = [[NSLock alloc] init];
        gCESeenClasses = [[NSMutableSet alloc] init];
        gCESeenVC = [[NSMutableSet alloc] init];
        gCESeenReload = [[NSMutableSet alloc] init];
        gCEEdits = [[NSMutableDictionary alloc] init];
        gCEDeepWalkCounts = [[NSMutableDictionary alloc] init];
        gCEDeepWalkLateCounts = [[NSMutableDictionary alloc] init];
        gCELogBuffer = [[NSMutableArray alloc] init];
        gCELogError = @"";
        gCEHeartbeatStep = @"";
    }
}

// ---------------------------------------------------------------------------
// Icon thuong hieu (Mau 2) giai ma tu base64 nhung trong CEIcon.h
// ---------------------------------------------------------------------------
static UIImage *CEBrandImage(void) {
    static UIImage *image = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSData *data = [[NSData alloc] initWithBase64EncodedString:CEIconBase64 options:0];
        if (data) image = [UIImage imageWithData:data];
    });
    return image;
}

// ---------------------------------------------------------------------------
// Log KENH CHINH (tu 1.0.3): luu cac dong log vao mang trong chinh domain
// CFPreferences cua ClownEdit, khoa "log_<app>", giu 300 dong gan nhat.
// Co che nay di qua cfprefsd — cung duong voi cong tac va heartbeat ma
// trang Cai dat doc duoc chac chan — nen app dich chan ghi FILE truc tiep
// (Messenger/Facebook o 1.0.1/1.0.2) thi log van ve duoc. Ghi theo co che
// doc-sua-ghi duoi khoa rieng; moi loi deu nuot im (day la kenh log,
// khong duoc lam anh huong app dich).
// ---------------------------------------------------------------------------
static void CEAppendLogToPrefs(NSArray *formattedLines) {
    if (!gCEShortName || !formattedLines || [formattedLines count] == 0) return;
    CEEnsureState();
    [gCELogPrefsLock lock];
    @try {
        NSString *key = [NSString stringWithFormat:@"log_%@", gCEShortName];
        NSMutableArray *stored = [[NSMutableArray alloc] init];
        CFPropertyListRef value = CFPreferencesCopyAppValue((__bridge CFStringRef)key,
                                                              (__bridge CFStringRef)CEDomain);
        if (value) {
            if (CFGetTypeID(value) == CFArrayGetTypeID()) {
                NSArray *existing = (__bridge NSArray *)value;
                for (id entry in existing) {
                    if ([entry isKindOfClass:[NSString class]]) [stored addObject:entry];
                }
            }
            CFRelease(value);
        }
        [stored addObjectsFromArray:formattedLines];
        while ([stored count] > 900) [stored removeObjectAtIndex:0];
        NSUInteger totalChars = 0;
        for (NSString *entry in stored) totalChars += [entry length];
        while (totalChars > 200000 && [stored count] > 1) {
            totalChars -= [stored[0] length];
            [stored removeObjectAtIndex:0];
        }
        CFPreferencesSetAppValue((__bridge CFStringRef)key,
                                 (__bridge CFPropertyListRef)stored,
                                 (__bridge CFStringRef)CEDomain);
        CFPreferencesAppSynchronize((__bridge CFStringRef)CEDomain);
    } @catch (NSException *exception) {
    }
    [gCELogPrefsLock unlock];
}

// ---------------------------------------------------------------------------
// Ghi noi du lieu vao MOT duong dan file, tra ve thanh cong hay khong.
// Moi loi deu bien thanh NO — day la kenh log, khong duoc lam sap app.
// ---------------------------------------------------------------------------
static BOOL CEAppendDataToPath(NSString *path, NSData *data) {
    if (!path || !data) return NO;
    NSFileHandle *handle = [NSFileHandle fileHandleForWritingAtPath:path];
    if (!handle) {
        [[NSFileManager defaultManager] createFileAtPath:path contents:nil attributes:nil];
        handle = [NSFileHandle fileHandleForWritingAtPath:path];
    }
    if (!handle) return NO;
    @try {
        [handle seekToEndOfFile];
        [handle writeData:data];
        [handle closeFile];
        return YES;
    } @catch (NSException *exception) {
        @try { [handle closeFile]; } @catch (NSException *ignored) {}
        return NO;
    }
}

// ---------------------------------------------------------------------------
// Ghi log THEO DOT vao MOI kenh, ghi nhan ket qua tung kenh cho bang
// trong app bao lai (1.0.4 — het che do "dung o kenh dau tien"):
/// - RAM: mang gCELogBuffer, bang trong app doc thang — kenh chac chan.
/// - CFPreferences: mang log_<app> (co the bi cfprefsd chan tu trong app).
/// - FILE: ca 3 duong (Preferences / /var/tmp / Documents cua chinh app).
// ---------------------------------------------------------------------------
static void CEWriteLogLines(NSArray *lines) {
    if (!lines || [lines count] == 0) return;
    CEEnsureState();
    NSMutableString *batch = [[NSMutableString alloc] init];
    NSMutableArray *formattedLines = [[NSMutableArray alloc] init];
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
    formatter.dateFormat = @"yyyy-MM-dd HH:mm:ss";
    NSString *stamp = [formatter stringFromDate:[NSDate date]];
    for (NSString *line in lines) {
        if (line) {
            [batch appendFormat:@"[%@] %@\n", stamp, line];
            [formattedLines addObject:[NSString stringWithFormat:@"[%@] %@", stamp, line]];
        }
    }
    // Kenh RAM truoc — bang trong app doc thang tu day.
    [gCELock lock];
    [gCELogBuffer addObjectsFromArray:formattedLines];
    while ([gCELogBuffer count] > 900) [gCELogBuffer removeObjectAtIndex:0];
    [gCELock unlock];
    // Kenh CFPreferences.
    CEAppendLogToPrefs(formattedLines);
    // Kenh FILE: ghi ca 3 duong, nho ket qua tung duong.
    NSData *data = [batch dataUsingEncoding:NSUTF8StringEncoding];
    if (!data) return;
    NSString *docsDir = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory,
                                                             NSUserDomainMask, YES) firstObject];
    NSString *docsPath = docsDir ? [docsDir stringByAppendingPathComponent:@"ClownEdit.log"] : nil;
    NSArray *paths = docsPath ? @[ CELogPathPrimary, CELogPathFallback, docsPath ]
                              : @[ CELogPathPrimary, CELogPathFallback ];
    [gCEFileLock lock];
    NSUInteger pathIndex = 0;
    for (NSString *path in paths) {
        BOOL ok = CEAppendDataToPath(path, data);
        if (pathIndex == 0) gCEChanFilePrefs = ok ? 1 : 0;
        else if (pathIndex == 1) gCEChanFileTmp = ok ? 1 : 0;
        else gCEChanFileDocs = ok ? 1 : 0;
        if (ok && !gCELogPathUsed) gCELogPathUsed = [path copy];
        if (!ok && [gCELogError length] == 0) {
            gCELogError = [[NSString stringWithFormat:@"ghi %@ that bai", path] copy];
        }
        pathIndex++;
    }
    [gCEFileLock unlock];
}

static void CEWriteLogLine(NSString *line) {
    if (line) CEWriteLogLines(@[ line ]);
}

// ---------------------------------------------------------------------------
// Doc THANG file cai dat (1.0.5): thu file phia jailbreak truoc
// (/var/jb/var/mobile/... — noi trang Cai dat that su ghi tren may anh),
// roi file thuong (/var/mobile/...). Doc duoc thi giu ca dict trong RAM,
// CEPrefBool tra cuu trong dict nay; CFPreferences chi la du phong cuoi.
// ---------------------------------------------------------------------------
static void CELoadSettingsFile(void) {
    NSArray *paths = @[ CEJBPlistPath, CERealPlistPath ];
    for (NSString *path in paths) {
        NSDictionary *dict = [NSDictionary dictionaryWithContentsOfFile:path];
        if (dict) {
            gCESettingsDict = [dict copy];
            gCESettingsSource = [[NSString stringWithFormat:@"file thang: %@", path] copy];
            return;
        }
    }
    gCESettingsSource = @"CFPreferences (khong doc duoc file thang o ca 2 duong)";
}

// ---------------------------------------------------------------------------
// Doc cong tac: uu tien dict file doc thang, sau do CFPreferences,
// cuoi cung gia tri mac dinh.
// ---------------------------------------------------------------------------
static BOOL CEPrefBool(NSString *key, BOOL defaultValue) {
    if (gCESettingsDict) {
        id stored = gCESettingsDict[key];
        if ([stored isKindOfClass:[NSNumber class]]) {
            return [stored boolValue];
        }
        if (stored) return defaultValue;
    }
    CFPropertyListRef value = CFPreferencesCopyAppValue((__bridge CFStringRef)key,
                                                          (__bridge CFStringRef)CEDomain);
    if (!value) return defaultValue;
    BOOL result = defaultValue;
    CFTypeID type = CFGetTypeID(value);
    if (type == CFBooleanGetTypeID()) {
        result = CFBooleanGetValue((CFBooleanRef)value);
    } else if (type == CFNumberGetTypeID()) {
        long long number = 0;
        if (CFNumberGetValue((CFNumberRef)value, kCFNumberLongLongType, &number)) {
            result = (number != 0);
        }
    }
    CFRelease(value);
    return result;
}

static NSString *CEShortNameForBundle(NSString *bundleID) {
    if ([bundleID isEqualToString:@"com.facebook.Messenger"]) return @"messenger";
    if ([bundleID isEqualToString:@"net.whatsapp.WhatsApp"]) return @"whatsapp";
    if ([bundleID isEqualToString:@"com.apple.MobileSMS"]) return @"imessage";
    if ([bundleID isEqualToString:@"com.burbn.instagram"]) return @"instagram";
    if ([bundleID isEqualToString:@"ph.telegra.Telegraph"]) return @"telegram";
    if ([bundleID isEqualToString:@"com.facebook.Facebook"]) return @"facebook";
    if ([bundleID isEqualToString:@"com.zhiliaoapp.musically"]) return @"tiktok";
    return nil;
}

static NSString *CEPrefKeyForBundle(NSString *bundleID) {
    if ([bundleID isEqualToString:@"com.facebook.Messenger"]) return @"app_messenger";
    if ([bundleID isEqualToString:@"net.whatsapp.WhatsApp"]) return @"app_whatsapp";
    if ([bundleID isEqualToString:@"com.apple.MobileSMS"]) return @"app_imessage";
    if ([bundleID isEqualToString:@"com.burbn.instagram"]) return @"app_instagram";
    if ([bundleID isEqualToString:@"ph.telegra.Telegraph"]) return @"app_telegram";
    if ([bundleID isEqualToString:@"com.facebook.Facebook"]) return @"app_facebook";
    if ([bundleID isEqualToString:@"com.zhiliaoapp.musically"]) return @"app_tiktok";
    return nil;
}

// ---------------------------------------------------------------------------
// Heartbeat: ghi trang thai module vao CFPreferences (kenh ZUS da chung
// minh) — trang Cai dat doc duoc ke ca khi file log khong ghi noi.
// Khoa: heartbeat_<shortname>, cung dinh dang o ca hai phia.
// ---------------------------------------------------------------------------
static void CEWriteHeartbeat(NSString *step) {
    if (!gCEShortName) return;
    CEEnsureState();
    if (step) gCEHeartbeatStep = [step copy];
    NSDictionary *info = @{
        @"bundle": gCEBundleID ? gCEBundleID : @"",
        @"appVersion": gCEAppVersion ? gCEAppVersion : @"",
        @"appBuild": gCEAppBuild ? gCEAppBuild : @"",
        @"lastLoad": @([[NSDate date] timeIntervalSince1970]),
        @"step": gCEHeartbeatStep ? gCEHeartbeatStep : @"",
        @"logPath": gCELogPathUsed ? gCELogPathUsed : @"",
        @"logError": gCELogError ? gCELogError : @"",
        @"tweakVersion": CETweakVersion,
    };
    NSString *key = [NSString stringWithFormat:@"heartbeat_%@", gCEShortName];
    CFPreferencesSetAppValue((__bridge CFStringRef)key, (__bridge CFPropertyListRef)info,
                             (__bridge CFStringRef)CEDomain);
    CFPreferencesAppSynchronize((__bridge CFStringRef)CEDomain);
}

// ---------------------------------------------------------------------------
// Loc ten class / selector cho vong quet (giu nguyen tu 1.0.0)
// ---------------------------------------------------------------------------
static BOOL CEClassNameMatches(NSString *name) {
    if ([name hasPrefix:@"_"]) return NO;
    NSString *lower = [name lowercaseString];
    NSArray *keywords = @[ @"chat", @"message", @"msg", @"bubble", @"conversation",
                           @"thread", @"inbox", @"comment", @"composer", @"inputbar" ];
    for (NSString *keyword in keywords) {
        if ([lower containsString:keyword]) return YES;
    }
    if ([lower containsString:@"cell"] || [lower containsString:@"textview"]) {
        if ([name hasPrefix:@"NS"] || [name hasPrefix:@"UI"] ||
            [name hasPrefix:@"CA"] || [name hasPrefix:@"CF"]) {
            return NO;
        }
        return YES;
    }
    return NO;
}

static BOOL CEMethodNameMatches(NSString *selectorName) {
    NSString *lower = [selectorName lowercaseString];
    NSArray *keywords = @[ @"text", @"content", @"message", @"title", @"body", @"reuse",
                           @"configure", @"setup", @"update", @"display", @"entity",
                           @"model", @"item" ];
    for (NSString *keyword in keywords) {
        if ([lower containsString:keyword]) return YES;
    }
    return NO;
}

// ---------------------------------------------------------------------------
// Quet class — CHI chay khi nhan lenh "Do ngay" tu Cai dat.
// SUA LOI 1.0.0: buffer cap phat thua +1024 cho, vong lap kep o
// MIN(returned, capacity) — khong bao gio doc qua vung da cap phat du
// app nap them class giua hai luot goi. Toan bo dong log gom vao mot
// chuoi va ghi MOT LAN o cuoi vong quet. Cap 2000 dong / 400 class /
// 25 method moi class nhu 1.0.0. Heartbeat cap nhat truoc/sau quet nen
// neu app sap giua chung, trang Trang thai se chi dung buoc do.
// ---------------------------------------------------------------------------
static void CEProbeScanClasses(void) {
    CEEnsureState();
    CEWriteHeartbeat(@"dang quet");
    CEWriteLogLine(@"quet: bat dau — ghi don tung 100 dong (app sap giua chung thi log van con toi cho sap)");
    NSMutableString *batch = [[NSMutableString alloc] init];
    NSUInteger lineCount = 0;
    NSUInteger nextFlush = 100;
    BOOL capHit = NO;
    @try {
        int total = objc_getClassList(NULL, 0);
        if (total <= 0) {
            CEWriteLogLine([NSString stringWithFormat:@"quet: objc_getClassList tra ve %d", total]);
            CEWriteHeartbeat(@"quet loi: getClassList rong");
            return;
        }
        int capacity = total + 1024;
        Class *classes = (Class *)malloc(sizeof(Class) * (size_t)capacity);
        if (!classes) {
            CEWriteLogLine(@"quet: malloc that bai");
            CEWriteHeartbeat(@"quet loi: malloc");
            return;
        }
        int returned = objc_getClassList(classes, capacity);
        int iterateCount = MIN(returned, capacity);
        NSUInteger loggedClasses = 0;
        for (int i = 0; i < iterateCount; i++) {
            if (loggedClasses >= 400 || capHit) break;
            Class cls = classes[i];
            if (!cls) continue;
            const char *rawName = class_getName(cls);
            if (!rawName) continue;
            NSString *name = [NSString stringWithUTF8String:rawName];
            if (!name || !CEClassNameMatches(name)) continue;

            BOOL alreadyLogged = NO;
            [gCELock lock];
            alreadyLogged = [gCESeenClasses containsObject:name];
            if (!alreadyLogged) [gCESeenClasses addObject:name];
            [gCELock unlock];
            if (alreadyLogged) continue;

            Class superclass = class_getSuperclass(cls);
            const char *rawSuper = superclass ? class_getName(superclass) : NULL;
            NSString *superName = rawSuper ? [NSString stringWithUTF8String:rawSuper] : @"(none)";
            if (lineCount >= 2000) { capHit = YES; break; }
            [batch appendFormat:@"class: %@ : %@\n", name, superName];
            lineCount++;
            loggedClasses++;

            unsigned int methodCount = 0;
            Method *methods = class_copyMethodList(cls, &methodCount);
            if (methods) {
                NSUInteger methodsLogged = 0;
                for (unsigned int m = 0; m < methodCount && methodsLogged < 25; m++) {
                    SEL selector = method_getName(methods[m]);
                    if (!selector) continue;
                    NSString *selectorName = NSStringFromSelector(selector);
                    if (!selectorName || !CEMethodNameMatches(selectorName)) continue;
                    if (lineCount >= 2000) { capHit = YES; break; }
                    const char *encoding = method_getTypeEncoding(methods[m]);
                    NSString *encodingString = encoding ? [NSString stringWithUTF8String:encoding] : @"(null)";
                    [batch appendFormat:@"  method: %@ enc=%@\n", selectorName, encodingString];
                    lineCount++;
                    methodsLogged++;
                }
                free(methods);
            }
            if (lineCount >= nextFlush) {
                CEWriteLogLines(@[ batch ]);
                batch = [[NSMutableString alloc] init];
                nextFlush += 100;
            }
        }
        free(classes);
        if (capHit) {
            [batch appendString:@"quet: dung o 2000 dong (da cham cap)\n"];
        }
        NSString *doneStep = [NSString stringWithFormat:@"quet xong: %lu class",
                              (unsigned long)loggedClasses];
        if ([batch length] > 0) CEWriteLogLines(@[ batch ]);
        CEWriteLogLine([NSString stringWithFormat:@"--- %@ (%@) ---", doneStep,
                        gCEShortName ? gCEShortName : @"?"]);
        CEWriteHeartbeat(doneStep);
    } @catch (NSException *exception) {
        CEWriteLogLine([NSString stringWithFormat:@"quet loi: %@",
                        exception.name ? exception.name : @"(unknown)"]);
        CEWriteHeartbeat([NSString stringWithFormat:@"quet loi: %@",
                          exception.name ? exception.name : @"(unknown)"]);
    }
}

// ---------------------------------------------------------------------------
// Duyet cay view (ham C de quy thuong — khong dung block de quy)
// ---------------------------------------------------------------------------
static void CEWalkView(UIView *view, NSInteger depth, NSUInteger *nodeCount,
                       NSMutableDictionary *counts) {
    if (!view || depth > 3 || *nodeCount >= 200) return;
    *nodeCount += 1;
    NSString *className = NSStringFromClass([view class]);
    if (className) {
        NSNumber *current = counts[className];
        counts[className] = @([current unsignedLongValue] + 1);
    }
    if (depth >= 3) return;
    for (UIView *subview in view.subviews) {
        if (*nodeCount >= 200) break;
        CEWalkView(subview, depth + 1, nodeCount, counts);
    }
}

static BOOL CEVCNameIsInteresting(NSString *className) {
    NSString *lower = [className lowercaseString];
    NSArray *keywords = @[ @"chat", @"conversation", @"message", @"thread", @"inbox", @"comment" ];
    for (NSString *keyword in keywords) {
        if ([lower containsString:keyword]) return YES;
    }
    return NO;
}

// ---------------------------------------------------------------------------
// Kiem tra view co nam trong cell bang/luoi khong (leo chuoi superview,
// toi da 14 tang) — dung cho ca thay chu lan gan cu chi an giu.
// ---------------------------------------------------------------------------
static BOOL CEViewIsInsideCell(UIView *view) {
    UIView *current = view;
    for (int level = 0; current && level < 14; level++) {
        if ([current isKindOfClass:[UITableViewCell class]] ||
            [current isKindOfClass:[UICollectionViewCell class]]) {
            return YES;
        }
        current = current.superview;
    }
    return NO;
}

// ---------------------------------------------------------------------------
// DO SAU trong doan chat (1.0.7): di sau vao ruot mot cell cua
// MSGMessageListCollectionView, ghi moi be mat chu tim thay — UILabel
// (do dai, co chu, duong di lop class) va CATextLayer (do dai chuoi).
// Ham de quy THUONG, gioi han 16 tang / 500 nut / 160 dong moi cell.
// Chi chay cho 3 cell dau tien cua moi lop cell. CHI ghi do dai.
// ---------------------------------------------------------------------------
static void CEDeepWalkLayer(CALayer *layer, NSInteger depth, NSMutableArray *lines) {
    if (!layer || depth > 8 || [lines count] >= 160) return;
    static Class textLayerClass = nil;
    if (!textLayerClass) textLayerClass = objc_getClass("CATextLayer");
    if (textLayerClass && [layer isKindOfClass:textLayerClass]) {
        id stringValue = nil;
        @try { stringValue = [layer valueForKey:@"string"]; } @catch (NSException *ignored) {}
        NSUInteger length = 0;
        if ([stringValue isKindOfClass:[NSString class]] ||
            [stringValue isKindOfClass:[NSAttributedString class]]) {
            length = [stringValue length];
        }
        [lines addObject:[NSString stringWithFormat:@"  be mat chu: CATextLayer dai %lu",
                          (unsigned long)length]];
    }
    for (CALayer *sublayer in layer.sublayers) {
        if ([lines count] >= 160) break;
        CEDeepWalkLayer(sublayer, depth + 1, lines);
    }
}

static void CEDeepWalkView(UIView *view, NSInteger depth, NSMutableArray *path,
                           NSMutableArray *lines, NSUInteger *nodeCount) {
    if (!view || depth > 16 || *nodeCount >= 500 || [lines count] >= 160) return;
    *nodeCount += 1;
    NSString *className = NSStringFromClass([view class]);
    [path addObject:className ? className : @"?"];
    if ([view isKindOfClass:[UILabel class]]) {
        UILabel *label = (UILabel *)view;
        NSString *prefix = (gCEDeepWalkMarkCandidates && label.font.pointSize >= 15.0)
            ? @"  ** UNG VIEN BONG BONG: " : @"  be mat chu: ";
        [lines addObject:[NSString stringWithFormat:
            @"%@%@ dai %lu font %.0f duong %@",
            prefix, className, (unsigned long)[label.text length],
            (double)label.font.pointSize,
            [path componentsJoinedByString:@">"]]];
    }
    CEDeepWalkLayer(view.layer, 0, lines);
    if (depth < 16) {
        for (UIView *subview in view.subviews) {
            if (*nodeCount >= 500 || [lines count] >= 160) break;
            CEDeepWalkView(subview, depth + 1, path, lines, nodeCount);
        }
    }
    [path removeLastObject];
}

// --- SOI DUONG SAU (1.0.29): chi ghi log ----------------------------------

// Dump mot lan danh sach method do kich thuoc cua ba lop then
// chot — menu cua do de chon diem moc o vong sau.
static void CEDumpMeasureMethodsOnce(void) {
    static BOOL done = NO;
    if (done) return;
    done = YES;
    NSArray *classNames = @[@"MDSLabel", @"MSGMessageBodyView", @"MSGMessageRowCell"];
    for (NSString *name in classNames) {
        Class cls = NSClassFromString(name);
        if (!cls) {
            CEWriteLogLine([NSString stringWithFormat:
                @"soi-sau: khong thay lop %@", name]);
            continue;
        }
        unsigned int count = 0;
        Method *methods = class_copyMethodList(cls, &count);
        NSMutableArray *hits = [[NSMutableArray alloc] init];
        for (unsigned int i = 0; i < count; i++) {
            NSString *sel = NSStringFromSelector(method_getName(methods[i]));
            NSString *low = [sel lowercaseString];
            if ([low containsString:@"size"] || [low containsString:@"measure"] ||
                [low containsString:@"layout"] || [low containsString:@"height"] ||
                [low containsString:@"intrinsic"]) {
                [hits addObject:sel];
            }
            if ([hits count] >= 40) break;
        }
        if (methods) free(methods);
        CEWriteLogLine([NSString stringWithFormat:
            @"soi-sau: method do cua %@: %@",
            name, [hits componentsJoinedByString:@", "]]);
    }
}

// Dump cay khung quanh bong bong (kem khung + alpha nen + co
// cat) de bat tan tay lop mang NEN bong bong. De quy ham thuong.
static void CEDumpBubbleFramesView(UIView *view, NSInteger depth, NSUInteger *count) {
    if (!view || depth > 9 || *count >= 48) return;
    *count += 1;
    NSString *className = NSStringFromClass([view class]);
    CGRect f = view.frame;
    NSString *bgDesc = @"bg=khong";
    UIColor *bgc = view.backgroundColor;
    if (bgc) {
        bgDesc = [NSString stringWithFormat:@"bg-alpha=%.2f",
                  (double)CGColorGetAlpha(bgc.CGColor)];
    }
    NSMutableString *indent = [[NSMutableString alloc] init];
    for (NSInteger i = 0; i < depth; i++) [indent appendString:@"  "];
    CEWriteLogLine([NSString stringWithFormat:
        @"soi-sau: %@%@ khung {%.0f,%.0f %.0fx%.0f} %@ clip=%d",
        indent, className,
        (double)f.origin.x, (double)f.origin.y,
        (double)f.size.width, (double)f.size.height,
        bgDesc, view.clipsToBounds ? 1 : 0]);
    if ([className isEqualToString:@"MSGMessageBodyView"]) {
        for (CALayer *sub in view.layer.sublayers) {
            CGRect lf = sub.frame;
            NSString *lbg = @"lbg=khong";
            if (sub.backgroundColor) {
                lbg = [NSString stringWithFormat:@"lbg-alpha=%.2f",
                       (double)CGColorGetAlpha(sub.backgroundColor)];
            }
            CEWriteLogLine([NSString stringWithFormat:
                @"soi-sau: %@  layer %@ khung {%.0f,%.0f %.0fx%.0f} %@",
                indent, NSStringFromClass([sub class]),
                (double)lf.origin.x, (double)lf.origin.y,
                (double)lf.size.width, (double)lf.size.height, lbg]);
        }
    }
    for (UIView *sub in view.subviews) {
        if (*count >= 48) break;
        CEDumpBubbleFramesView(sub, depth + 1, count);
    }
}

static void CEDumpBubbleFramesOnce(UIView *cell) {
    static NSUInteger runs = 0;
    if (runs >= 2) return;
    runs++;
    CEWriteLogLine(@"soi-sau: --- cay khung quanh bong bong ---");
    NSUInteger count = 0;
    CEDumpBubbleFramesView(cell, 0, &count);
}

static void CEProbeDeepWalkCellIfNeeded(UIView *cell) {
    CEEnsureState();
    UIView *ancestor = cell;
    BOOL inMessageList = NO;
    for (int level = 0; ancestor && level < 20; level++) {
        if ([NSStringFromClass([ancestor class]) isEqualToString:@"MSGMessageListCollectionView"]) {
            inMessageList = YES;
            break;
        }
        ancestor = ancestor.superview;
    }
    if (!inMessageList) return;
    NSString *cellClass = NSStringFromClass([cell class]);
    if (!cellClass) return;
    NSUInteger seen = [gCEDeepWalkCounts[cellClass] unsignedLongValue];
    if (seen >= 3) return;
    gCEDeepWalkCounts[cellClass] = @(seen + 1);
    NSMutableArray *lines = [[NSMutableArray alloc] init];
    [lines addObject:[NSString stringWithFormat:@"do sau cell: %@ (lan %lu/3, cao %.0f)",
                      cellClass, (unsigned long)(seen + 1),
                      (double)cell.bounds.size.height]];
    NSMutableArray *path = [[NSMutableArray alloc] init];
    NSUInteger nodeCount = 0;
    CEDeepWalkView(cell, 0, path, lines, &nodeCount);
    [lines addObject:[NSString stringWithFormat:@"do sau cell: %@ — tong %lu nut",
                      cellClass, (unsigned long)nodeCount]];
    CEWriteLogLines(lines);
    // 1.0.8: hen do lai TRE 0.6s — luc do noi dung LightSpeed da dung
    // xong (lan do ngay luc vao cua so chi thay cell rong).
    if ([gCEDeepWalkLateCounts[cellClass] unsignedLongValue] < 3) {
        [[CEProbeHelper sharedHandler] performSelector:@selector(delayedRewalkCell:)
                                            withObject:cell
                                            afterDelay:0.6];
    }
}

// ---------------------------------------------------------------------------
// DO FACEBOOK (1.0.13): di doc cay COMPONENT ben trong
// CKComponentHostingView cua feed/binh luan — ghi class cua tung
// component va DO DAI cua moi ivar dang chuoi ky tu no giu (KHONG ghi
// noi dung), de tim "hop chua chu" cua bai viet/binh luan.
// ---------------------------------------------------------------------------
static BOOL CEIsComponentObject(id obj) {
    Class cls = [obj class];
    while (cls) {
        if ([NSStringFromClass(cls) isEqualToString:@"CKComponent"]) return YES;
        cls = class_getSuperclass(cls);
    }
    return NO;
}

static void CEWalkComponentTree(id comp, NSInteger depth, NSMutableArray *lines,
                                NSUInteger *nodeCount, NSMutableSet *visited) {
    if (!comp || depth > 14 || *nodeCount > 250) return;
    NSValue *key = [NSValue valueWithPointer:(__bridge const void *)comp];
    if ([visited containsObject:key]) return;
    [visited addObject:key];
    (*nodeCount)++;
    NSMutableArray *findings = [[NSMutableArray alloc] init];
    NSMutableArray *children = [[NSMutableArray alloc] init];
    Class cls = [comp class];
    while (cls && cls != [NSObject class]) {
        unsigned int count = 0;
        Ivar *ivars = class_copyIvarList(cls, &count);
        for (unsigned int i = 0; i < count; i++) {
            const char *enc = ivar_getTypeEncoding(ivars[i]);
            if (!enc || enc[0] != '@') continue;
            id value = nil;
            @try { value = object_getIvar(comp, ivars[i]); } @catch (NSException *e) { value = nil; }
            if (!value) continue;
            const char *rawName = ivar_getName(ivars[i]);
            NSString *ivarName = rawName ? [NSString stringWithUTF8String:rawName] : @"?";
            if ([value isKindOfClass:[NSString class]]) {
                [findings addObject:[NSString stringWithFormat:@"%@=chu(%lu)", ivarName,
                    (unsigned long)[(NSString *)value length]]];
            } else if ([value isKindOfClass:[NSAttributedString class]]) {
                [findings addObject:[NSString stringWithFormat:@"%@=chu-phong(%lu)", ivarName,
                    (unsigned long)[(NSAttributedString *)value length]]];
            } else if ([value isKindOfClass:[NSArray class]] ||
                       [value isKindOfClass:[NSSet class]]) {
                for (id el in (NSArray *)value) {
                    if (CEIsComponentObject(el)) [children addObject:el];
                }
            } else if ([value isKindOfClass:[NSDictionary class]]) {
                for (id el in [(NSDictionary *)value allValues]) {
                    if (CEIsComponentObject(el)) [children addObject:el];
                }
            } else if (CEIsComponentObject(value)) {
                [children addObject:value];
            }
        }
        if (ivars) free(ivars);
        cls = class_getSuperclass(cls);
    }
    NSMutableString *indent = [[NSMutableString alloc] init];
    for (NSInteger i = 0; i < depth; i++) [indent appendString:@"  "];
    NSString *suffix = [findings count] ?
        [NSString stringWithFormat:@" [%@]", [findings componentsJoinedByString:@", "]] : @"";
    [lines addObject:[NSString stringWithFormat:@"%@%@%@", indent,
                      NSStringFromClass([comp class]), suffix]];
    for (id child in children) {
        CEWalkComponentTree(child, depth + 1, lines, nodeCount, visited);
    }
}

// ---------------------------------------------------------------------------
// DO THI DU LIEU (1.0.17): di theo moi ivar dang doi tuong tu mot
// goc cho truoc, ghi class cua tung nut va moi ivar chuoi ky tu no
// giu (chi DO DAI) — tim noi chu that cua bai viet/binh luan nam
// trong lop du lieu phia sau component.
// ---------------------------------------------------------------------------
static BOOL CEGraphShouldSkip(Class cls) {
    NSString *name = NSStringFromClass(cls);
    if (!name) return YES;
    if ([name hasPrefix:@"UI"] || [name hasPrefix:@"CA"]) return YES;
    NSArray *fragments = @[@"Logger", @"Analytics", @"dispatch",
                           @"WeakObjectContainer", @"PLog", @"Queue"];
    for (NSString *f in fragments) {
        if ([name rangeOfString:f].location != NSNotFound) return YES;
    }
    return NO;
}

static void CEWalkObjectGraph(id obj, NSInteger depth, NSMutableArray *lines,
                              NSUInteger *nodeCount, NSMutableSet *visited,
                              NSUInteger *stringCount) {
    if (!obj || depth > 14 || *nodeCount > 600) return;
    NSValue *key = [NSValue valueWithPointer:(__bridge const void *)obj];
    if ([visited containsObject:key]) return;
    [visited addObject:key];
    (*nodeCount)++;
    NSMutableArray *findings = [[NSMutableArray alloc] init];
    NSMutableArray *children = [[NSMutableArray alloc] init];
    Class cls = [obj class];
    while (cls && cls != [NSObject class]) {
        unsigned int count = 0;
        Ivar *ivars = class_copyIvarList(cls, &count);
        for (unsigned int i = 0; i < count; i++) {
            const char *enc = ivar_getTypeEncoding(ivars[i]);
            if (!enc || enc[0] != '@') continue;
            id value = nil;
            @try { value = object_getIvar(obj, ivars[i]); } @catch (NSException *e) { value = nil; }
            if (!value) continue;
            const char *rawName = ivar_getName(ivars[i]);
            NSString *ivarName = rawName ? [NSString stringWithUTF8String:rawName] : @"?";
            if ([value isKindOfClass:[NSString class]]) {
                [findings addObject:[NSString stringWithFormat:@"%@=chu(%lu)", ivarName,
                    (unsigned long)[(NSString *)value length]]];
                (*stringCount)++;
            } else if ([value isKindOfClass:[NSAttributedString class]]) {
                [findings addObject:[NSString stringWithFormat:@"%@=chu-phong(%lu)", ivarName,
                    (unsigned long)[(NSAttributedString *)value length]]];
                (*stringCount)++;
            } else if ([value isKindOfClass:[NSArray class]] ||
                       [value isKindOfClass:[NSSet class]]) {
                for (id el in (NSArray *)value) {
                    if ([el isKindOfClass:[NSString class]]) {
                        [findings addObject:[NSString stringWithFormat:@"%@[]=chu(%lu)", ivarName,
                            (unsigned long)[(NSString *)el length]]];
                        (*stringCount)++;
                    } else if (!CEGraphShouldSkip([el class])) {
                        [children addObject:el];
                    }
                }
            } else if ([value isKindOfClass:[NSDictionary class]]) {
                for (id el in [(NSDictionary *)value allValues]) {
                    if ([el isKindOfClass:[NSString class]]) {
                        [findings addObject:[NSString stringWithFormat:@"%@{}=chu(%lu)", ivarName,
                            (unsigned long)[(NSString *)el length]]];
                        (*stringCount)++;
                    } else if (!CEGraphShouldSkip([el class])) {
                        [children addObject:el];
                    }
                }
            } else if (!CEGraphShouldSkip([value class])) {
                [children addObject:value];
            }
        }
        if (ivars) free(ivars);
        cls = class_getSuperclass(cls);
    }
    NSMutableString *indent = [[NSMutableString alloc] init];
    for (NSInteger i = 0; i < depth; i++) [indent appendString:@"  "];
    NSString *suffix = [findings count] ?
        [NSString stringWithFormat:@" [%@]", [findings componentsJoinedByString:@", "]] : @"";
    [lines addObject:[NSString stringWithFormat:@"%@%@%@", indent,
                      NSStringFromClass([obj class]), suffix]];
    for (id child in children) {
        CEWalkObjectGraph(child, depth + 1, lines, nodeCount, visited, stringCount);
    }
}

// ---------------------------------------------------------------------------
// DO LOP VE (1.0.18): di doc cay layer ben trong CKComponentRootView
// cua cell — ghi class cua tung layer va DO DAI cua property string
// neu layer co (CATextLayer). Tim root view qua ivar _rootView hoac
// quet subview theo ten class CKComponentRootView.
// ---------------------------------------------------------------------------
static void CEWalkLayerTree(CALayer *layer, NSInteger depth, NSMutableArray *lines,
                            NSUInteger *nodeCount, NSUInteger *textCount) {
    if (!layer) return;
    // 1.0.20 — AN TOAN: vong do cu (1.0.18/1.0.19) di doc truc tiep
    // cay layer dang song; khi Facebook thay lop ve cua cell (an
    // giu chon chu), layer bi giai phong giua luc doc -> VANG APP.
    // Cach moi: gom toan bo layer vao mang (mang RETAIN tung layer)
    // theo chieu rong truoc, roi moi doc thong tin tu ban da giu.
    NSMutableArray *flat = [[NSMutableArray alloc] init];
    NSMutableArray *flatDepths = [[NSMutableArray alloc] init];
    [flat addObject:layer];
    [flatDepths addObject:@0];
    NSUInteger head = 0;
    while (head < [flat count] && [flat count] < 300) {
        CALayer *current = flat[head];
        NSInteger d = [flatDepths[head] integerValue];
        head++;
        if (d >= 20) continue;
        for (CALayer *sub in [current sublayers]) {
            [flat addObject:sub];
            [flatDepths addObject:@(d + 1)];
            if ([flat count] >= 300) break;
        }
    }
    *nodeCount = [flat count];
    Class textLayerClass = objc_getClass("CATextLayer");
    for (NSUInteger i = 0; i < [flat count]; i++) {
        CALayer *item = flat[i];
        NSInteger d = [flatDepths[i] integerValue];
        NSString *note = @"";
        // Chi doc "string" tren dung CATextLayer — khong goi
        // selector mu tren layer la (1.0.20).
        if (textLayerClass && [item isKindOfClass:textLayerClass]) {
            @try {
                id str = [item performSelector:@selector(string)];
                if ([str isKindOfClass:[NSString class]]) {
                    note = [NSString stringWithFormat:@" [string: chu dai %lu]",
                        (unsigned long)[(NSString *)str length]];
                    (*textCount)++;
                } else if ([str isKindOfClass:[NSAttributedString class]]) {
                    note = [NSString stringWithFormat:@" [string: chu-phong dai %lu]",
                        (unsigned long)[(NSAttributedString *)str length]];
                    (*textCount)++;
                }
            } @catch (NSException *e) { note = @""; }
        }
        NSMutableString *indent = [[NSMutableString alloc] init];
        for (NSInteger j = 0; j < d; j++) [indent appendString:@"  "];
        [lines addObject:[NSString stringWithFormat:@"%@%@%@",
                          indent, NSStringFromClass([item class]), note]];
    }
}

static UIView *CEFindRootViewInCell(UIView *cell) {
    if (!cell) return nil;
    // Cua 1: ivar _rootView (CKCollectionViewCell).
    Class cls = [cell class];
    while (cls && cls != [NSObject class]) {
        Ivar iv = class_getInstanceVariable(cls, "_rootView");
        if (iv) {
            id value = nil;
            @try { value = object_getIvar(cell, iv); } @catch (NSException *e) { value = nil; }
            if ([value isKindOfClass:[UIView class]]) return (UIView *)value;
            break;
        }
        cls = class_getSuperclass(cls);
    }
    // Cua 2: quet subview sau toi 4 tang tim CKComponentRootView.
    NSMutableArray *queue = [NSMutableArray arrayWithObject:cell];
    NSMutableArray *depths = [NSMutableArray arrayWithObject:@0];
    while ([queue count] > 0) {
        UIView *v = [queue firstObject]; [queue removeObjectAtIndex:0];
        NSInteger d = [[depths firstObject] integerValue]; [depths removeObjectAtIndex:0];
        if ([NSStringFromClass([v class]) isEqualToString:@"CKComponentRootView"]) return v;
        if (d >= 4) continue;
        for (UIView *sub in [v subviews]) {
            [queue addObject:sub];
            [depths addObject:@(d + 1)];
        }
    }
    return nil;
}

static BOOL CEIsHostingViewClass(Class cls) {
    Class c = cls;
    while (c) {
        NSString *name = NSStringFromClass(c);
        if ([name isEqualToString:@"CKComponentHostingView"]) return YES;
        c = class_getSuperclass(c);
    }
    NSString *own = NSStringFromClass(cls);
    return own && [own rangeOfString:@"HostingView"].location != NSNotFound;
}

static void CEFindHostingViews(UIView *view, NSInteger depth, NSMutableArray *out) {
    if (!view || depth > 16 || [out count] >= 6) return;
    if (CEIsHostingViewClass([view class])) {
        [out addObject:view];
    }
    for (UIView *subview in view.subviews) {
        if ([out count] >= 6) break;
        CEFindHostingViews(subview, depth + 1, out);
    }
}

static id CEComponentFromHost(id host, NSInteger depth) {
    if (!host || depth > 3) return nil;
    id root = nil;
    @try { root = [host valueForKey:@"component"]; } @catch (NSException *e) { root = nil; }
    if (root && CEIsComponentObject(root)) return root;
    @try { root = [host valueForKey:@"currentComponent"]; } @catch (NSException *e) { root = nil; }
    if (root && CEIsComponentObject(root)) return root;
    NSMutableArray *values = [[NSMutableArray alloc] init];
    Class cls = [host class];
    while (cls && cls != [NSObject class]) {
        unsigned int count = 0;
        Ivar *ivars = class_copyIvarList(cls, &count);
        for (unsigned int i = 0; i < count; i++) {
            const char *enc = ivar_getTypeEncoding(ivars[i]);
            if (!enc || enc[0] != '@') continue;
            id value = nil;
            @try { value = object_getIvar(host, ivars[i]); } @catch (NSException *e) { value = nil; }
            if (value) [values addObject:value];
        }
        if (ivars) free(ivars);
        cls = class_getSuperclass(cls);
    }
    for (id value in values) {
        if (CEIsComponentObject(value)) return value;
    }
    for (id value in values) {
        // 1.0.16: de quy vao hosting view VA moi doi tuong ho CK
        // (CKComponentTree / CKComponentGenerator / DataSourceItem /
        // RootView) — component goc nam sau cac lop nay.
        BOOL hosting = [value isKindOfClass:[UIView class]] &&
                       CEIsHostingViewClass([value class]);
        BOOL ckFamily = [NSStringFromClass([value class]) hasPrefix:@"CK"];
        if (hosting || ckFamily) {
            id nested = CEComponentFromHost(value, depth + 1);
            if (nested) return nested;
        }
    }
    return nil;
}

static id CEHostingRootComponent(UIView *hostingView) {
    return CEComponentFromHost(hostingView, 0);
}

// Dump bo cuc GON rieng cho Facebook (1.0.15): chi ivar dang doi
// tuong cua tung lop, dung lai truoc cac lop he thong, KHONG liet ke
// properties — ham dump chung qua dai dong, nuot het ngan sach log.
static void CEFBLeanLayout(id instance, NSString *label, NSMutableArray *lines) {
    if (!instance) return;
    NSSet *stopClasses = [NSSet setWithObjects:@"UIView", @"UIScrollView",
        @"UICollectionViewCell", @"UITableViewCell", @"UIControl",
        @"UIResponder", @"NSObject", @"CALayer", nil];
    [lines addObject:[NSString stringWithFormat:@"do-fb-gon: %@ — lop %@",
                      label, NSStringFromClass([instance class])]];
    Class cls = [instance class];
    while (cls && ![stopClasses containsObject:NSStringFromClass(cls)]) {
        unsigned int count = 0;
        Ivar *ivars = class_copyIvarList(cls, &count);
        for (unsigned int i = 0; i < count; i++) {
            const char *enc = ivar_getTypeEncoding(ivars[i]);
            if (!enc || enc[0] != '@') continue;
            const char *rawName = ivar_getName(ivars[i]);
            NSString *ivarName = rawName ? [NSString stringWithUTF8String:rawName] : @"?";
            NSString *typeName = [NSString stringWithUTF8String:enc];
            id value = nil;
            @try { value = object_getIvar(instance, ivars[i]); } @catch (NSException *e) { value = nil; }
            NSString *valueClass = value ? NSStringFromClass([value class]) : @"(nil)";
            NSString *lengthNote = @"";
            if ([value isKindOfClass:[NSString class]]) {
                lengthNote = [NSString stringWithFormat:@" (chu dai %lu)",
                    (unsigned long)[(NSString *)value length]];
            } else if ([value isKindOfClass:[NSAttributedString class]]) {
                lengthNote = [NSString stringWithFormat:@" (chu-phong dai %lu)",
                    (unsigned long)[(NSAttributedString *)value length]];
            }
            [lines addObject:[NSString stringWithFormat:
                @"do-fb-gon:   %@.%@ : %@ -> %@%@", NSStringFromClass(cls),
                ivarName, typeName, valueClass, lengthNote]];
        }
        if (ivars) free(ivars);
        cls = class_getSuperclass(cls);
    }
}

static NSInteger gCEFBWalkTotal = 0;
static NSMutableDictionary *gCEFBWalkCounts = nil;

static void CEProbeFacebookCellIfNeeded(UIView *cell) {
    // 1.0.21: TAT TOAN BO vong do Facebook de kiem chung vang app
    // khi an giu (xem tieu de file). Module FB tam thoi chi con
    // nut tron + bang trong app.
    return;
    if (!gCEEnabled || !gCEIsFacebook || !cell) return;
    NSString *cellClass = NSStringFromClass([cell class]);
    if (!cellClass) return;
    // 1.0.15: bo nhieu cell he thong (menu sua chu, ban phim...) —
    // chi do cell cua Facebook/ComponentKit.
    if ([cellClass rangeOfString:@"FB"].location == NSNotFound &&
        [cellClass rangeOfString:@"CK"].location == NSNotFound &&
        [cellClass rangeOfString:@"Component"].location == NSNotFound) return;
    BOOL go = NO;
    [gCELock lock];
    if (!gCEFBWalkCounts) gCEFBWalkCounts = [[NSMutableDictionary alloc] init];
    NSUInteger seen = [gCEFBWalkCounts[cellClass] unsignedLongValue];
    if (seen < 3 && gCEFBWalkTotal < 12) {
        gCEFBWalkCounts[cellClass] = @(seen + 1);
        gCEFBWalkTotal++;
        go = YES;
    }
    [gCELock unlock];
    if (!go) return;
    [[CEProbeHelper sharedHandler] performSelector:@selector(walkFacebookRootView:)
                                        withObject:cell
                                        afterDelay:0.6];
    // 1.0.18: do them cay LAYER cua root view o +1.4s (component
    // dung hinh xong moi co layer chu).
    [[CEProbeHelper sharedHandler] performSelector:@selector(walkFacebookLayers:)
                                        withObject:cell
                                        afterDelay:1.4];
}

// Thu thap cac UITableView trong mot cay view (dump menu an giu, 1.0.7).
static void CECollectTables(UIView *view, NSInteger depth, NSMutableArray *tables) {
    if (!view || depth > 12 || [tables count] >= 6) return;
    if ([view isKindOfClass:[UITableView class]]) {
        [tables addObject:view];
    }
    for (UIView *subview in view.subviews) {
        if ([tables count] >= 6) break;
        CECollectTables(subview, depth + 1, tables);
    }
}

// Dem/ghi cac nhan chu + nut bam trong mot view (dump o menu, 1.0.7) —
// chi ghi lop class va DO DAI chu/tieu de, khong ghi noi dung.
static void CECountLabelsInView(UIView *view, NSInteger depth, NSUInteger *count,
                                NSMutableArray *lines) {
    if (!view || depth > 6 || [lines count] >= 200) return;
    if ([view isKindOfClass:[UILabel class]]) {
        UILabel *label = (UILabel *)view;
        *count += 1;
        [lines addObject:[NSString stringWithFormat:@"do menu: nhan %@ dai %lu",
                          NSStringFromClass([view class]),
                          (unsigned long)[label.text length]]];
    } else if ([view isKindOfClass:[UIButton class]]) {
        UIButton *button = (UIButton *)view;
        [lines addObject:[NSString stringWithFormat:@"do menu: nut %@ tieu de dai %lu",
                          NSStringFromClass([view class]),
                          (unsigned long)[button.currentTitle length]]];
    }
    for (UIView *subview in view.subviews) {
        if ([lines count] >= 200) break;
        CECountLabelsInView(subview, depth + 1, count, lines);
    }
}

// Thu thap cac UIScrollView THUAN trong overlay (ban xem truoc cua
// tin nhan bi an giu) — bo qua UITableView/UICollectionView (da dump
// rieng) va khong di vao ruot cua chung. (1.0.8)
static void CECollectScrollViews(UIView *view, NSInteger depth, NSMutableArray *scrolls) {
    if (!view || depth > 12 || [scrolls count] >= 2) return;
    if ([view isKindOfClass:[UITableView class]] ||
        [view isKindOfClass:[UICollectionView class]]) {
        return;
    }
    if ([view isKindOfClass:[UIScrollView class]]) {
        [scrolls addObject:view];
    }
    for (UIView *subview in view.subviews) {
        if ([scrolls count] >= 2) break;
        CECollectScrollViews(subview, depth + 1, scrolls);
    }
}

// Dump TEN ivar + kieu + properties cua mot instance va cac lop cha
// (toi 4 tang, dung truoc NSObject). Voi ivar object o lop goc, ghi
// them LOP cua gia tri hien tai (chi ten lop — khong doc noi dung).
// Muc dich: tim cho nao giu tin nhan bi an giu trong overlay/menu.
static void CEDumpClassLayout(id instance, NSString *label, NSMutableArray *lines) {
    if (!instance) return;
    Class cls = [instance class];
    int depth = 0;
    while (cls && cls != [NSObject class] && depth < 4 && [lines count] < 400) {
        [lines addObject:[NSString stringWithFormat:@"do lop: %@ — lop %@",
                          label, NSStringFromClass(cls)]];
        unsigned int ivarCount = 0;
        Ivar *ivars = class_copyIvarList(cls, &ivarCount);
        for (unsigned int i = 0; i < ivarCount; i++) {
            const char *name = ivar_getName(ivars[i]);
            const char *type = ivar_getTypeEncoding(ivars[i]);
            NSString *line = [NSString stringWithFormat:@"do lop: ivar %s : %s",
                              name ? name : "?", type ? type : "?"];
            if (depth == 0 && type && type[0] == '@') {
                @try {
                    id value = object_getIvar(instance, ivars[i]);
                    if (value) {
                        line = [line stringByAppendingFormat:@" -> gia tri lop %@",
                                NSStringFromClass([value class])];
                    }
                } @catch (NSException *ignored) {}
            }
            [lines addObject:line];
            if ([lines count] >= 400) break;
        }
        if (ivars) free(ivars);
        unsigned int propCount = 0;
        objc_property_t *properties = class_copyPropertyList(cls, &propCount);
        NSMutableArray *propNames = [[NSMutableArray alloc] init];
        for (unsigned int i = 0; i < propCount; i++) {
            const char *name = property_getName(properties[i]);
            if (name) [propNames addObject:[NSString stringWithUTF8String:name]];
        }
        if (properties) free(properties);
        if ([propNames count] > 0) {
            [lines addObject:[NSString stringWithFormat:@"do lop: properties %@ (%lu): %@",
                              NSStringFromClass(cls), (unsigned long)[propNames count],
                              [propNames componentsJoinedByString:@", "]]];
        }
        cls = class_getSuperclass(cls);
        depth += 1;
    }
}

// ---------------------------------------------------------------------------
// MODULE SUA QUA MENU AN GIU (1.0.9)
// ---------------------------------------------------------------------------

// Doc gia tri mot ivar theo ten (chi dung cho cac ivar da biet chac tu
// dump 1.0.8: _messageRowCell, _messageContentView, _messageRow).
static id CEIvarValue(id object, const char *ivarName) {
    if (!object || !ivarName) return nil;
    id value = nil;
    @try {
        Ivar ivar = class_getInstanceVariable([object class], ivarName);
        if (ivar) value = object_getIvar(object, ivar);
    } @catch (NSException *ignored) {}
    return value;
}

// Nhan co chu dai nhat trong mot cay view (ben trong MSGMessageBodyView).
static UILabel *CEFindLongestLabelInView(UIView *view) {
    UILabel *best = nil;
    if ([view isKindOfClass:[UILabel class]]) {
        UILabel *label = (UILabel *)view;
        if ([label.text length] > 0) best = label;
    }
    for (UIView *subview in view.subviews) {
        UILabel *candidate = CEFindLongestLabelInView(subview);
        if (candidate && (!best || [candidate.text length] > [best.text length])) {
            best = candidate;
        }
    }
    return best;
}

// Tim nhan bong bong: nhan dai nhat nam trong MSGMessageBodyView dau
// tien tim thay (duong di da chung minh o log 1.0.8).
static UILabel *CEFindBubbleLabel(UIView *view) {
    if (!view) return nil;
    if ([NSStringFromClass([view class]) isEqualToString:@"MSGMessageBodyView"]) {
        return CEFindLongestLabelInView(view);
    }
    for (UIView *subview in view.subviews) {
        UILabel *found = CEFindBubbleLabel(subview);
        if (found) return found;
    }
    return nil;
}

// Dung bang sua cho mot nhan bong bong: giai quyet chu goc bang tra
// nguoc kho ban sua (chu dang hien la ban sua thi goc la khoa cua no).
// Tra nil neu khong dung duoc. Dung chung cho moi duong vao.
static CEEditorViewController *CEBuildEditorForBubbleLabel(UILabel *label, NSString *source) {
    if (!label) {
        CEWriteLogLine([NSString stringWithFormat:
            @"sua: dung bang sua that bai (nguon %@) — khong co nhan", source]);
        return nil;
    }
    NSString *displayed = label.text ? label.text : @"";
    NSString *original = displayed;
    BOOL isEdited = NO;
    [gCELock lock];
    for (NSString *key in gCEEdits) {
        if ([gCEEdits[key] isEqualToString:displayed]) {
            original = key;
            isEdited = YES;
            break;
        }
    }
    [gCELock unlock];
    if ([original length] == 0) {
        CEWriteLogLine([NSString stringWithFormat:
            @"sua: dung — chu goc rong (nguon %@)", source]);
        return nil;
    }
    CEEditorViewController *editor =
        [[CEEditorViewController alloc] initWithLabel:label
                                         originalText:original
                                          currentText:displayed
                                             isEdited:isEdited];
    editor.modalPresentationStyle = UIModalPresentationPageSheet;
    CEWriteLogLine([NSString stringWithFormat:
        @"sua: da dung bang sua (nguon %@), goc dai %lu, da sua=%d",
        source, (unsigned long)[original length], isEdited ? 1 : 0]);
    return editor;
}

// Mo bang sua ngay tu mot presenter (duong cu chi cu).
static void CEOpenEditorForBubbleLabel(UILabel *label, UIViewController *presenter,
                                       NSString *source) {
    if (!presenter) {
        CEWriteLogLine([NSString stringWithFormat:
            @"sua: mo bang sua that bai (nguon %@) — khong co presenter", source]);
        return;
    }
    CEEditorViewController *editor = CEBuildEditorForBubbleLabel(label, source);
    if (!editor) return;
    [presenter presentViewController:editor animated:YES completion:nil];
}

// (1.0.10: da bo CEHandleEditMenuTap + swizzle didSelect — xem tieu de
// file. Diem vao sua nay la nut noi editPillTapped trong CEProbeHelper.)

// ---------------------------------------------------------------------------
// SOI MODEL (1.0.36, duong A): dump cau truc mot doi tuong —
// ten ivar + kieu + (voi chuoi) DO DAI; properties; method
// lien quan text/body/content/row/configure/model. Sau 1 tang
// vao doi tuong long co ten lop chua "Message" (ung vien model
// tin nhan). CHI DOC.
// ---------------------------------------------------------------------------
static void CEDumpModelObject(id obj, NSString *tag, NSUInteger depth) {
    if (!obj) return;
    Class cls = [obj class];
    NSMutableArray *lines = [[NSMutableArray alloc] init];
    [lines addObject:[NSString stringWithFormat:
        @"model(%@): lop %@ (sau %lu)", tag, NSStringFromClass(cls), (unsigned long)depth]];
    id nestedCandidate = nil;
    Class walkClass = cls;
    NSUInteger classDepth = 0;
    while (walkClass && classDepth < 4 && walkClass != [NSObject class]) {
        unsigned int ivarCount = 0;
        Ivar *ivars = class_copyIvarList(walkClass, &ivarCount);
        if (classDepth > 0 && ivarCount > 0) {
            [lines addObject:[NSString stringWithFormat:
                @"  -- ivar lop cha %@ --", NSStringFromClass(walkClass)]];
        }
        for (unsigned int i = 0; i < ivarCount && i < 70; i++) {
            const char *name = ivar_getName(ivars[i]);
            const char *type = ivar_getTypeEncoding(ivars[i]);
            NSString *desc = @"";
            if (type && type[0] == '@') {
                @try {
                    id value = object_getIvar(obj, ivars[i]);
                    if ([value isKindOfClass:[NSString class]]) {
                        desc = [NSString stringWithFormat:@" = chuoi dai %lu",
                            (unsigned long)[(NSString *)value length]];
                    } else if ([value isKindOfClass:[NSAttributedString class]]) {
                        desc = [NSString stringWithFormat:@" = chuoi dinh dang dai %lu",
                            (unsigned long)[(NSAttributedString *)value length]];
                    } else if (value) {
                        desc = [NSString stringWithFormat:@" = %@",
                            NSStringFromClass([value class])];
                        if (depth == 0 && !nestedCandidate &&
                            [NSStringFromClass([value class]) rangeOfString:@"Message"].location != NSNotFound &&
                            ![value isKindOfClass:[UIView class]] &&
                            ![value isKindOfClass:[UIViewController class]]) {
                            nestedCandidate = value;
                        }
                    } else {
                        desc = @" = nil";
                    }
                } @catch (NSException *exception) {
                    desc = @" = <loi doc>";
                }
            }
            [lines addObject:[NSString stringWithFormat:@"  ivar %s : %s%@",
                name ?: "?", type ?: "?", desc]];
        }
        if (ivars) free(ivars);
        walkClass = class_getSuperclass(walkClass);
        classDepth++;
    }
    unsigned int propCount = 0;
    objc_property_t *props = class_copyPropertyList(cls, &propCount);
    NSMutableArray *propNames = [[NSMutableArray alloc] init];
    for (unsigned int i = 0; i < propCount && i < 50; i++) {
        NSString *pname = [NSString stringWithUTF8String:property_getName(props[i])];
        NSString *plow = [pname lowercaseString];
        if ([plow rangeOfString:@"text"].location != NSNotFound ||
            [plow rangeOfString:@"body"].location != NSNotFound ||
            [plow rangeOfString:@"message"].location != NSNotFound) {
            const char *attrs = property_getAttributes(props[i]);
            [propNames addObject:[NSString stringWithFormat:@"%@{%s}", pname, attrs ?: "?"]];
        } else {
            [propNames addObject:pname];
        }
    }
    if (props) free(props);
    if ([propNames count] > 0) {
        [lines addObject:[NSString stringWithFormat:@"  properties (%lu): %@",
            (unsigned long)[propNames count], [propNames componentsJoinedByString:@", "]]];
    }
    unsigned int methodCount = 0;
    Method *methods = class_copyMethodList(cls, &methodCount);
    NSMutableArray *rel = [[NSMutableArray alloc] init];
    for (unsigned int i = 0; i < methodCount && [rel count] < 40; i++) {
        NSString *mname = NSStringFromSelector(method_getName(methods[i]));
        NSString *low = [mname lowercaseString];
        if ([low rangeOfString:@"text"].location != NSNotFound ||
            [low rangeOfString:@"body"].location != NSNotFound ||
            [low rangeOfString:@"content"].location != NSNotFound ||
            [low rangeOfString:@"row"].location != NSNotFound ||
            [low rangeOfString:@"configure"].location != NSNotFound ||
            [low rangeOfString:@"model"].location != NSNotFound) {
            [rel addObject:mname];
        }
    }
    if (methods) free(methods);
    if ([rel count] > 0) {
        [lines addObject:[NSString stringWithFormat:@"  method lien quan (%lu): %@",
            (unsigned long)[rel count], [rel componentsJoinedByString:@", "]]];
    }
    CEWriteLogLines(lines);
    if (nestedCandidate) {
        CEDumpModelObject(nestedCandidate,
            [tag stringByAppendingString:@"+nested"], depth + 1);
    }
}

// ---------------------------------------------------------------------------
// CO GIAN BONG BONG (1.0.19): sau khi thay chu, do lai kich thuoc chu
// va co gian MSGMessageBodyView + nhan theo, giu nguyen phan dem
// (padding) ma Messenger da dat. Thieu buoc nay, chu sua dai bi ep
// vao khung cua chu goc ngan nen hien sai (loi anh bao 2026-12-06).
// ---------------------------------------------------------------------------
// 1.0.32: tim MSGMessageBubbleView bao tron body (toa do
// cell) — tam nen that cua bong bong, anh em cua body.
static UIView *CEFindBubbleViewForBody(UIView *cell, UIView *body) {
    if (!cell || !body) return nil;
    CGRect bodyInCell = [body convertRect:body.bounds toView:cell];
    NSMutableArray<UIView *> *queue = [NSMutableArray arrayWithObject:cell];
    NSUInteger seen = 0;
    while ([queue count] > 0 && seen < 80) {
        UIView *cur = queue[0];
        [queue removeObjectAtIndex:0];
        seen++;
        if ([NSStringFromClass([cur class]) isEqualToString:@"MSGMessageBubbleView"]) {
            CGRect bubbleInCell = [cur convertRect:cur.bounds toView:cell];
            if (CGRectContainsRect(bubbleInCell, bodyInCell)) return cur;
        }
        for (UIView *sub in [cur subviews]) [queue addObject:sub];
    }
    return nil;
}

static void CEFitBubbleLabelToText(UILabel *label) {
    if (!label) return;
    NSString *text = label.text;
    if (!text) return;
    UIView *body = label.superview;
    while (body && ![NSStringFromClass([body class]) isEqualToString:@"MSGMessageBodyView"]) {
        body = body.superview;
    }
    // 1.0.23: siet — chi co gian nhan that su nam trong
    // MSGMessageBodyView (truoc day du phong superview truc tiep,
    // qua rong khi goi tu hook).
    if (!body) return;
    UIView *cell = body;
    while (cell && ![cell isKindOfClass:[UICollectionViewCell class]] &&
           ![cell isKindOfClass:[UITableViewCell class]]) {
        cell = cell.superview;
    }
    // 1.0.29: mo khoa so dong — nhan khoa 1 dong thi khung cao
    // bao nhieu cung chi ve 1 dong (nghi pham chinh cua loi chu
    // bi cat o 1.0.28).
    label.numberOfLines = 0;
    // 1.0.26: khung con 0 = cell chua dung hinh xong — bo qua,
    // nhip gian sau se bat kip; gian luc nay ra khung sai.
    if (label.frame.size.width < 1.0 || label.frame.size.height < 1.0 ||
        body.frame.size.width < 1.0 || body.frame.size.height < 1.0) return;
    CGFloat cellWidth = cell ? cell.bounds.size.width
                             : [UIScreen mainScreen].bounds.size.width;
    CGFloat paddingX = MAX(body.frame.size.width - label.frame.size.width, 0.0);
    CGFloat paddingY = MAX(body.frame.size.height - label.frame.size.height, 0.0);
    CGFloat maxTextWidth = cellWidth * 0.70 - paddingX;
    if (maxTextWidth < 60.0) maxTextWidth = 60.0;
    UIFont *font = label.font ?: [UIFont systemFontOfSize:17.0];
    CGSize fit = [text boundingRectWithSize:CGSizeMake(maxTextWidth, CGFLOAT_MAX)
                    options:NSStringDrawingUsesLineFragmentOrigin
                    attributes:@{NSFontAttributeName: font} context:nil].size;
    CGFloat newTextW = MIN(ceil(fit.width), maxTextWidth);
    CGFloat newTextH = ceil(fit.height);
    CGRect bodyOld = body.frame;
    CGFloat newBodyW = newTextW + paddingX;
    CGFloat newBodyH = newTextH + paddingY;
    CGFloat dW = newBodyW - bodyOld.size.width;
    CGFloat dH = newBodyH - bodyOld.size.height;
    // 1.0.28: nguong 1.5pt (truoc 1.0 — dong log 100x22 -> 100x21
    // lech dung 1.0pt truot qua vi so sanh < 1.0 la so chat).
    if (fabs(dW) < 1.5 && fabs(dH) < 1.5) return;
    BOOL anchorRight = NO;
    if (cell) {
        CGRect bodyInCell = [body convertRect:body.bounds toView:cell];
        CGFloat rightGap = cellWidth - (bodyInCell.origin.x + bodyInCell.size.width);
        anchorRight = rightGap < bodyInCell.origin.x;
    }
    // 1.0.32: len ke hoach cho MSGMessageBubbleView TRUOC khi
    // doi khung: phan dem cua bubble quanh body (toa do cell).
    UIView *bubbleView = nil;
    CGRect newBubbleFrame = CGRectZero;
    CGRect bubbleOldBounds = CGRectZero;
    BOOL hasBubblePlan = NO;
    if (cell) {
        bubbleView = CEFindBubbleViewForBody(cell, body);
        if (bubbleView && bubbleView.superview) {
            CGRect bInCell = [body convertRect:body.bounds toView:cell];
            CGRect bbInCell = [bubbleView convertRect:bubbleView.bounds toView:cell];
            CGFloat padL = bInCell.origin.x - bbInCell.origin.x;
            CGFloat padT = bInCell.origin.y - bbInCell.origin.y;
            CGFloat padR = (bbInCell.origin.x + bbInCell.size.width) -
                           (bInCell.origin.x + bInCell.size.width);
            CGFloat padB = (bbInCell.origin.y + bbInCell.size.height) -
                           (bInCell.origin.y + bInCell.size.height);
            CGRect newBodyInCell = bInCell;
            newBodyInCell.size = CGSizeMake(newBodyW, newBodyH);
            if (anchorRight) {
                newBodyInCell.origin.x = bInCell.origin.x + bInCell.size.width - newBodyW;
            }
            CGRect newBubbleInCell;
            if (padL < 0.0 || padT < 0.0 || padR < 0.0 || padB < 0.0 ||
                padL > 40.0 || padR > 40.0 || padT > 24.0 || padB > 24.0) {
                // 1.0.34: dem bat kha thi = trang thai lech
                // (bubble con gian, body da bi dat lai) — gian
                // bubble theo dung delta cua body.
                newBubbleInCell = CGRectMake(
                    bbInCell.origin.x - (anchorRight ? dW : 0.0),
                    bbInCell.origin.y,
                    bbInCell.size.width + dW,
                    bbInCell.size.height + dH);
            } else {
                newBubbleInCell = CGRectMake(newBodyInCell.origin.x - padL,
                                             newBodyInCell.origin.y - padT,
                                             newBodyW + padL + padR,
                                             newBodyH + padT + padB);
            }
            newBubbleFrame = [cell convertRect:newBubbleInCell
                                        toView:bubbleView.superview];
            bubbleOldBounds = bubbleView.bounds;
            hasBubblePlan = YES;
        }
    }
    CGRect labelFrame = label.frame;
    labelFrame.size = CGSizeMake(newTextW, newTextH);
    label.frame = labelFrame;
    CGRect bodyFrame = bodyOld;
    bodyFrame.size = CGSizeMake(newBodyW, newBodyH);
    if (anchorRight) bodyFrame.origin.x = bodyOld.origin.x + bodyOld.size.width - newBodyW;
    body.frame = bodyFrame;
    // 1.0.26: dong bo TAM NEN bong bong — moi view con (tru nhan
    // chu) va layer con (tru layer cua nhan) cua body co khung
    // trung khop khung body cu deu doi theo co moi.
    for (UIView *sub in [body subviews]) {
        if (sub == label) continue;
        CGRect sf = sub.frame;
        if (fabs(sf.origin.x) < 1.5 && fabs(sf.origin.y) < 1.5 &&
            fabs(sf.size.width - bodyOld.size.width) < 1.5 &&
            fabs(sf.size.height - bodyOld.size.height) < 1.5) {
            sf.size = CGSizeMake(newBodyW, newBodyH);
            sub.frame = sf;
        }
    }
    for (CALayer *subLayer in [body.layer sublayers]) {
        if (subLayer == label.layer) continue;
        CGRect lf = subLayer.frame;
        if (fabs(lf.origin.x) < 1.5 && fabs(lf.origin.y) < 1.5 &&
            fabs(lf.size.width - bodyOld.size.width) < 1.5 &&
            fabs(lf.size.height - bodyOld.size.height) < 1.5) {
            lf.size = CGSizeMake(newBodyW, newBodyH);
            subLayer.frame = lf;
        }
    }
    // 1.0.32: ap khung moi cho bubble view + dong bo cac lop
    // full-bleed ben trong (tam UIView + anh MDSGeneratedImageView).
    if (hasBubblePlan && bubbleView) {
        bubbleView.frame = newBubbleFrame;
        for (UIView *sub in [bubbleView subviews]) {
            CGRect sf = sub.frame;
            if (fabs(sf.origin.x) < 1.5 && fabs(sf.origin.y) < 1.5 &&
                fabs(sf.size.width - bubbleOldBounds.size.width) < 1.5 &&
                fabs(sf.size.height - bubbleOldBounds.size.height) < 1.5) {
                sf.size = newBubbleFrame.size;
                sub.frame = sf;
            }
        }
        for (CALayer *subLayer in [bubbleView.layer sublayers]) {
            CGRect lf = subLayer.frame;
            if (fabs(lf.origin.x) < 1.5 && fabs(lf.origin.y) < 1.5 &&
                fabs(lf.size.width - bubbleOldBounds.size.width) < 1.5 &&
                fabs(lf.size.height - bubbleOldBounds.size.height) < 1.5) {
                lf.size = newBubbleFrame.size;
                subLayer.frame = lf;
            }
        }
    }
    if (cell && fabs(dH) > 0.5) {
        UIView *ancestor = body.superview;
        while (ancestor) {
            CGRect f = ancestor.frame;
            f.size.height += dH;
            ancestor.frame = f;
            if (ancestor == cell) break;
            ancestor = ancestor.superview;
        }
    }
    // 1.0.29: hen kiem chung — 1.5s sau doc lai khung xem
    // LightSpeed co dat lai khong (toi da 8 lan).
    static NSUInteger fitVerifyCount = 0;
    if (fitVerifyCount < 8) {
        fitVerifyCount++;
        [[CEProbeHelper sharedHandler] performSelector:@selector(verifyFitDelayed:)
                                            withObject:label afterDelay:1.5];
    }
    static NSUInteger fitLogCount = 0;
    if (fitLogCount < 20) {
        fitLogCount++;
        CEWriteLogLine([NSString stringWithFormat:
            @"co-gian: bong bong %.0fx%.0f -> %.0fx%.0f (chu dai %lu), nen %.0fx%.0f -> %.0fx%.0f",
            (double)bodyOld.size.width, (double)bodyOld.size.height,
            (double)newBodyW, (double)newBodyH, (unsigned long)[text length],
            (double)bubbleOldBounds.size.width, (double)bubbleOldBounds.size.height,
            (double)newBubbleFrame.size.width, (double)newBubbleFrame.size.height]);
    }
}

// Chu nay co phai la CHU MOI (gia tri trong kho sua) khong — dung
// cho hook layout cua Messenger (1.0.24).
static BOOL CEIsReplacementText(NSString *text) {
    if (!text || [text length] == 0) return NO;
    BOOL found = NO;
    [gCELock lock];
    for (NSString *value in [gCEEdits allValues]) {
        if ([value isEqualToString:text]) { found = YES; break; }
    }
    [gCELock unlock];
    return found;
}

// ---------------------------------------------------------------------------
// MODULE FACEBOOK (1.0.24) — sua hien thi qua man hinh chon chu.
// Xem tieu de file. Nguyen tac an toan: khong do cell/component/
// layer hang loat (cum do cu gay vang); chi doc bien cua man hinh
// chon chu, doc accessibilityLabel cua cell, va quet layer cua
// DUNG cell khop ban sua (gom co retain truoc khi doc).
// ---------------------------------------------------------------------------
static __weak UIViewController *gCEFBSelectionVC = nil;
static UIButton *gCEFBEditPill = nil;
static NSDictionary *gCEFBCoverAttrs = nil;
static NSMutableDictionary *gCEFBSizeByOriginal = nil;  // 1.0.30: chu goc -> co chu lon nhat da do
static NSMutableDictionary *gCEFBColorByOriginal = nil; // 1.0.35: chu goc -> mau nen da ghim
static NSMutableDictionary *gCEFBProfileByOriginal = nil; // 1.0.37: chu goc -> duong soc gradient
static BOOL gCEFBApplyPending = NO;

static void CEFBRemoveEditPill(void) {
    if (gCEFBEditPill) {
        [gCEFBEditPill removeFromSuperview];
        gCEFBEditPill = nil;
    }
}

static void CEFBInstallEditPill(UIViewController *controller) {
    if (!gCEEnabled || !controller || !controller.view) return;
    gCEFBSelectionVC = controller;
    if (gCEFBEditPill && gCEFBEditPill.superview) return;
    UIWindow *window = controller.view.window;
    if (!window) {
        NSMutableString *diag = [[NSMutableString alloc] init];
        window = CEPickBadgeWindow(diag);
    }
    if (!window) return;
    UIButton *pill = [UIButton buttonWithType:UIButtonTypeCustom];
    pill.tag = 771203;
    pill.backgroundColor = [UIColor systemBlueColor];
    pill.layer.cornerRadius = 23.0;
    pill.layer.shadowColor = [UIColor blackColor].CGColor;
    pill.layer.shadowOpacity = 0.3;
    pill.layer.shadowRadius = 6.0;
    pill.layer.shadowOffset = CGSizeMake(0.0, 2.0);
    [pill setTitle:@"Sửa hiển thị" forState:UIControlStateNormal];
    [pill setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    pill.titleLabel.font = [UIFont boldSystemFontOfSize:16.0];
    [pill addTarget:[CEProbeHelper sharedHandler] action:@selector(fbEditPillTapped)
        forControlEvents:UIControlEventTouchUpInside];
    CGFloat pillWidth = 190.0;
    CGFloat pillHeight = 46.0;
    CGRect bounds = window.bounds;
    CGFloat safeBottom = 0.0;
    if (@available(iOS 11.0, *)) safeBottom = window.safeAreaInsets.bottom;
    pill.frame = CGRectMake((bounds.size.width - pillWidth) / 2.0,
                            bounds.size.height - safeBottom - 14.0 - pillHeight,
                            pillWidth, pillHeight);
    pill.autoresizingMask = UIViewAutoresizingFlexibleTopMargin |
                            UIViewAutoresizingFlexibleLeftMargin |
                            UIViewAutoresizingFlexibleRightMargin;
    [window addSubview:pill];
    gCEFBEditPill = pill;
    CEWriteLogLine(@"nut-sua-fb: da hien nut 'Sua hien thi' o tang cua so");
}

// Doc _attributedString tu man hinh chon chu (bang chung log
// 1.0.23). Tra chu thuong; outAttrs nhan thuoc tinh ve chu (font,
// mau) cua doan chu de lop phu dung lai cho giong chu that.
static NSString *CEFBSelectionText(UIViewController *vc, NSDictionary **outAttrs) {
    if (outAttrs) *outAttrs = nil;
    if (!vc) return nil;
    Ivar iv = class_getInstanceVariable([vc class], "_attributedString");
    if (!iv) return nil;
    id value = nil;
    @try { value = object_getIvar(vc, iv); } @catch (NSException *e) { value = nil; }
    if (![value isKindOfClass:[NSAttributedString class]]) return nil;
    NSAttributedString *attr = (NSAttributedString *)value;
    if (outAttrs && [attr length] > 0) {
        *outAttrs = [attr attributesAtIndex:0 effectiveRange:NULL];
    }
    return [attr string];
}

// Gom cay layer co RETAIN (mang giu tung layer) — mau an toan cua
// 1.0.20, dung cho viec phu/go lop trong mot cell.
static void CEFBCollectLayers(CALayer *root, NSMutableArray *out) {
    if (!root) return;
    [out addObject:root];
    NSUInteger head = 0;
    while (head < [out count] && [out count] < 300) {
        CALayer *current = out[head];
        head++;
        for (CALayer *sub in [current sublayers]) {
            [out addObject:sub];
            if ([out count] >= 300) break;
        }
    }
}

static void CEFBRemoveCoversInRootView(UIView *rootView) {
    if (!rootView) return;
    NSMutableArray *flat = [[NSMutableArray alloc] init];
    CEFBCollectLayers(rootView.layer, flat);
    for (CALayer *layer in flat) {
        if ([layer.name isEqualToString:@"ClownEditCover"]) {
            [layer removeFromSuperlayer];
        }
    }
}

// Noi dung tro giup (accessibility) cua cell + cac view con — noi
// Facebook khai bao noi dung bai viet cho VoiceOver; dung de khop
// cell voi chu goc trong kho. Chi doc property, khong do sau.
static NSString *CEFBCellHaystack(UIView *cell) {
    NSMutableString *hay = [[NSMutableString alloc] init];
    if (cell.accessibilityLabel) [hay appendString:cell.accessibilityLabel];
    NSMutableArray *queue = [[NSMutableArray alloc] init];
    for (UIView *sub in [cell subviews]) [queue addObject:sub];
    NSUInteger seen = 0;
    while ([queue count] > 0 && seen < 120) {
        UIView *v = [queue firstObject];
        [queue removeObjectAtIndex:0];
        seen++;
        if (v.accessibilityLabel) {
            [hay appendString:@"\n"];
            [hay appendString:v.accessibilityLabel];
        }
        for (UIView *sub in [v subviews]) [queue addObject:sub];
    }
    return hay;
}

// 1.0.30: cong mau nen — mau gan-den khong the la nen bai viet
// khi giao dien sang (va gan-trang khi giao dien toi); mau khong
// doc duoc thanh phan thi giu hanh vi cu (chap nhan).
static BOOL CEFBColorAcceptable(UIColor *color, UIUserInterfaceStyle style) {
    if (!color) return NO;
    CGFloat cr = 0, cg = 0, cb = 0, ca = 0;
    if (![color getRed:&cr green:&cg blue:&cb alpha:&ca]) return YES;
    BOOL nearBlack = (cr < 0.08 && cg < 0.08 && cb < 0.08);
    BOOL nearWhite = (cr > 0.96 && cg > 0.96 && cb > 0.96);
    if (style == UIUserInterfaceStyleLight && nearBlack) return NO;
    if (style == UIUserInterfaceStyleDark && nearWhite) return NO;
    return YES;
}

// 1.0.35: mau nen tu TRUNG VI cua DAI VANH quanh khoi chu —
// ve vung quanh khoi chu (mo rong 14pt) thanh bitmap, gom
// pixel nam giua khung mo rong va khoi chu (chac chan la nen,
// khong dinh chu), lay trung vi tung kenh. Mot pixel don le
// cua 1.0.31 nhay lung tung tren nen anh/gradient. Bitmap tho
// luu anh nguoc hang (hang 0 o day) — da tinh vao khi doi toa
// do diem kiem tra.
static UIColor *CEFBSampleRingColor(UIView *cell, CALayer *rich) {
    if (!cell || !rich || !cell.layer || !cell.window) return nil;
    CGRect richInCell = [rich convertRect:rich.bounds toLayer:cell.layer];
    CGRect expanded = CGRectIntersection(CGRectInset(richInCell, -14.0, -14.0), cell.bounds);
    if (CGRectIsEmpty(expanded)) return nil;
    NSInteger W = (NSInteger)ceil(expanded.size.width);
    NSInteger H = (NSInteger)ceil(expanded.size.height);
    if (W < 8 || H < 8 || W > 480 || H > 480) return nil;
    UIImage *img = nil;
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(W, H), YES, 1.0);
    CGContextRef uctx = UIGraphicsGetCurrentContext();
    if (uctx) {
        CGContextTranslateCTM(uctx, -expanded.origin.x, -expanded.origin.y);
        [cell.layer renderInContext:uctx];
        img = UIGraphicsGetImageFromCurrentImageContext();
    }
    UIGraphicsEndImageContext();
    if (!img || !img.CGImage) return nil;
    unsigned char *data = (unsigned char *)calloc((size_t)W * (size_t)H * 4, 1);
    if (!data) return nil;
    UIColor *result = nil;
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    CGContextRef ctx = CGBitmapContextCreate(data, W, H, 8, W * 4, cs,
        (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
    if (ctx) {
        CGContextDrawImage(ctx, CGRectMake(0, 0, W, H), img.CGImage);
        CGRect inner = CGRectInset(richInCell, -1.0, -1.0);
        NSUInteger histR[256] = {0}, histG[256] = {0}, histB[256] = {0};
        NSUInteger total = 0;
        for (NSInteger y = 0; y < H; y++) {
            // hang y trong bo nho = hang (H-1-y) cua anh goc
            CGFloat py = expanded.origin.y + (CGFloat)(H - 1 - y) + 0.5;
            for (NSInteger x = 0; x < W; x++) {
                CGFloat px = expanded.origin.x + (CGFloat)x + 0.5;
                if (CGRectContainsPoint(inner, CGPointMake(px, py))) continue;
                unsigned char *pxl = data + (y * W + x) * 4;
                histR[pxl[0]]++; histG[pxl[1]]++; histB[pxl[2]]++;
                total++;
            }
        }
        if (total > 40) {
            NSUInteger half = total / 2;
            NSUInteger acc = 0; NSInteger medR = 0, medG = 0, medB = 0;
            acc = 0; for (NSInteger v = 0; v < 256; v++) { acc += histR[v]; if (acc > half) { medR = v; break; } }
            acc = 0; for (NSInteger v = 0; v < 256; v++) { acc += histG[v]; if (acc > half) { medG = v; break; } }
            acc = 0; for (NSInteger v = 0; v < 256; v++) { acc += histB[v]; if (acc > half) { medB = v; break; } }
            result = [UIColor colorWithRed:medR / 255.0 green:medG / 255.0
                                      blue:medB / 255.0 alpha:1.0];
        }
        CGContextRelease(ctx);
    }
    CGColorSpaceRelease(cs);
    free(data);
    return result;
}

// 1.0.37: duong soc nen doc — trung vi nen o hai dai BEN cua
// khoi chu, chia 6 soc ngang theo chieu cao khoi chu. Tra ve
// mang 6 mau (tren -> duoi) hoac nil. Bitmap tho luu nguoc
// hang — da tinh vao khi doi toa do.
static NSArray *CEFBSampleStripProfile(UIView *cell, CALayer *rich) {
    if (!cell || !rich || !cell.layer || !cell.window) return nil;
    CGRect richInCell = [rich convertRect:rich.bounds toLayer:cell.layer];
    CGRect expanded = CGRectIntersection(CGRectInset(richInCell, -14.0, -14.0), cell.bounds);
    if (CGRectIsEmpty(expanded)) return nil;
    NSInteger W = (NSInteger)ceil(expanded.size.width);
    NSInteger H = (NSInteger)ceil(expanded.size.height);
    if (W < 8 || H < 8 || W > 480 || H > 480) return nil;
    UIImage *img = nil;
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(W, H), YES, 1.0);
    CGContextRef uctx = UIGraphicsGetCurrentContext();
    if (uctx) {
        CGContextTranslateCTM(uctx, -expanded.origin.x, -expanded.origin.y);
        [cell.layer renderInContext:uctx];
        img = UIGraphicsGetImageFromCurrentImageContext();
    }
    UIGraphicsEndImageContext();
    if (!img || !img.CGImage) return nil;
    unsigned char *data = (unsigned char *)calloc((size_t)W * (size_t)H * 4, 1);
    if (!data) return nil;
    NSArray *result = nil;
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    CGContextRef ctx = CGBitmapContextCreate(data, W, H, 8, W * 4, cs,
        (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
    if (ctx) {
        CGContextDrawImage(ctx, CGRectMake(0, 0, W, H), img.CGImage);
        const NSInteger kSlices = 6;
        NSMutableArray *slices = [[NSMutableArray alloc] init];
        for (NSInteger k = 0; k < kSlices; k++) {
            CGFloat y0 = richInCell.origin.y + richInCell.size.height * k / kSlices;
            CGFloat y1 = richInCell.origin.y + richInCell.size.height * (k + 1) / kSlices;
            NSUInteger histR[256] = {0}, histG[256] = {0}, histB[256] = {0};
            NSUInteger total = 0;
            for (NSInteger y = 0; y < H; y++) {
                CGFloat py = expanded.origin.y + (CGFloat)(H - 1 - y) + 0.5;
                if (py < y0 || py >= y1) continue;
                for (NSInteger x = 0; x < W; x++) {
                    CGFloat px = expanded.origin.x + (CGFloat)x + 0.5;
                    BOOL inLeft = px >= expanded.origin.x && px < richInCell.origin.x - 2.0;
                    BOOL inRight = px > richInCell.origin.x + richInCell.size.width + 2.0 &&
                                   px < expanded.origin.x + expanded.size.width;
                    if (!inLeft && !inRight) continue;
                    unsigned char *pxl = data + (y * W + x) * 4;
                    histR[pxl[0]]++; histG[pxl[1]]++; histB[pxl[2]]++;
                    total++;
                }
            }
            if (total > 10) {
                NSUInteger half = total / 2, acc = 0;
                NSInteger medR = 0, medG = 0, medB = 0;
                acc = 0; for (NSInteger v = 0; v < 256; v++) { acc += histR[v]; if (acc > half) { medR = v; break; } }
                acc = 0; for (NSInteger v = 0; v < 256; v++) { acc += histG[v]; if (acc > half) { medG = v; break; } }
                acc = 0; for (NSInteger v = 0; v < 256; v++) { acc += histB[v]; if (acc > half) { medB = v; break; } }
                [slices addObject:[UIColor colorWithRed:medR / 255.0 green:medG / 255.0
                                                  blue:medB / 255.0 alpha:1.0]];
            } else {
                [slices addObject:[NSNull null]];
            }
        }
        // dien soc trong tu soc hop le gan nhat
        BOOL anyValid = NO;
        for (id entry in slices) if (![entry isKindOfClass:[NSNull class]]) { anyValid = YES; break; }
        if (anyValid) {
            for (NSInteger k = 0; k < kSlices; k++) {
                if ([slices[k] isKindOfClass:[NSNull class]]) {
                    UIColor *fill = nil;
                    for (NSInteger d = 1; d < kSlices && !fill; d++) {
                        if (k - d >= 0 && ![slices[k - d] isKindOfClass:[NSNull class]]) fill = slices[k - d];
                        else if (k + d < kSlices && ![slices[k + d] isKindOfClass:[NSNull class]]) fill = slices[k + d];
                    }
                    if (fill) slices[k] = fill;
                }
            }
            result = [slices copy];
        }
        CGContextRelease(ctx);
    }
    CGColorSpaceRelease(cs);
    free(data);
    return result;
}

static NSString *CEFBHexForColor(UIColor *color) {
    if (!color) return @"?";
    CGFloat cr = 0, cg = 0, cb = 0, ca = 0;
    if (![color getRed:&cr green:&cg blue:&cb alpha:&ca]) return @"?";
    return [NSString stringWithFormat:@"#%02X%02X%02X",
            (int)(cr * 255.0), (int)(cg * 255.0), (int)(cb * 255.0)];
}

static void CEFBApplyCoversToCell(UIView *cell) {
    if (!cell) return;
    UIView *rootView = CEFindRootViewInCell(cell);
    if (!rootView) return;
    CEFBRemoveCoversInRootView(rootView);
    NSDictionary *edits = nil;
    [gCELock lock];
    edits = [gCEEdits copy];
    [gCELock unlock];
    if ([edits count] == 0) return;
    NSString *haystack = CEFBCellHaystack(cell);
    NSString *matched = nil;
    for (NSString *original in edits) {
        if ([original length] > 0 &&
            [haystack rangeOfString:original].location != NSNotFound) {
            matched = original;
            break;
        }
    }
    static NSUInteger fbDiagCount = 0;
    if (!matched) {
        if (fbDiagCount < 12) {
            fbDiagCount++;
            CEWriteLogLine([NSString stringWithFormat:
                @"phu-fb: cell %@ — khong khop ban sua nao (noi dung tro giup dai %lu)",
                NSStringFromClass([cell class]), (unsigned long)[haystack length]]);
        }
        return;
    }
    NSMutableArray *flat = [[NSMutableArray alloc] init];
    CEFBCollectLayers(rootView.layer, flat);
    CALayer *rich = nil;
    CGFloat best = 0.0;
    for (CALayer *layer in flat) {
        if ([NSStringFromClass([layer class]) isEqualToString:@"FBRichTextLayer"]) {
            CGFloat area = layer.frame.size.width * layer.frame.size.height;
            if (area > best) { best = area; rich = layer; }
        }
    }
    if (!rich || !rich.superlayer) {
        CEWriteLogLine(@"phu-fb: khop ban sua nhung khong thay FBRichTextLayer trong cell");
        return;
    }
    NSString *replacement = edits[matched];
    UIFont *font = nil;
    UIColor *color = nil;
    if (gCEFBCoverAttrs) {
        font = gCEFBCoverAttrs[NSFontAttributeName];
        color = gCEFBCoverAttrs[NSForegroundColorAttributeName];
    }
    if (![font isKindOfClass:[UIFont class]]) font = [UIFont systemFontOfSize:16.0];
    if (![color isKindOfClass:[UIColor class]]) {
        if (@available(iOS 13.0, *)) color = [UIColor labelColor];
        else color = [UIColor blackColor];
    }
    CGFloat width = rich.frame.size.width;
    // 1.0.28: do lai CO CHU THAT tren feed — thu co 12–44 cho chu
    // GOC, chon co ma chieu cao do duoc gan nhat chieu cao khung
    // FBRichTextLayer (truoc: co tu man hinh chon chu hoac cung
    // 16pt — bai chu to bi ve nho xiu).
    {
        UIFont *bestFont = font;
        CGFloat bestErr = CGFLOAT_MAX;
        for (CGFloat sz = 12.0; sz <= 44.0; sz += 1.0) {
            UIFont *trial = [font fontWithSize:sz];
            if (!trial) continue;
            CGSize m = [matched boundingRectWithSize:CGSizeMake(width, CGFLOAT_MAX)
                        options:NSStringDrawingUsesLineFragmentOrigin
                        attributes:@{NSFontAttributeName: trial} context:nil].size;
            CGFloat err = fabs(m.height - rich.frame.size.height);
            if (err < bestErr) { bestErr = err; bestFont = trial; }
        }
        font = bestFont;
    }
    // 1.0.30: ghim co lon nhat da do cho chu goc nay — lan ap
    // ngay sau luu (cell con dung do) do thap hon co that.
    if (!gCEFBSizeByOriginal) gCEFBSizeByOriginal = [[NSMutableDictionary alloc] init];
    {
        NSNumber *remembered = gCEFBSizeByOriginal[matched];
        if (remembered && [remembered doubleValue] > font.pointSize) {
            UIFont *pinned = [font fontWithSize:[remembered doubleValue]];
            if (pinned) font = pinned;
        } else {
            gCEFBSizeByOriginal[matched] = @(font.pointSize);
        }
    }
    CGSize fit = [replacement boundingRectWithSize:CGSizeMake(width, CGFLOAT_MAX)
                        options:NSStringDrawingUsesLineFragmentOrigin
                        attributes:@{NSFontAttributeName: font} context:nil].size;
    CATextLayer *cover = [CATextLayer layer];
    cover.name = @"ClownEditCover";
    cover.string = [[NSAttributedString alloc] initWithString:replacement
        attributes:@{NSFontAttributeName: font, NSForegroundColorAttributeName: color}];
    cover.wrapped = YES;
    cover.truncationMode = kCATruncationNone;
    cover.contentsScale = [UIScreen mainScreen].scale;
    // 1.0.28: lay mau nen GAN TRUOC XA SAU — chuoi layer tu lop
    // chua FBRichTextLayer di len toi layer cua rootView truoc,
    // roi chuoi view bat dau tu CHINH cell (truoc day bat dau tu
    // cell.superview nen nhan trung lop chua den cua FB).
    UIUserInterfaceStyle ceStyle = cell.traitCollection.userInterfaceStyle;
    // 1.0.31: uu tien mau PIXEL that cua cell; khong doc duoc
    // moi dung chuoi lop + cong mau cua 1.0.30.
    if (!gCEFBColorByOriginal) gCEFBColorByOriginal = [[NSMutableDictionary alloc] init];
    UIColor *bg = gCEFBColorByOriginal[matched];
    NSString *bgSource = @"lop";
    if (bg) {
        bgSource = @"ghim";
    } else {
        bg = CEFBSampleRingColor(cell, rich);
        if (bg) {
            bgSource = @"vanh";
            gCEFBColorByOriginal[matched] = bg;
        }
    }
    CALayer *bgLayer = rich.superlayer;
    NSUInteger bgSteps = 0;
    while (bgLayer && !bg && bgSteps < 24) {
        bgSteps++;
        CGColorRef layerColor = bgLayer.backgroundColor;
        if (layerColor && CGColorGetAlpha(layerColor) > 0.95) {
            UIColor *layerCandidate = [UIColor colorWithCGColor:layerColor];
            if (CEFBColorAcceptable(layerCandidate, ceStyle)) {
                bg = layerCandidate;
                break;
            }
        }
        if (bgLayer == rootView.layer) break;
        bgLayer = bgLayer.superlayer;
    }
    UIView *ancestor = cell;
    while (ancestor && !bg) {
        UIColor *candidate = ancestor.backgroundColor;
        if (candidate && CGColorGetAlpha(candidate.CGColor) > 0.95 &&
            CEFBColorAcceptable(candidate, ceStyle)) bg = candidate;
        ancestor = ancestor.superview;
    }
    if (!bg) {
        if (@available(iOS 13.0, *)) bg = [UIColor systemBackgroundColor];
        else bg = [UIColor whiteColor];
    }
    // 1.0.37: uu tien GRADIENT tai tao tu duong soc nen; khong
    // co thi lui ve mau phang o tren (bg).
    if (!gCEFBProfileByOriginal) gCEFBProfileByOriginal = [[NSMutableDictionary alloc] init];
    NSArray *backdropProfile = gCEFBProfileByOriginal[matched];
    NSString *profileSource = nil;
    if (backdropProfile) {
        profileSource = @"ghim-soc";
    } else {
        backdropProfile = CEFBSampleStripProfile(cell, rich);
        if (backdropProfile) {
            profileSource = @"soc";
            gCEFBProfileByOriginal[matched] = backdropProfile;
        }
    }
    if (!backdropProfile) backdropProfile = @[bg, bg];
    bg = backdropProfile[[backdropProfile count] / 2];
    if (profileSource) bgSource = profileSource;
    CGRect frame = rich.frame;
    // 1.0.33: chieu cao lop phu theo CHU MOI — fit.height la
    // kich thuoc chu GOC (do o vong thu co chu); chu moi dai
    // hon thi cac dong duoi vuot khung va bi cat.
    CGSize needNew = [replacement boundingRectWithSize:CGSizeMake(frame.size.width, CGFLOAT_MAX)
        options:NSStringDrawingUsesLineFragmentOrigin
        attributes:@{NSFontAttributeName: font} context:nil].size;
    frame.size.height = MAX(frame.size.height,
        MAX(ceil(fit.height), ceil(needNew.height)) + 4.0);
    // 1.0.37: container mang ten ClownEditCover (khau go phu
    // tim theo ten, khong doi) = gradient nen + lop chu tren.
    CALayer *container = [CALayer layer];
    container.name = @"ClownEditCover";
    container.frame = frame;
    CAGradientLayer *grad = [CAGradientLayer layer];
    grad.frame = CGRectMake(0, 0, frame.size.width, frame.size.height);
    NSMutableArray *cgColors = [[NSMutableArray alloc] init];
    for (UIColor *c in backdropProfile) {
        if ([c isKindOfClass:[UIColor class]]) [cgColors addObject:(id)c.CGColor];
    }
    if ([cgColors count] == 1) [cgColors addObject:[cgColors firstObject]];
    if ([cgColors count] == 0) [cgColors addObject:(id)bg.CGColor];
    grad.colors = cgColors;
    grad.startPoint = CGPointMake(0.5, 0.0);
    grad.endPoint = CGPointMake(0.5, 1.0);
    [container addSublayer:grad];
    cover.frame = grad.frame;
    [container addSublayer:cover];
    [rich.superlayer addSublayer:container];
    CEWriteLogLine([NSString stringWithFormat:
        @"phu-fb: DA PHU cell %@ — goc dai %lu -> moi dai %lu, co chu ~%.0f, nen=%@(%@), chedo=%@, cao phu=%.0f",
        NSStringFromClass([cell class]),
        (unsigned long)[matched length], (unsigned long)[replacement length],
        (double)font.pointSize, CEFBHexForColor(bg), bgSource,
        ceStyle == UIUserInterfaceStyleDark ? @"toi" :
            (ceStyle == UIUserInterfaceStyleLight ? @"sang" : @"?"),
        (double)frame.size.height]);
}

static void CEFBApplyCoversInWindow(UIWindow *window) {
    if (!window) return;
    NSMutableArray *queue = [[NSMutableArray alloc] init];
    [queue addObject:window];
    NSUInteger seen = 0;
    while ([queue count] > 0 && seen < 500) {
        UIView *v = [queue firstObject];
        [queue removeObjectAtIndex:0];
        seen++;
        if ([v isKindOfClass:[UICollectionView class]]) {
            for (UIView *cell in [(UICollectionView *)v visibleCells]) {
                CEFBApplyCoversToCell(cell);
            }
        }
        for (UIView *sub in [v subviews]) [queue addObject:sub];
    }
}

// Len lich ap lop phu (gom mot lan, chi khi kho co ban sua).
static void CEScheduleFBApply(void) {
    if (!gCEIsFacebook || gCEFBApplyPending) return;
    [gCELock lock];
    BOOL has = [gCEEdits count] > 0;
    [gCELock unlock];
    if (!has) return;
    gCEFBApplyPending = YES;
    [[CEProbeHelper sharedHandler] performSelector:@selector(applyFBCoversDelayed)
                                        withObject:nil
                                        afterDelay:0.7];
}

// Ap mot ban sua trong kho len mot nhan (neu chu dang hien la khoa).
// Tra YES neu da thay. Dung lai dung logic cua hook UILabel.
static BOOL CEApplyStoredEditToLabel(UILabel *label) {
    if (!label) return NO;
    NSString *current = label.text;
    NSString *replacement = nil;
    if (current && [current length] > 0) {
        [gCELock lock];
        replacement = gCEEdits[current];
        [gCELock unlock];
    }
    if (!replacement) return NO;
    CESetApplying(YES);
    NSAttributedString *attributed = label.attributedText;
    if (attributed && [attributed length] > 0) {
        NSDictionary *attributes = [attributed attributesAtIndex:0 effectiveRange:NULL];
        label.attributedText = [[NSAttributedString alloc]
            initWithString:replacement attributes:attributes];
    } else {
        label.text = replacement;
    }
    CESetApplying(NO);
    CEFitBubbleLabelToText(label);
    // 1.0.25: them nhip tre de lan sap xep sau do khong ghi de.
    [[CEProbeHelper sharedHandler] performSelector:@selector(fitLabelDelayed:)
                                        withObject:label afterDelay:0.0];
    [[CEProbeHelper sharedHandler] performSelector:@selector(fitLabelDelayed:)
                                        withObject:label afterDelay:0.2];
    return YES;
}

// Duyet cay view cua cell: chi ap ban sua cho nhan nam TRONG
// MSGMessageBodyView (dung be mat bong bong da chung minh).
static void CEApplyEditsInBodyViews(UIView *view, BOOL inBody, NSUInteger *applied) {
    if (!view) return;
    BOOL nowInBody = inBody ||
        [NSStringFromClass([view class]) isEqualToString:@"MSGMessageBodyView"];
    if (nowInBody && [view isKindOfClass:[UILabel class]]) {
        if (CEApplyStoredEditToLabel((UILabel *)view)) *applied += 1;
    }
    for (UIView *subview in view.subviews) {
        CEApplyEditsInBodyViews(subview, nowInBody, applied);
    }
}

// Go nut noi (1.0.11).
static void CERemoveEditPill(void) {
    if (gCEEditPill) {
        [gCEEditPill removeFromSuperview];
        gCEEditPill = nil;
    }
}

// Gan nut noi "Sua hien thi" (1.0.11): dat o TANG CUA SO chua overlay
// (khong con nam trong cay view cua overlay nhu 1.0.10 — recognizer
// cham dong overlay o do nuot mat cham vao nut). Nut la view con truc
// tiep cua cua so, them sau cung nen ve tren, dung doc lap voi cay
// view cua overlay. Chi ton tai khi overlay dang mo.
static void CEInstallEditPillIfNeeded(UIViewController *overlay) {
    if (!gCEEditEnabled || !overlay || !overlay.view) return;
    if (gCEEditPill && gCEEditPill.superview) return;
    UIWindow *window = overlay.view.window;
    if (!window) {
        NSMutableString *diag = [[NSMutableString alloc] init];
        window = CEPickBadgeWindow(diag);
    }
    if (!window) {
        CEWriteLogLine(@"nut-sua: khong tim thay cua so de dat nut");
        return;
    }
    UIButton *pill = [UIButton buttonWithType:UIButtonTypeCustom];
    pill.tag = 771202;
    pill.backgroundColor = [UIColor systemBlueColor];
    pill.layer.cornerRadius = 23.0;
    pill.layer.shadowColor = [UIColor blackColor].CGColor;
    pill.layer.shadowOpacity = 0.3;
    pill.layer.shadowRadius = 6.0;
    pill.layer.shadowOffset = CGSizeMake(0.0, 2.0);
    [pill setTitle:@"Sửa hiển thị" forState:UIControlStateNormal];
    [pill setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    pill.titleLabel.font = [UIFont boldSystemFontOfSize:16.0];
    [pill addTarget:[CEProbeHelper sharedHandler] action:@selector(editPillTapped)
        forControlEvents:UIControlEventTouchUpInside];
    CGFloat pillWidth = 190.0;
    CGFloat pillHeight = 46.0;
    CGRect bounds = window.bounds;
    CGFloat safeBottom = 0.0;
    if (@available(iOS 11.0, *)) safeBottom = window.safeAreaInsets.bottom;
    pill.frame = CGRectMake((bounds.size.width - pillWidth) / 2.0,
                            bounds.size.height - safeBottom - 14.0 - pillHeight,
                            pillWidth, pillHeight);
    pill.autoresizingMask = UIViewAutoresizingFlexibleTopMargin |
                            UIViewAutoresizingFlexibleLeftMargin |
                            UIViewAutoresizingFlexibleRightMargin;
    [window addSubview:pill];
    gCEEditPill = pill;
    CEWriteLogLine([NSString stringWithFormat:
        @"nut-sua: da hien nut 'Sua hien thi' o tang cua so %@",
        NSStringFromClass([window class])]);
}

@implementation CEProbeHelper

+ (instancetype)sharedHandler {
    static CEProbeHelper *handler = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        handler = [[CEProbeHelper alloc] init];
    });
    return handler;
}

// Dump cau truc menu an giu goc cua Messenger (1.0.7): bang nao,
// dataSource nao, bao nhieu muc/hang, lop o + do dai nhan trong o.
- (void)dumpOverlayNow:(UIViewController *)controller {
    if (!controller || !controller.view || !controller.view.window) {
        CEWriteLogLine(@"do menu: overlay da dong truoc khi dump");
        return;
    }
    NSMutableArray *lines = [[NSMutableArray alloc] init];
    [lines addObject:@"do menu: bat dau dump MSGMessageLongPressOverlay"];
    NSMutableArray *tables = [[NSMutableArray alloc] init];
    CECollectTables(controller.view, 0, tables);
    [lines addObject:[NSString stringWithFormat:@"do menu: tim thay %lu bang",
                      (unsigned long)[tables count]]];
    for (UITableView *table in tables) {
        id dataSource = table.dataSource;
        [lines addObject:[NSString stringWithFormat:@"do menu: bang %@ dataSource=%@",
                          NSStringFromClass([table class]),
                          dataSource ? NSStringFromClass([dataSource class]) : @"(nil)"]];
        @try {
            NSInteger sections = 1;
            if (dataSource && [dataSource respondsToSelector:@selector(numberOfSectionsInTableView:)]) {
                sections = [dataSource numberOfSectionsInTableView:table];
            }
            for (NSInteger section = 0; section < sections && section < 4; section++) {
                NSInteger rows = 0;
                if (dataSource && [dataSource respondsToSelector:@selector(tableView:numberOfRowsInSection:)]) {
                    rows = [dataSource tableView:table numberOfRowsInSection:section];
                }
                [lines addObject:[NSString stringWithFormat:@"do menu: muc %ld co %ld hang",
                                  (long)section, (long)rows]];
            }
        } @catch (NSException *exception) {
            [lines addObject:@"do menu: doc dataSource vang loi"];
        }
        for (UITableViewCell *cell in table.visibleCells) {
            NSMutableString *cellLine = [[NSMutableString alloc] initWithFormat:
                @"do menu: o %@ reuse=%@", NSStringFromClass([cell class]),
                cell.reuseIdentifier ? cell.reuseIdentifier : @"(nil)"];
            if (cell.textLabel) {
                [cellLine appendFormat:@" textLabel dai %lu",
                 (unsigned long)[cell.textLabel.text length]];
            }
            [lines addObject:cellLine];
            NSUInteger labelCount = 0;
            CECountLabelsInView(cell, 0, &labelCount, lines);
        }
    }
    // 1.0.8: dump bo cuc lop cua overlay + menu (tim cho giu tin nhan
    // bi an giu) va di sau vao ban xem truoc trong overlay.
    if ([tables count] > 0) {
        UITableView *firstTable = tables[0];
        CEDumpClassLayout(controller, @"overlay", lines);
        CEDumpClassLayout(firstTable.dataSource, @"menu", lines);
        // Delegate cua bang menu la ai + MSGContextMenu co tu lam
        // didSelect khong (chi ghi log chan doan).
        id menuDelegate = firstTable.delegate;
        [lines addObject:[NSString stringWithFormat:@"do lop: delegate cua bang menu: %@",
                          menuDelegate ? NSStringFromClass([menuDelegate class]) : @"(nil)"]];
        [lines addObject:[NSString stringWithFormat:@"do lop: MSGContextMenu co tu lam didSelect: %d",
                          (firstTable.dataSource &&
                           [firstTable.dataSource respondsToSelector:
                               @selector(tableView:didSelectRowAtIndexPath:)]) ? 1 : 0]];
        // 1.0.10: chi ghi nhan thong tin delegate (doc thuan) — khong
        // con swizzle, khong dump messageRow (cat cung dot vang 1.0.9).
    }
    NSMutableArray *scrolls = [[NSMutableArray alloc] init];
    CECollectScrollViews(controller.view, 0, scrolls);
    for (UIScrollView *scrollView in scrolls) {
        [lines addObject:[NSString stringWithFormat:@"do preview: di sau %@ trong overlay",
                          NSStringFromClass([scrollView class])]];
        NSMutableArray *path = [[NSMutableArray alloc] init];
        NSUInteger nodeCount = 0;
        gCEDeepWalkMarkCandidates = YES;
        CEDeepWalkView(scrollView, 0, path, lines, &nodeCount);
        gCEDeepWalkMarkCandidates = NO;
    }
    CEWriteLogLines(lines);
}

// Do lai mot cell sau 0.6 giay (1.0.8): noi dung LightSpeed da dung
// xong — be mat chu font >= 15 duoc danh dau UNG VIEN BONG BONG.
- (void)delayedRewalkCell:(UIView *)cell {
    if (!cell) return;
    NSString *cellClass = NSStringFromClass([cell class]);
    if (!cellClass) return;
    NSUInteger seen = [gCEDeepWalkLateCounts[cellClass] unsignedLongValue];
    if (seen >= 3) return;
    gCEDeepWalkLateCounts[cellClass] = @(seen + 1);
    if (!cell.window) {
        CEWriteLogLine([NSString stringWithFormat:
            @"do tre: %@ lan %lu — cell da roi cua so, bo qua",
            cellClass, (unsigned long)(seen + 1)]);
        return;
    }
    NSMutableArray *lines = [[NSMutableArray alloc] init];
    [lines addObject:[NSString stringWithFormat:@"do sau cell (tre 0.6s): %@ (lan %lu/3, cao %.0f)",
                      cellClass, (unsigned long)(seen + 1),
                      (double)cell.bounds.size.height]];
    NSMutableArray *path = [[NSMutableArray alloc] init];
    NSUInteger nodeCount = 0;
    gCEDeepWalkMarkCandidates = YES;
    CEDeepWalkView(cell, 0, path, lines, &nodeCount);
    gCEDeepWalkMarkCandidates = NO;
    [lines addObject:[NSString stringWithFormat:@"do sau cell (tre): %@ — tong %lu nut",
                      cellClass, (unsigned long)nodeCount]];
    CEWriteLogLines(lines);
    // 1.0.29: soi duong sau — dump method do + cay khung (tu
    // gioi han so lan trong tung ham).
    if ([cellClass isEqualToString:@"MSGMessageRowCell"]) {
        CEDumpMeasureMethodsOnce();
        CEDumpBubbleFramesOnce(cell);
        // 1.0.36 (duong A): dump ivar cua cell, tim moc model.
        static NSUInteger cellDumpCount = 0;
        if (cellDumpCount < 2) {
            cellDumpCount++;
            CEDumpModelObject(cell, @"rowcell", 0);
            // 1.0.37: dump ca hai moc noi model cua cell.
            id ceHandler = CEIvarValue(cell, "_messageRowWithActionHandler");
            if (ceHandler) CEDumpModelObject(ceHandler, @"cell-handler", 1);
            id ceCached = CEIvarValue(cell, "_cachedObject");
            if (ceCached) CEDumpModelObject(ceCached, @"cell-cached", 1);
        }
    }
}

// Ap kho ban sua len cell sau 0.35s (1.0.9): chay khi cell bong bong
// vao cua so — bo sung cho hook UILabel (neu MDSLabel ghi de setText
// thi hook UILabel khong bat duoc, nhip nay van ap duoc).
- (void)walkFacebookLayers:(UIView *)cell {
    if (!cell || !cell.window) return;
    NSString *cellClass = NSStringFromClass([cell class]);
    static NSMutableDictionary *layerWalkCounts = nil;
    if (!layerWalkCounts) layerWalkCounts = [[NSMutableDictionary alloc] init];
    __block NSUInteger seen = 0;
    @synchronized (layerWalkCounts) {
        seen = [layerWalkCounts[cellClass] unsignedLongValue];
        if (seen >= 2) return;
        layerWalkCounts[cellClass] = @(seen + 1);
    }
    UIView *rootView = CEFindRootViewInCell(cell);
    if (!rootView) {
        CEWriteLogLine([NSString stringWithFormat:
            @"do-layer: cell %@ — khong tim thay CKComponentRootView", cellClass]);
        return;
    }
    NSMutableArray *lines = [[NSMutableArray alloc] init];
    NSUInteger nodes = 0, texts = 0;
    CEWalkLayerTree(rootView.layer, 0, lines, &nodes, &texts);
    CEWriteLogLine([NSString stringWithFormat:
        @"do-layer: cell %@ (lan %lu/2) — root view %lu layer, %lu layer co chuoi",
        cellClass, (unsigned long)(seen + 1),
        (unsigned long)nodes, (unsigned long)texts]);
    CEWriteLogLines(lines);
    // 1.0.20: do sau FBRichTextLayer (lop ve chu that cua Facebook,
    // tim thay o 1.0.19) — mot lan moi phien: mo cau truc ivar va
    // do thi du lieu tu chinh layer do de tim noi giu chu.
    static BOOL richTextDumped = NO;
    if (!richTextDumped) {
        CALayer *richLayer = nil;
        NSMutableArray *queue = [NSMutableArray arrayWithObject:rootView.layer];
        while ([queue count] > 0 && !richLayer) {
            CALayer *current = [queue firstObject];
            [queue removeObjectAtIndex:0];
            if ([NSStringFromClass([current class]) isEqualToString:@"FBRichTextLayer"]) {
                richLayer = current;
                break;
            }
            for (CALayer *sub in [current sublayers]) [queue addObject:sub];
        }
        if (richLayer) {
            richTextDumped = YES;
            NSMutableArray *lean = [[NSMutableArray alloc] init];
            CEFBLeanLayout(richLayer, @"FBRichTextLayer", lean);
            CEWriteLogLines(lean);
            NSMutableArray *graphLines = [[NSMutableArray alloc] init];
            NSMutableSet *visited = [[NSMutableSet alloc] init];
            NSUInteger gNodes = 0, gStrings = 0;
            CEWalkObjectGraph(richLayer, 0, graphLines, &gNodes, visited, &gStrings);
            CEWriteLogLine([NSString stringWithFormat:
                @"do-richtext: do thi tu FBRichTextLayer — %lu nut, %lu chuoi",
                (unsigned long)gNodes, (unsigned long)gStrings]);
            CEWriteLogLines(graphLines);
        }
    }
}

- (void)dumpSelectionVC:(UIViewController *)controller {
    if (!controller) return;
    NSMutableArray *lines = [[NSMutableArray alloc] init];
    [lines addObject:[NSString stringWithFormat:
        @"do-selection: bat dau mo cau truc %@",
        NSStringFromClass([controller class])]];
    // Chi doc ivar cua CHINH controller (va cac lop cha toi
    // UIViewController): ten bien, kieu, class cua gia tri, va DO
    // DAI neu gia tri la chuoi. Khong de quy, khong dung KVC.
    Class cls = [controller class];
    NSUInteger total = 0;
    while (cls && cls != [UIViewController class] && total < 140) {
        unsigned int count = 0;
        Ivar *ivars = class_copyIvarList(cls, &count);
        for (unsigned int i = 0; i < count && total < 140; i++) {
            const char *name = ivar_getName(ivars[i]);
            const char *type = ivar_getTypeEncoding(ivars[i]);
            NSString *note = @"";
            if (type && type[0] == '@') {
                id value = nil;
                @try { value = object_getIvar(controller, ivars[i]); }
                @catch (NSException *e) { value = nil; }
                if ([value isKindOfClass:[NSString class]]) {
                    note = [NSString stringWithFormat:@" -> chu dai %lu",
                        (unsigned long)[(NSString *)value length]];
                } else if ([value isKindOfClass:[NSAttributedString class]]) {
                    note = [NSString stringWithFormat:@" -> chu-phong dai %lu",
                        (unsigned long)[(NSAttributedString *)value length]];
                } else if (value) {
                    note = [NSString stringWithFormat:@" -> %@",
                        NSStringFromClass([value class])];
                } else {
                    note = @" -> (nil)";
                }
            }
            [lines addObject:[NSString stringWithFormat:@"  %@.%s : %s%@",
                NSStringFromClass(cls), name ? name : "?", type ? type : "?", note]];
            total++;
        }
        if (ivars) free(ivars);
        cls = class_getSuperclass(cls);
    }
    // View con truc tiep cua man hinh chon chu + so FBRichTextLayer
    // trong cay layer cua no (gom co retain truoc khi dem — an
    // toan nhu ban 1.0.20).
    UIView *root = controller.view;
    if (root) {
        NSMutableArray *subNames = [[NSMutableArray alloc] init];
        for (UIView *sub in [root subviews]) {
            [subNames addObject:NSStringFromClass([sub class])];
        }
        [lines addObject:[NSString stringWithFormat:
            @"do-selection: view con truc tiep (%lu): %@",
            (unsigned long)[subNames count],
            [subNames componentsJoinedByString:@", "]]];
        NSMutableArray *flat = [[NSMutableArray alloc] init];
        if (root.layer) [flat addObject:root.layer];
        NSUInteger head = 0, richCount = 0;
        while (head < [flat count] && [flat count] < 200) {
            CALayer *current = flat[head]; head++;
            if ([NSStringFromClass([current class]) isEqualToString:@"FBRichTextLayer"]) richCount++;
            for (CALayer *sub in [current sublayers]) {
                [flat addObject:sub];
                if ([flat count] >= 200) break;
            }
        }
        [lines addObject:[NSString stringWithFormat:
            @"do-selection: cay layer cua man hinh chon chu co %lu FBRichTextLayer",
            (unsigned long)richCount]];
    }
    CEWriteLogLines(lines);
}

- (void)verifyFitDelayed:(UILabel *)label {
    if (!label) return;
    UIView *body = label.superview;
    while (body && ![NSStringFromClass([body class]) isEqualToString:@"MSGMessageBodyView"]) {
        body = body.superview;
    }
    CEWriteLogLine([NSString stringWithFormat:
        @"soi-sau: sau 1.5s — chu dai %lu, soDong=%ld, khung nhan {%.0f,%.0f}, khung body {%.0f,%.0f}",
        (unsigned long)[label.text length], (long)label.numberOfLines,
        (double)label.frame.size.width, (double)label.frame.size.height,
        (double)(body ? body.frame.size.width : -1),
        (double)(body ? body.frame.size.height : -1)]);
    // 1.0.33: soi khau VE — khung chu thuc te nhan se ve, che
    // do cat dong, chuoi khung/co-clip cua cac view cha, va
    // MDSLabel co ghi de hai ham ve cua UILabel khong.
    CGRect tr = [label textRectForBounds:label.bounds limitedToNumberOfLines:0];
    NSMutableString *chain = [NSMutableString string];
    UIView *walk = label.superview;
    NSUInteger chainSteps = 0;
    while (walk && chainSteps < 7) {
        chainSteps++;
        [chain appendFormat:@"%@ %.0fx%.0f%@; ",
            NSStringFromClass([walk class]),
            (double)walk.frame.size.width, (double)walk.frame.size.height,
            walk.clipsToBounds ? @" CLIP" : @""];
        if ([walk isKindOfClass:[UICollectionViewCell class]] ||
            [walk isKindOfClass:[UITableViewCell class]]) break;
        walk = walk.superview;
    }
    CEWriteLogLine([NSString stringWithFormat:
        @"soi-ve: khung ve chu {%.0f,%.0f} / khung nhan {%.0f,%.0f}, lineBreak=%ld | %@",
        (double)tr.size.width, (double)tr.size.height,
        (double)label.frame.size.width, (double)label.frame.size.height,
        (long)label.lineBreakMode, chain]);
    static BOOL overrideDumped = NO;
    if (!overrideDumped) {
        overrideDumped = YES;
        Method mDrawSub = class_getInstanceMethod([label class], @selector(drawTextInRect:));
        Method mDrawBase = class_getInstanceMethod([UILabel class], @selector(drawTextInRect:));
        Method mRectSub = class_getInstanceMethod([label class], @selector(textRectForBounds:limitedToNumberOfLines:));
        Method mRectBase = class_getInstanceMethod([UILabel class], @selector(textRectForBounds:limitedToNumberOfLines:));
        CEWriteLogLine([NSString stringWithFormat:
            @"soi-ve: %@ ghi de drawTextInRect=%d textRect=%d",
            NSStringFromClass([label class]),
            (mDrawSub && mDrawBase && method_getImplementation(mDrawSub) != method_getImplementation(mDrawBase)) ? 1 : 0,
            (mRectSub && mRectBase && method_getImplementation(mRectSub) != method_getImplementation(mRectBase)) ? 1 : 0]);
    }
}

- (void)dumpMessageRow:(id)row {
    // 1.0.36: dump model cua overlay — toi da 3 doi tuong khac
    // nhau moi phien.
    static NSUInteger dumpCount = 0;
    static __weak id lastDumped = nil;
    if (!row || dumpCount >= 3 || row == lastDumped) return;
    dumpCount++;
    lastDumped = row;
    CEDumpModelObject(row, @"overlay-row", 0);
    // 1.0.37: doc thu hai property then chot qua KVC va dump
    // doi tuong ben duoi chung.
    for (NSString *key in @[@"messageBody", @"message"]) {
        @try {
            id value = [row valueForKey:key];
            if ([value isKindOfClass:[NSString class]]) {
                CEWriteLogLine([NSString stringWithFormat:
                    @"model-kvc: %@ = chuoi dai %lu", key,
                    (unsigned long)[(NSString *)value length]]);
            } else if ([value isKindOfClass:[NSAttributedString class]]) {
                CEWriteLogLine([NSString stringWithFormat:
                    @"model-kvc: %@ = chuoi dinh dang dai %lu", key,
                    (unsigned long)[(NSAttributedString *)value length]]);
            } else if (value) {
                CEWriteLogLine([NSString stringWithFormat:
                    @"model-kvc: %@ = lop %@", key, NSStringFromClass([value class])]);
                CEDumpModelObject(value, [@"kvc-" stringByAppendingString:key], 1);
            } else {
                CEWriteLogLine([NSString stringWithFormat:
                    @"model-kvc: %@ = nil", key]);
            }
        } @catch (NSException *exception) {
            CEWriteLogLine([NSString stringWithFormat:
                @"model-kvc: %@ = <loi %@>", key, [exception name]]);
        }
    }
}

- (void)fitLabelDelayed:(UILabel *)label {
    // 1.0.25: co gian TRE sau layout — chi ap khi nhan van dang
    // giu chu sua (cell co the da tai su dung cho tin khac).
    if (!label || !gCEEditEnabled) return;
    if (!CEIsReplacementText(label.text)) return;
    CEFitBubbleLabelToText(label);
}

- (void)applyFBCoversDelayed {
    gCEFBApplyPending = NO;
    if (!gCEIsFacebook) return;
    CEFBApplyCoversInWindow(CEKeyWindow());
}

- (void)fbEditPillTapped {
    NSDictionary *attrs = nil;
    NSString *plain = CEFBSelectionText(gCEFBSelectionVC, &attrs);
    if (!plain || [plain length] == 0) {
        CEWriteLogLine(@"nut-sua-fb: khong doc duoc chu tu man hinh chon chu");
        return;
    }
    if (attrs) gCEFBCoverAttrs = attrs;
    NSString *current = nil;
    [gCELock lock];
    current = gCEEdits[plain];
    [gCELock unlock];
    BOOL isEdited = current != nil;
    if (!current) current = plain;
    CEEditorViewController *editor = [[CEEditorViewController alloc]
        initWithLabel:nil originalText:plain currentText:current isEdited:isEdited];
    CEFBRemoveEditPill();
    CEWriteLogLine([NSString stringWithFormat:
        @"nut-sua-fb: mo bang sua, chu goc dai %lu, da sua=%d",
        (unsigned long)[plain length], isEdited ? 1 : 0]);
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.35 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        UIWindow *window = CEKeyWindow();
        UIViewController *presenter = window ? window.rootViewController : nil;
        while (presenter && presenter.presentedViewController) {
            presenter = presenter.presentedViewController;
        }
        if (presenter) {
            [presenter presentViewController:editor animated:YES completion:nil];
        } else {
            CEWriteLogLine(@"nut-sua-fb: khong tim thay presenter de mo bang sua");
        }
    });
}

- (void)walkFacebookRootView:(UIView *)rootView {
    if (!rootView) return;
    // 1.0.14: ghi dong bat dau TRUOC moi cong thoat — het hop den.
    CEWriteLogLine([NSString stringWithFormat:@"do-fb: bat dau do goc %@ (cua so: %@)",
                    NSStringFromClass([rootView class]),
                    rootView.window ? NSStringFromClass([rootView.window class])
                                    : @"chua co"]);
    if (!rootView.window) return;
    @try {
        // Ung vien chua component: chinh goc (cell), contentView cua
        // cell, roi cac CKComponentHostingView con (1.0.14).
        NSMutableArray *hosts = [[NSMutableArray alloc] init];
        [hosts addObject:rootView];
        if ([rootView isKindOfClass:[UICollectionViewCell class]]) {
            UIView *cv = [(UICollectionViewCell *)rootView contentView];
            if (cv) [hosts addObject:cv];
        } else if ([rootView isKindOfClass:[UITableViewCell class]]) {
            UIView *cv = [(UITableViewCell *)rootView contentView];
            if (cv) [hosts addObject:cv];
        }
        NSMutableArray *hosting = [[NSMutableArray alloc] init];
        CEFindHostingViews(rootView, 0, hosting);
        [hosts addObjectsFromArray:hosting];

        static NSMutableSet *dumpedHostClasses = nil;
        if (!dumpedHostClasses) dumpedHostClasses = [[NSMutableSet alloc] init];
        NSUInteger walked = 0;
        for (UIView *host in hosts) {
            NSString *hostClass = NSStringFromClass([host class]);
            if (![dumpedHostClasses containsObject:hostClass]) {
                [dumpedHostClasses addObject:hostClass];
                NSMutableArray *layoutLines = [[NSMutableArray alloc] init];
                CEFBLeanLayout(host, hostClass, layoutLines);
                CEWriteLogLines(layoutLines);
            }
            id root = CEHostingRootComponent(host);
            if (!root) continue;
            NSMutableArray *lines = [[NSMutableArray alloc] init];
            NSUInteger nodes = 0;
            NSMutableSet *visited = [[NSMutableSet alloc] init];
            CEWalkComponentTree(root, 0, lines, &nodes, visited);
            CEWriteLogLine([NSString stringWithFormat:
                @"do-fb: cay component tu %@, goc %@ — %lu nut",
                hostClass, NSStringFromClass([root class]), (unsigned long)nodes]);
            CEWriteLogLines(lines);
            walked++;
            if (walked >= 3) break;
        }
        CEWriteLogLine([NSString stringWithFormat:@"do-fb: goc %@ — do duoc %lu cay component",
                        NSStringFromClass([rootView class]), (unsigned long)walked]);
        // 1.0.17: do DO THI DU LIEU (mot lan moi loai goc): component
        // goc cua hosting view va khoi du lieu cua cell.
        static BOOL graphedRootComponent = NO;
        static BOOL graphedItem = NO;
        for (UIView *host in hosts) {
            if (!graphedRootComponent &&
                [NSStringFromClass([host class]) isEqualToString:@"CKComponentHostingView"]) {
                id root = CEHostingRootComponent(host);
                if (root) {
                    graphedRootComponent = YES;
                    NSMutableArray *gl = [[NSMutableArray alloc] init];
                    NSUInteger gn = 0, gs = 0;
                    NSMutableSet *gv = [[NSMutableSet alloc] init];
                    CEWalkObjectGraph(root, 0, gl, &gn, gv, &gs);
                    CEWriteLogLine([NSString stringWithFormat:
                        @"do-do-thi: goc component %@ — %lu nut, %lu chuoi",
                        NSStringFromClass([root class]),
                        (unsigned long)gn, (unsigned long)gs]);
                    CEWriteLogLines(gl);
                }
            }
            if (!graphedItem &&
                ([host isKindOfClass:[UICollectionViewCell class]] ||
                 [host isKindOfClass:[UITableViewCell class]])) {
                id item = nil;
                @try { item = [host valueForKey:@"associatedObject"]; } @catch (NSException *e) { item = nil; }
                if (item) {
                    graphedItem = YES;
                    NSMutableArray *gl = [[NSMutableArray alloc] init];
                    NSUInteger gn = 0, gs = 0;
                    NSMutableSet *gv = [[NSMutableSet alloc] init];
                    CEWalkObjectGraph(item, 0, gl, &gn, gv, &gs);
                    CEWriteLogLine([NSString stringWithFormat:
                        @"do-do-thi: goc item %@ — %lu nut, %lu chuoi",
                        NSStringFromClass([item class]),
                        (unsigned long)gn, (unsigned long)gs]);
                    CEWriteLogLines(gl);
                }
            }
        }
        // 1.0.16: dump chuyen sau (mot lan moi lop) cac doi tuong
        // khoa tim thay trong ivar cua cac host: cay component, bo
        // sinh component, khoi du lieu cua cell va model goc binh luan.
        static NSMutableSet *dumpedSpecialClasses = nil;
        if (!dumpedSpecialClasses) dumpedSpecialClasses = [[NSMutableSet alloc] init];
        NSArray *specialNames = @[@"CKComponentTree", @"CKComponentGenerator",
                                  @"CKCollectionComponentDataSourceItem",
                                  @"FBCommentStreamRootComponentModel"];
        for (UIView *host in hosts) {
            Class hcls = [host class];
            while (hcls && hcls != [NSObject class]) {
                unsigned int count = 0;
                Ivar *ivars = class_copyIvarList(hcls, &count);
                for (unsigned int i = 0; i < count; i++) {
                    const char *enc = ivar_getTypeEncoding(ivars[i]);
                    if (!enc || enc[0] != '@') continue;
                    id value = nil;
                    @try { value = object_getIvar(host, ivars[i]); } @catch (NSException *e) { value = nil; }
                    if (!value) continue;
                    NSString *vc = NSStringFromClass([value class]);
                    if ([specialNames containsObject:vc] &&
                        ![dumpedSpecialClasses containsObject:vc]) {
                        [dumpedSpecialClasses addObject:vc];
                        NSMutableArray *ll = [[NSMutableArray alloc] init];
                        CEFBLeanLayout(value, vc, ll);
                        CEWriteLogLines(ll);
                        // 1.0.17: model goc binh luan -> do do thi du
                        // lieu tu no (mot lan duy nhat).
                        static BOOL graphedModel = NO;
                        if (!graphedModel &&
                            [vc isEqualToString:@"FBCommentStreamRootComponentModel"]) {
                            graphedModel = YES;
                            NSMutableArray *gl = [[NSMutableArray alloc] init];
                            NSUInteger gn = 0, gs = 0;
                            NSMutableSet *gv = [[NSMutableSet alloc] init];
                            CEWalkObjectGraph(value, 0, gl, &gn, gv, &gs);
                            CEWriteLogLine([NSString stringWithFormat:
                                @"do-do-thi: goc model %@ — %lu nut, %lu chuoi",
                                vc, (unsigned long)gn, (unsigned long)gs]);
                            CEWriteLogLines(gl);
                        }
                    }
                }
                if (ivars) free(ivars);
                hcls = class_getSuperclass(hcls);
            }
        }
    } @catch (NSException *exception) {
        CEWriteLogLine(@"do-fb: loi khi do cay component");
    }
}

- (void)applyEditsDelayed:(UIView *)cell {
    if (!cell || !cell.window || !gCEEditEnabled) return;
    [gCELock lock];
    BOOL hasEdits = [gCEEdits count] > 0;
    [gCELock unlock];
    if (!hasEdits) return;
    NSUInteger applied = 0;
    CEApplyEditsInBodyViews(cell, NO, &applied);
    if (applied > 0) {
        static NSUInteger applyLogCount = 0;
        if (applyLogCount < 10) {
            applyLogCount += 1;
            CEWriteLogLine([NSString stringWithFormat:
                @"ap-sua: da ap ban sua vao %lu nhan trong cell %@",
                (unsigned long)applied, NSStringFromClass([cell class])]);
        }
    }
}

// Cham nut noi "Sua hien thi" (1.0.10): doc nhan bong bong tu overlay,
// dung bang sua, bo nut, cho overlay dong xong (0.35s) roi trinh bay
// bang sua tu controller tren cung cua cua so chinh.
- (void)editPillTapped {
    UIViewController *overlay = gCECurrentOverlay;
    if (!overlay) {
        CEWriteLogLine(@"nut-sua: cham nut nhung khong con overlay");
        return;
    }
    id contentView = CEIvarValue(overlay, "_messageContentView");
    id rowCell = CEIvarValue(overlay, "_messageRowCell");
    UILabel *label = nil;
    if ([contentView isKindOfClass:[UIView class]]) {
        label = CEFindBubbleLabel((UIView *)contentView);
    }
    if (!label && [rowCell isKindOfClass:[UIView class]]) {
        label = CEFindBubbleLabel((UIView *)rowCell);
    }
    if (!label) {
        CEWriteLogLine(@"nut-sua: khong tim thay nhan bong bong trong overlay");
        return;
    }
    CEWriteLogLine([NSString stringWithFormat:
        @"nut-sua: tim thay nhan bong bong %@ dai %lu trong overlay",
        NSStringFromClass([label class]), (unsigned long)[label.text length]]);
    CEEditorViewController *editor = CEBuildEditorForBubbleLabel(label, @"nut noi");
    if (!editor) return;
    CERemoveEditPill();
    CEWriteLogLine(@"nut-sua: cho overlay dong roi mo bang sua");
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.35 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        UIWindow *window = CEKeyWindow();
        UIViewController *presenter = window ? window.rootViewController : nil;
        while (presenter && presenter.presentedViewController) {
            presenter = presenter.presentedViewController;
        }
        if (presenter) {
            [presenter presentViewController:editor animated:YES completion:nil];
        } else {
            CEWriteLogLine(@"nut-sua: khong tim thay presenter de mo bang sua");
        }
    });
}

@end

// ---------------------------------------------------------------------------
// Gan cu chi an giu vao moi UILabel trong mot cay view (dung cho cell vua
// vao cua so). Ham de quy THUONG (khong block tu tham chieu — bai hoc
// LiquidGlassBar), gioi han sau 12 tang / 200 nut. CHI goi o luong chinh
// tu hook didMoveToWindow cua cell, MOT lan moi nhan (co co associated).
// Day la cho DUY NHAT trong 1.0.3 duoc gan gesture — hai hook UILabel
// khong con lam viec nay tren duong nong nua.
// ---------------------------------------------------------------------------
static void CEAttachGesturesInView(UIView *view, NSInteger depth, NSUInteger *nodeCount) {
    if (!view || depth > 12 || *nodeCount >= 200) return;
    *nodeCount += 1;
    if ([view isKindOfClass:[UILabel class]]) {
        UILabel *label = (UILabel *)view;
        if (!objc_getAssociatedObject(label, &CEAssocGestureKey)) {
            UILongPressGestureRecognizer *press =
                [[UILongPressGestureRecognizer alloc]
                    initWithTarget:[CEEditGestureHandler sharedHandler]
                            action:@selector(handleLongPress:)];
            press.minimumPressDuration = 0.55;
            press.cancelsTouchesInView = NO;
            [label addGestureRecognizer:press];
            label.userInteractionEnabled = YES;
            objc_setAssociatedObject(label, &CEAssocGestureKey, @YES,
                                     OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            gCEGestureAttachCount += 1;
            if (gCEGestureAttachCount == 1 || gCEGestureAttachCount == 10 ||
                gCEGestureAttachCount == 50) {
                CEWriteLogLine([NSString stringWithFormat:
                    @"edit: da gan cu chi an giu vao %lu nhan chu (Messenger)",
                    (unsigned long)gCEGestureAttachCount]);
            }
        }
    }
    if (depth >= 12) return;
    for (UIView *subview in view.subviews) {
        if (*nodeCount >= 200) break;
        CEAttachGesturesInView(subview, depth + 1, nodeCount);
    }
}

// ---------------------------------------------------------------------------
// Kho ban sua Messenger (1.0.5): NSDictionary chu goc -> chu moi luu trong
// file Documents cua chinh app (ClownEditEdits.plist) — kenh ghi/doc tu
// trong app da chung minh chay (file log Documents OK o 1.0.4). Doc file
// truoc; khong co file moi doc CFPreferences (nhap lai ban cu neu con).
// Ghi ca hai noi (file chinh + CFPreferences lam guong) cho tuong thich.
// ---------------------------------------------------------------------------
static NSString *CEEditsFilePath(void) {
    NSString *docsDir = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory,
                                                             NSUserDomainMask, YES) firstObject];
    return docsDir ? [docsDir stringByAppendingPathComponent:@"ClownEditEdits.plist"] : nil;
}

static void CEReloadEdits(void) {
    CEEnsureState();
    NSDictionary *stored = nil;
    NSString *path = CEEditsFilePath();
    if (path) stored = [NSDictionary dictionaryWithContentsOfFile:path];
    if (!stored) {
        CFPropertyListRef value = CFPreferencesCopyAppValue((__bridge CFStringRef)CEEditsKeyMessenger,
                                                              (__bridge CFStringRef)CEDomain);
        if (value) {
            if (CFGetTypeID(value) == CFDictionaryGetTypeID()) {
                stored = [(__bridge NSDictionary *)value copy];
            }
            CFRelease(value);
        }
    }
    [gCELock lock];
    [gCEEdits removeAllObjects];
    if (stored) {
        for (id key in stored) {
            id val = stored[key];
            if ([key isKindOfClass:[NSString class]] && [val isKindOfClass:[NSString class]]) {
                gCEEdits[key] = val;
            }
        }
    }
    [gCELock unlock];
}

static void CEPersistEdits(void) {
    CEEnsureState();
    NSDictionary *snapshot = nil;
    [gCELock lock];
    snapshot = [gCEEdits copy];
    [gCELock unlock];
    NSString *editsPath = CEEditsFilePath();
    if (editsPath && snapshot) [snapshot writeToFile:editsPath atomically:YES];
    CFPreferencesSetAppValue((__bridge CFStringRef)CEEditsKeyMessenger,
                             (__bridge CFPropertyListRef)snapshot,
                             (__bridge CFStringRef)CEDomain);
    CFPreferencesAppSynchronize((__bridge CFStringRef)CEDomain);
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(),
                                         (__bridge CFStringRef)CEEditsNotification,
                                         NULL, NULL, true);
}

// Co tai vao: khi dang ap chu da sua vao label thi hook phai cho qua
// nguyen ven (tranh de quy vo han). Giu theo tung luong chay.
static BOOL CEIsApplying(void) {
    return [[NSThread currentThread].threadDictionary[@"CEApplying"] boolValue];
}

static void CESetApplying(BOOL applying) {
    [NSThread currentThread].threadDictionary[@"CEApplying"] = @(applying);
}

// ---------------------------------------------------------------------------
// Callback Darwin: nhan lenh quet / lenh nap lai ban sua
// ---------------------------------------------------------------------------
static void CEScanNotificationCallback(CFNotificationCenterRef center, void *observer,
                                       CFStringRef name, const void *object,
                                       CFDictionaryRef userInfo) {
    if (!gCEEnabled) {
        CEWriteLogLine(@"nhan lenh quet nhung module dang tat theo cong tac — bo qua");
        return;
    }
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_BACKGROUND, 0), ^{
        CEProbeScanClasses();
    });
}

static void CEEditsNotificationCallback(CFNotificationCenterRef center, void *observer,
                                        CFStringRef name, const void *object,
                                        CFDictionaryRef userInfo) {
    if (gCEIsMessenger) CEReloadEdits();
}

static void CEClearEditsNotificationCallback(CFNotificationCenterRef center, void *observer,
                                             CFStringRef name, const void *object,
                                             CFDictionaryRef userInfo) {
    if (!gCEIsMessenger) return;
    CEEnsureState();
    [gCELock lock];
    [gCEEdits removeAllObjects];
    [gCELock unlock];
    NSString *path = CEEditsFilePath();
    if (path) [[NSFileManager defaultManager] removeItemAtPath:path error:nil];
    CFPreferencesSetAppValue((__bridge CFStringRef)CEEditsKeyMessenger, NULL,
                             (__bridge CFStringRef)CEDomain);
    CFPreferencesAppSynchronize((__bridge CFStringRef)CEDomain);
    CEWriteLogLine(@"edit: da xoa moi ban sua theo lenh tu Cai dat (kho file trong app da don)");
    CEWriteHeartbeat(@"da xoa moi ban sua");
}

// ---------------------------------------------------------------------------
// Bo xu ly cu chi an giu (Messenger): an giu 0.55s len nhan chu trong
// cell -> mo bang sua cho nhan do.
// ---------------------------------------------------------------------------
@implementation CEEditGestureHandler

+ (instancetype)sharedHandler {
    static CEEditGestureHandler *handler = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        handler = [[CEEditGestureHandler alloc] init];
    });
    return handler;
}

- (void)handleLongPress:(UILongPressGestureRecognizer *)recognizer {
    // Chan doan 1.0.7: ghi moi lan handler duoc goi (10 lan dau + moi
    // lan Began): state, lop nhan, do dai chu, lop cell chua nhan.
    UILabel *diagLabel = [recognizer.view isKindOfClass:[UILabel class]]
        ? (UILabel *)recognizer.view : nil;
    gCEGestureFireCount += 1;
    if (gCEGestureFireCount <= 10 || recognizer.state == UIGestureRecognizerStateBegan) {
        NSString *cellClass = @"(khong trong cell)";
        UIView *ancestor = recognizer.view;
        for (int level = 0; ancestor && level < 16; level++) {
            if ([ancestor isKindOfClass:[UITableViewCell class]] ||
                [ancestor isKindOfClass:[UICollectionViewCell class]]) {
                cellClass = NSStringFromClass([ancestor class]);
                break;
            }
            ancestor = ancestor.superview;
        }
        CEWriteLogLine([NSString stringWithFormat:
            @"edit-do: cu chi goi lan %lu, state=%ld, nhan=%@ dai %lu, cell=%@",
            (unsigned long)gCEGestureFireCount, (long)recognizer.state,
            diagLabel ? NSStringFromClass([diagLabel class]) : @"(khong phai UILabel)",
            (unsigned long)(diagLabel ? [diagLabel.text length] : 0), cellClass]);
    }
    if (recognizer.state != UIGestureRecognizerStateBegan) return;
    UIView *view = recognizer.view;
    if (![view isKindOfClass:[UILabel class]]) return;
    UILabel *label = (UILabel *)view;
    UIWindow *window = label.window;
    if (!window) {
        CEWriteLogLine(@"edit-do: handler dung — nhan khong con cua so");
        return;
    }

    // Tim view controller tren cung de trinh bay bang sua.
    UIViewController *presenter = window.rootViewController;
    while (presenter.presentedViewController) {
        presenter = presenter.presentedViewController;
    }
    if (!presenter) {
        CEWriteLogLine(@"edit: khong tim thay presenter de mo bang sua");
        return;
    }

    // Mo bang sua bang ham dung chung voi duong menu (1.0.9).
    CEOpenEditorForBubbleLabel(label, presenter, @"cu chi");
}

@end

// ---------------------------------------------------------------------------
// Bang sua (giong ZUS Anonymous): icon thuong hieu, muc Ban goc chi doc,
// o nhap dung san chu dang hien, 3 nut Luu / Khoi phuc goc / Huy.
// ---------------------------------------------------------------------------
@interface CEEditorViewController ()
@property (nonatomic, strong) UITextView *editTextView;
@property (nonatomic, copy) NSString *initialText;
@end

@implementation CEEditorViewController

- (instancetype)initWithLabel:(UILabel *)label
                 originalText:(NSString *)originalText
                  currentText:(NSString *)currentText
                     isEdited:(BOOL)isEdited {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _targetLabel = label;
        _originalText = [originalText copy];
        _initialText = [currentText copy];
        _isEdited = isEdited;
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor systemBackgroundColor];

    UIImageView *iconView = [[UIImageView alloc] initWithImage:CEBrandImage()];
    iconView.contentMode = UIViewContentModeScaleAspectFit;
    iconView.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:iconView];

    UILabel *titleLabel = [[UILabel alloc] init];
    titleLabel.text = @"Sửa nội dung hiển thị";
    titleLabel.font = [UIFont boldSystemFontOfSize:19.0];
    titleLabel.textColor = [UIColor labelColor];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:titleLabel];

    UILabel *noteLabel = [[UILabel alloc] init];
    noteLabel.text = @"Chỉ đổi trên máy mình — người kia vẫn thấy tin gốc.";
    noteLabel.font = [UIFont systemFontOfSize:13.0];
    noteLabel.textColor = [UIColor secondaryLabelColor];
    noteLabel.textAlignment = NSTextAlignmentCenter;
    noteLabel.numberOfLines = 0;
    noteLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:noteLabel];

    UILabel *originalTitle = [[UILabel alloc] init];
    originalTitle.text = @"Bản gốc";
    originalTitle.font = [UIFont boldSystemFontOfSize:13.0];
    originalTitle.textColor = [UIColor secondaryLabelColor];
    originalTitle.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:originalTitle];

    UILabel *originalLabel = [[UILabel alloc] init];
    originalLabel.text = self.originalText;
    originalLabel.font = [UIFont systemFontOfSize:15.0];
    originalLabel.textColor = [UIColor labelColor];
    originalLabel.numberOfLines = 0;
    originalLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:originalLabel];

    UILabel *editTitle = [[UILabel alloc] init];
    editTitle.text = @"Nội dung hiển thị";
    editTitle.font = [UIFont boldSystemFontOfSize:13.0];
    editTitle.textColor = [UIColor secondaryLabelColor];
    editTitle.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:editTitle];

    self.editTextView = [[UITextView alloc] init];
    self.editTextView.text = self.initialText;
    self.editTextView.font = [UIFont systemFontOfSize:16.0];
    self.editTextView.textColor = [UIColor labelColor];
    self.editTextView.backgroundColor = [UIColor secondarySystemBackgroundColor];
    self.editTextView.layer.cornerRadius = 8.0;
    self.editTextView.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:self.editTextView];

    UIButton *saveButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [saveButton setTitle:@"Lưu" forState:UIControlStateNormal];
    saveButton.titleLabel.font = [UIFont boldSystemFontOfSize:17.0];
    [saveButton addTarget:self action:@selector(saveTapped) forControlEvents:UIControlEventTouchUpInside];
    saveButton.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:saveButton];

    UIButton *restoreButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [restoreButton setTitle:@"Khôi phục gốc" forState:UIControlStateNormal];
    restoreButton.titleLabel.font = [UIFont systemFontOfSize:16.0];
    [restoreButton setTitleColor:[UIColor systemRedColor] forState:UIControlStateNormal];
    [restoreButton addTarget:self action:@selector(restoreTapped) forControlEvents:UIControlEventTouchUpInside];
    restoreButton.translatesAutoresizingMaskIntoConstraints = NO;
    restoreButton.hidden = !self.isEdited;
    [self.view addSubview:restoreButton];

    UIButton *cancelButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [cancelButton setTitle:@"Huỷ" forState:UIControlStateNormal];
    cancelButton.titleLabel.font = [UIFont systemFontOfSize:16.0];
    [cancelButton addTarget:self action:@selector(cancelTapped) forControlEvents:UIControlEventTouchUpInside];
    cancelButton.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:cancelButton];

    // Tat ca view da vao cay giao dien xong MOI kich hoat rang buoc.
    UILayoutGuide *safe = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [iconView.topAnchor constraintEqualToAnchor:safe.topAnchor constant:54.0],
        [iconView.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [iconView.widthAnchor constraintEqualToConstant:64.0],
        [iconView.heightAnchor constraintEqualToConstant:64.0],

        [titleLabel.topAnchor constraintEqualToAnchor:iconView.bottomAnchor constant:10.0],
        [titleLabel.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:20.0],
        [titleLabel.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-20.0],

        [noteLabel.topAnchor constraintEqualToAnchor:titleLabel.bottomAnchor constant:4.0],
        [noteLabel.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:20.0],
        [noteLabel.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-20.0],

        [originalTitle.topAnchor constraintEqualToAnchor:noteLabel.bottomAnchor constant:20.0],
        [originalTitle.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:20.0],
        [originalTitle.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-20.0],

        [originalLabel.topAnchor constraintEqualToAnchor:originalTitle.bottomAnchor constant:4.0],
        [originalLabel.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:20.0],
        [originalLabel.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-20.0],

        [editTitle.topAnchor constraintEqualToAnchor:originalLabel.bottomAnchor constant:16.0],
        [editTitle.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:20.0],
        [editTitle.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-20.0],

        [self.editTextView.topAnchor constraintEqualToAnchor:editTitle.bottomAnchor constant:4.0],
        [self.editTextView.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:20.0],
        [self.editTextView.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-20.0],
        [self.editTextView.heightAnchor constraintEqualToConstant:130.0],

        // 1.0.27: ca ba nut o THANH TREN — ban phim khong che duoc.
        // Luu sat goc phai (dam), Huy canh ben trai cua Luu, Khoi
        // phuc goc o goc trai.
        [saveButton.topAnchor constraintEqualToAnchor:safe.topAnchor constant:6.0],
        [saveButton.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-16.0],

        [cancelButton.topAnchor constraintEqualToAnchor:safe.topAnchor constant:6.0],
        [cancelButton.trailingAnchor constraintEqualToAnchor:saveButton.leadingAnchor constant:-18.0],

        [restoreButton.topAnchor constraintEqualToAnchor:safe.topAnchor constant:6.0],
        [restoreButton.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:16.0],
    ]];
}

- (void)saveTapped {
    NSString *newText = [self.editTextView.text
        stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (!newText) newText = @"";
    NSString *original = self.originalText ? self.originalText : @"";
    UILabel *label = self.targetLabel;

    NSUInteger totalEdits = 0;
    [gCELock lock];
    if ([newText length] == 0 || [newText isEqualToString:original]) {
        [gCEEdits removeObjectForKey:original];
    } else {
        gCEEdits[original] = newText;
    }
    totalEdits = [gCEEdits count];
    [gCELock unlock];
    CEPersistEdits();
    if (!label) CEScheduleFBApply();

    NSString *applyText = ([newText length] == 0 || [newText isEqualToString:original])
        ? original : newText;
    if (label) {
        CESetApplying(YES);
        label.text = applyText;
        CESetApplying(NO);
        CEFitBubbleLabelToText(label);
    }
    CEWriteLogLine([NSString stringWithFormat:@"edit: luu Messenger dai %lu -> %lu, tong %lu ban sua",
                    (unsigned long)[original length], (unsigned long)[applyText length],
                    (unsigned long)totalEdits]);
    CEWriteHeartbeat(@"da sua tin (Messenger)");
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)restoreTapped {
    NSString *original = self.originalText ? self.originalText : @"";
    UILabel *label = self.targetLabel;
    [gCELock lock];
    [gCEEdits removeObjectForKey:original];
    NSUInteger totalEdits = [gCEEdits count];
    [gCELock unlock];
    CEPersistEdits();
    if (!label) CEScheduleFBApply();
    if (label) {
        CESetApplying(YES);
        label.text = original;
        CESetApplying(NO);
    }
    CEWriteLogLine([NSString stringWithFormat:@"edit: khoi phuc goc Messenger, goc dai %lu, con %lu ban sua",
                    (unsigned long)[original length], (unsigned long)totalEdits]);
    CEWriteHeartbeat(@"da khoi phuc goc (Messenger)");
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)cancelTapped {
    [self dismissViewControllerAnimated:YES completion:nil];
}

@end

// ---------------------------------------------------------------------------
// BANG TRONG APP (1.0.4): nut tron noi trong chinh app dich + bang trang
// thai/log doc thang tu RAM. Ly do co bang nay: tren may anh, MOI kenh
// ghi ra ngoai tu trong app Meta deu chet (CFPreferences bi cfprefsd chan
// ghi cheo domain, file truc tiep bi sandbox chan) nen trang Cai dat
// khong bao gio nhan duoc heartbeat/log. Bang nay nam TRONG tien trinh
// app nen doc duoc moi thu module thay, va Xuat log di qua bang chia se
// cua chinh app — dung kenh ZUS da chung minh.
// ---------------------------------------------------------------------------
static UIWindow *CEKeyWindow(void) {
    NSArray *scenes = [[UIApplication sharedApplication] connectedScenes];
    for (UIScene *scene in scenes) {
        if (![scene isKindOfClass:[UIWindowScene class]]) continue;
        UIWindowScene *windowScene = (UIWindowScene *)scene;
        if (windowScene.activationState != UISceneActivationStateForegroundActive) continue;
        for (UIWindow *window in windowScene.windows) {
            if (window.isKeyWindow) return window;
        }
        if ([windowScene.windows count] > 0) return windowScene.windows.firstObject;
    }
    return nil;
}

static UIViewController *CETopPresenter(void) {
    UIWindow *window = CEKeyWindow();
    if (!window) return nil;
    UIViewController *presenter = window.rootViewController;
    while (presenter.presentedViewController) {
        presenter = presenter.presentedViewController;
    }
    return presenter;
}

static NSString *CEChannelStateText(NSInteger state) {
    if (state == 1) return @"OK";
    if (state == 0) return @"THAT BAI";
    return @"chua thu";
}

static NSArray *CELogBufferSnapshot(void) {
    CEEnsureState();
    NSArray *snapshot = nil;
    [gCELock lock];
    snapshot = [gCELogBuffer copy];
    [gCELock unlock];
    return snapshot ? snapshot : @[];
}

static NSString *CEPanelInfoText(void) {
    CEEnsureState();
    NSUInteger editCount = 0;
    NSUInteger bufferCount = 0;
    [gCELock lock];
    editCount = [gCEEdits count];
    bufferCount = [gCELogBuffer count];
    [gCELock unlock];
    NSString *docsDir = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory,
                                                             NSUserDomainMask, YES) firstObject];
    NSMutableString *text = [[NSMutableString alloc] init];
    [text appendFormat:@"ClownEdit %@ — bang trong app\n", CETweakVersion];
    [text appendFormat:@"App: %@ (%@) ban %@ (%@)\n",
        gCEShortName ? gCEShortName : @"?", gCEBundleID ? gCEBundleID : @"?",
        gCEAppVersion ? gCEAppVersion : @"?", gCEAppBuild ? gCEAppBuild : @"?"];
    [text appendFormat:@"Cong tac DOC DUOC luc nap: tong=%@, app=%@",
        gCEMasterOn ? @"BAT" : @"TAT", gCEAppOn ? @"BAT" : @"TAT"];
    if (gCEIsMessenger) {
        [text appendFormat:@", sua Messenger=%@", gCEEditSwitchOn ? @"BAT" : @"TAT"];
    }
    [text appendString:@"\n"];
    [text appendFormat:@"Nguon cai dat: %@\n", gCESettingsSource ? gCESettingsSource : @"?"];
    if (gCEIsMessenger) {
        NSString *rawEditText = @"khong co khoa";
        id rawEdit = gCESettingsDict ? gCESettingsDict[@"edit_messenger"] : nil;
        if ([rawEdit isKindOfClass:[NSNumber class]]) {
            rawEditText = [rawEdit boolValue] ? @"BAT" : @"TAT";
        } else if (rawEdit) {
            rawEditText = @"kieu la";
        }
        [text appendFormat:@"edit_messenger trong file cai dat: %@; hieu luc (ke ca cong tac trong bang nay): %@\n",
            rawEditText, gCEEditEffective ? @"BAT" : @"TAT"];
    }
    [text appendFormat:@"Module: %@\n", gCEEnabled ? @"dang chay" : @"TAT theo cong tac doc duoc"];
    if (gCEIsMessenger) {
        [text appendFormat:@"Ban sua Messenger trong kho: %lu\n", (unsigned long)editCount];
    }
    [text appendString:@"— Kenh ghi —\n"];
    [text appendFormat:@"Log RAM (bang nay doc thang): %lu dong — CHAC CHAN\n",
        (unsigned long)bufferCount];
    [text appendFormat:@"File Preferences ClownEdit.log: %@\n", CEChannelStateText(gCEChanFilePrefs)];
    [text appendFormat:@"File /var/tmp: %@\n", CEChannelStateText(gCEChanFileTmp)];
    [text appendFormat:@"File Documents cua app: %@\n", CEChannelStateText(gCEChanFileDocs)];
    if (docsDir) {
        [text appendFormat:@"Log Documents nam o: %@/ClownEdit.log\n", docsDir];
    }
    [text appendString:@"CFPreferences (heartbeat/log mang): khong tu kiem chung duoc tu trong app — neu Cai dat > Trang thai module van ghi 'chua tung nap' thi kenh nay bi chan tu phia app, cu nhin bang nay la du.\n"];
    if (gCELogError && [gCELogError length] > 0) {
        [text appendFormat:@"Loi ghi file dau tien: %@\n", gCELogError];
    }
    return text;
}

@implementation CEBadgeHandler

+ (instancetype)sharedHandler {
    static CEBadgeHandler *handler = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        handler = [[CEBadgeHandler alloc] init];
    });
    return handler;
}

- (void)badgeTapped:(UIButton *)sender {
    UIViewController *presenter = CETopPresenter();
    if (!presenter) {
        CEWriteLogLine(@"panel: khong tim thay presenter de mo bang");
        return;
    }
    CEPanelViewController *panel = [[CEPanelViewController alloc] init];
    panel.modalPresentationStyle = UIModalPresentationPageSheet;
    [presenter presentViewController:panel animated:YES completion:nil];
    CEWriteLogLine(@"panel: da mo bang trong app");
}

- (void)hideBadge {
    gCEBadgeHidden = YES;
    [self.badge removeFromSuperview];
    self.badge = nil;
    CEWriteLogLine(@"panel: da an nut tron (phien nay)");
}

@end

@interface CEPanelViewController ()
@property (nonatomic, strong) UISwitch *editSwitch;
@property (nonatomic, strong) UILabel *editSwitchLabel;
@property (nonatomic, strong) UITextView *infoView;
@property (nonatomic, strong) UITextView *logView;
@property (nonatomic, strong) UIButton *closeButton;
@property (nonatomic, strong) UIButton *exportButton;
@property (nonatomic, strong) UIButton *scanButton;
@property (nonatomic, strong) UIButton *hideButton;
@end

@implementation CEPanelViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor systemBackgroundColor];

    self.infoView = [[UITextView alloc] initWithFrame:CGRectZero];
    self.infoView.editable = NO;
    self.infoView.font = [UIFont systemFontOfSize:12.0];
    self.infoView.textColor = [UIColor labelColor];
    self.infoView.backgroundColor = [UIColor secondarySystemBackgroundColor];
    [self.view addSubview:self.infoView];

    self.logView = [[UITextView alloc] initWithFrame:CGRectZero];
    self.logView.editable = NO;
    UIFont *monoFont = [UIFont fontWithName:@"Menlo" size:10.0];
    self.logView.font = monoFont ? monoFont : [UIFont systemFontOfSize:10.0];
    self.logView.textColor = [UIColor labelColor];
    self.logView.backgroundColor = [UIColor systemBackgroundColor];
    [self.view addSubview:self.logView];

    self.closeButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.closeButton setTitle:@"Đóng" forState:UIControlStateNormal];
    self.closeButton.titleLabel.font = [UIFont boldSystemFontOfSize:15.0];
    [self.closeButton addTarget:self action:@selector(closeTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.closeButton];

    self.exportButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.exportButton setTitle:@"Xuất log" forState:UIControlStateNormal];
    self.exportButton.titleLabel.font = [UIFont boldSystemFontOfSize:15.0];
    [self.exportButton addTarget:self action:@selector(exportTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.exportButton];

    self.scanButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.scanButton setTitle:@"Dò ngay" forState:UIControlStateNormal];
    self.scanButton.titleLabel.font = [UIFont systemFontOfSize:15.0];
    [self.scanButton addTarget:self action:@selector(scanTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.scanButton];

    self.hideButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.hideButton setTitle:@"Ẩn nút tròn" forState:UIControlStateNormal];
    self.hideButton.titleLabel.font = [UIFont systemFontOfSize:15.0];
    [self.hideButton addTarget:self action:@selector(hideBadgeTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.hideButton];

    // Cong tac sua ngay trong bang (chi Messenger): luu vao Documents cua
    // app, uu tien cao nhat, an ngay — kenh du phong chac chan khi file
    // cai dat khong toi duoc module.
    self.editSwitchLabel = [[UILabel alloc] initWithFrame:CGRectZero];
    self.editSwitchLabel.text = @"Sửa Messenger — công tắc trong app (ăn ngay, lưu trong app)";
    self.editSwitchLabel.font = [UIFont systemFontOfSize:12.0];
    self.editSwitchLabel.textColor = [UIColor labelColor];
    self.editSwitchLabel.numberOfLines = 2;
    self.editSwitchLabel.hidden = !gCEIsMessenger;
    [self.view addSubview:self.editSwitchLabel];

    self.editSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    self.editSwitch.on = gCEEditEffective;
    self.editSwitch.hidden = !gCEIsMessenger;
    [self.editSwitch addTarget:self action:@selector(panelEditSwitchChanged:)
              forControlEvents:UIControlEventValueChanged];
    [self.view addSubview:self.editSwitch];

    [self refreshContent];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGRect bounds = self.view.bounds;
    UIEdgeInsets safe = self.view.safeAreaInsets;
    CGFloat left = 12.0;
    CGFloat width = bounds.size.width - 24.0;
    CGFloat top = safe.top + 6.0;
    self.closeButton.frame = CGRectMake(bounds.size.width - 84.0, top, 72.0, 32.0);
    CGFloat bottomY = bounds.size.height - safe.bottom - 50.0;
    CGFloat buttonWidth = (width - 16.0) / 3.0;
    self.exportButton.frame = CGRectMake(left, bottomY, buttonWidth, 42.0);
    self.scanButton.frame = CGRectMake(left + buttonWidth + 8.0, bottomY, buttonWidth, 42.0);
    self.hideButton.frame = CGRectMake(left + 2.0 * (buttonWidth + 8.0), bottomY, buttonWidth, 42.0);
    CGFloat infoTop = top + 38.0;
    self.infoView.frame = CGRectMake(left, infoTop, width, 196.0);
    CGFloat logTop;
    if (gCEIsMessenger) {
        CGFloat rowY = infoTop + 202.0;
        self.editSwitchLabel.frame = CGRectMake(left, rowY, width - 64.0, 34.0);
        self.editSwitch.frame = CGRectMake(bounds.size.width - 12.0 - 51.0, rowY + 2.0, 51.0, 31.0);
        logTop = rowY + 40.0;
    } else {
        logTop = infoTop + 204.0;
    }
    self.logView.frame = CGRectMake(left, logTop, width, bottomY - logTop - 8.0);
}

- (void)refreshContent {
    self.infoView.text = CEPanelInfoText();
    NSArray *lines = CELogBufferSnapshot();
    self.logView.text = [lines componentsJoinedByString:@"\n"];
    if ([self.logView.text length] > 0) {
        [self.logView scrollRangeToVisible:NSMakeRange([self.logView.text length] - 1, 1)];
    }
}

- (void)closeTapped {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)exportTapped {
    NSMutableString *text = [[NSMutableString alloc] initWithString:CEPanelInfoText()];
    [text appendString:@"\n===== LOG (RAM) =====\n"];
    [text appendString:[CELogBufferSnapshot() componentsJoinedByString:@"\n"]];
    NSString *path = [NSTemporaryDirectory() stringByAppendingPathComponent:@"ClownEdit-1.0.37-log.txt"];
    [text writeToFile:path atomically:YES encoding:NSUTF8StringEncoding error:nil];
    UIActivityViewController *shareController =
        [[UIActivityViewController alloc] initWithActivityItems:@[ [NSURL fileURLWithPath:path] ]
                                          applicationActivities:nil];
    shareController.popoverPresentationController.sourceView = self.view;
    shareController.popoverPresentationController.sourceRect =
        CGRectMake(self.view.bounds.size.width / 2.0, self.view.bounds.size.height / 2.0, 1, 1);
    [self presentViewController:shareController animated:YES completion:nil];
    CEWriteLogLine(@"panel: da xuat log tu bang trong app");
}

- (void)scanTapped {
    CEWriteLogLine(@"panel: bam Do ngay tu bang trong app");
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_BACKGROUND, 0), ^{
        CEProbeScanClasses();
    });
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        [self refreshContent];
    });
}

- (void)hideBadgeTapped {
    [[CEBadgeHandler sharedHandler] hideBadge];
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)panelEditSwitchChanged:(UISwitch *)sender {
    BOOL on = sender.isOn;
    gCEEditEffective = on;
    gCEEditEnabled = gCEEnabled && gCEIsMessenger && on;
    NSString *docsDir = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory,
                                                             NSUserDomainMask, YES) firstObject];
    if (docsDir) {
        NSString *path = [docsDir stringByAppendingPathComponent:@"ClownEditPanel.plist"];
        [@{ @"edit_messenger": @(on) } writeToFile:path atomically:YES];
    }
    CEWriteLogLine([NSString stringWithFormat:
        @"panel: cong tac sua trong app -> %@ (luu vao Documents cua app; bong bong dang hien se gan cu chi khi vao lai cua so)",
        on ? @"BAT" : @"TAT"]);
    [self refreshContent];
}

@end

// ---------------------------------------------------------------------------
// Chon cua so de gan nut tron (1.0.6): chi xet scene dang active o
// foreground; uu tien cua so key, ke den cua so muc thuong con thay
// duoc, cuoi cung cua so thay duoc tren cung. Dong thoi ghi chuoi chan
// doan (so scene / trang thai / so cua so) de khi chua gan duoc thi log
// noi ro vi sao — het hop den nhu ban cu.
// ---------------------------------------------------------------------------
static UIWindow *CEPickBadgeWindow(NSMutableString *diag) {
    NSArray *scenes = [[UIApplication sharedApplication] connectedScenes];
    [diag appendFormat:@"scenes=%lu", (unsigned long)[scenes count]];
    UIWindow *normalCandidate = nil;
    UIWindow *anyCandidate = nil;
    for (UIScene *scene in scenes) {
        if (![scene isKindOfClass:[UIWindowScene class]]) continue;
        UIWindowScene *windowScene = (UIWindowScene *)scene;
        [diag appendFormat:@" | scene state=%ld cua-so=%lu",
            (long)windowScene.activationState,
            (unsigned long)[windowScene.windows count]];
        if (windowScene.activationState != UISceneActivationStateForegroundActive) continue;
        for (UIWindow *window in windowScene.windows) {
            if (window.isHidden || CGRectIsEmpty(window.bounds)) continue;
            if (window.isKeyWindow) return window;
            if (!normalCandidate && window.windowLevel == UIWindowLevelNormal) {
                normalCandidate = window;
            }
            anyCandidate = window;
        }
    }
    return normalCandidate ? normalCandidate : anyCandidate;
}

// Gan nut tron (1.0.6 viet lai): "da gan" chi tinh khi nut cua chinh
// minh con nam tren cua so dang song; mat cua so thi reset gan lai.
// Moi ket qua deu ghi log (tiet che trung lap bang chuoi chan doan).
static void CEInstallBadgeIfNeeded(void) {
    if (gCEBadgeHidden) return;
    if (![NSThread isMainThread]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            CEInstallBadgeIfNeeded();
        });
        return;
    }
    UIButton *existing = [CEBadgeHandler sharedHandler].badge;
    if (existing && existing.superview && existing.window) {
        gCEBadgeInstalled = YES;
        return;
    }
    if (existing && !existing.superview) {
        [CEBadgeHandler sharedHandler].badge = nil;
        gCEBadgeInstalled = NO;
        CEWriteLogLine(@"panel: nut tron da mat cua so (app thay cua so giua chung) — gan lai");
    }
    gCEBadgeAttempts += 1;
    @try {
        NSMutableString *diag = [[NSMutableString alloc] init];
        UIWindow *window = CEPickBadgeWindow(diag);
        if (!window) {
            NSString *state = [NSString stringWithFormat:@"chua co cua so: %@", diag];
            if (gCEBadgeAttempts <= 3 || ![state isEqualToString:gCEBadgeLastDiag]) {
                CEWriteLogLine([NSString stringWithFormat:
                    @"panel: chua gan duoc nut tron (lan %lu) — %@",
                    (unsigned long)gCEBadgeAttempts, state]);
                gCEBadgeLastDiag = [state copy];
            }
            return;
        }
        UIButton *badge = [UIButton buttonWithType:UIButtonTypeCustom];
        badge.tag = 771201;
        CGFloat size = 46.0;
        CGRect bounds = window.bounds;
        badge.frame = CGRectMake(bounds.size.width - size - 10.0,
                                 bounds.size.height * 0.60, size, size);
        badge.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin |
                                 UIViewAutoresizingFlexibleTopMargin |
                                 UIViewAutoresizingFlexibleBottomMargin;
        [badge setImage:CEBrandImage() forState:UIControlStateNormal];
        badge.imageView.contentMode = UIViewContentModeScaleAspectFit;
        badge.backgroundColor = [[UIColor systemBackgroundColor] colorWithAlphaComponent:0.85];
        badge.layer.cornerRadius = size / 2.0;
        badge.layer.borderWidth = 1.0;
        badge.layer.borderColor = [UIColor systemGray3Color].CGColor;
        badge.clipsToBounds = YES;
        [badge addTarget:[CEBadgeHandler sharedHandler]
                      action:@selector(badgeTapped:)
            forControlEvents:UIControlEventTouchUpInside];
        [window addSubview:badge];
        [CEBadgeHandler sharedHandler].badge = badge;
        gCEBadgeInstalled = YES;
        CEWriteLogLine([NSString stringWithFormat:
            @"panel: da gan nut tron ClownEdit (lan thu %lu, cua so %@ level=%.0f)",
            (unsigned long)gCEBadgeAttempts, NSStringFromClass([window class]),
            (double)window.windowLevel]);
    } @catch (NSException *exception) {
        NSString *state = [NSString stringWithFormat:@"loi gan nut: %@",
                           exception.name ? exception.name : @"(unknown)"];
        if (gCEBadgeAttempts <= 3 || ![state isEqualToString:gCEBadgeLastDiag]) {
            CEWriteLogLine([NSString stringWithFormat:@"panel: %@ (lan %lu)",
                            state, (unsigned long)gCEBadgeAttempts]);
            gCEBadgeLastDiag = [state copy];
        }
    }
}

// ---------------------------------------------------------------------------
// HOOK: VC xuat hien — ghi 1 lan moi class VC (giu tu 1.0.0)
// ---------------------------------------------------------------------------
%hook UIViewController

- (void)viewDidAppear:(BOOL)animated {
    %orig;
    CEInstallBadgeIfNeeded();
    if (!gCEEnabled) return;
    CEEnsureState();
    @try {
        UIViewController *controller = (UIViewController *)self;
        NSString *className = NSStringFromClass([controller class]);
        if (!className) return;
        BOOL firstTime = NO;
        [gCELock lock];
        if (![gCESeenVC containsObject:className]) {
            [gCESeenVC addObject:className];
            firstTime = YES;
        }
        [gCELock unlock];
        // Overlay an giu: xu ly MOI lan xuat hien (1.0.12) — ban
        // 1.0.11 dat viec nay sau cong firstTime nen chi lan an giu
        // dau tien trong phien moi co nut sua.
        if (gCEIsMessenger &&
            [className isEqualToString:@"MSGMessageLongPressOverlayViewController"]) {
            gCECurrentOverlay = controller;
            CEInstallEditPillIfNeeded(controller);
            // 1.0.36 (duong A): soi model cua tin bi an giu.
            id ceRow = CEIvarValue(controller, "_messageRow");
            if (ceRow) {
                [[CEProbeHelper sharedHandler] performSelector:@selector(dumpMessageRow:)
                                                    withObject:ceRow
                                                    afterDelay:0.3];
            }
            if (firstTime) {
                [[CEProbeHelper sharedHandler] performSelector:@selector(dumpOverlayNow:)
                                                    withObject:controller
                                                    afterDelay:0.4];
            }
        }
        // Facebook (1.0.13): man hinh binh luan xuat hien lan dau ->
        // do cay component trong view cua no.
        // Facebook (1.0.24): man hinh chon chu xuat hien -> hien
        // nut sua (MOI lan, khong khoa firstTime nhu loi 1.0.11).
        if (gCEIsFacebook &&
            [className isEqualToString:@"FBRichTextSelectionViewController"]) {
            CEFBInstallEditPill(controller);
        }
        if (NO && gCEIsFacebook && firstTime &&
            [className rangeOfString:@"Comment"].location != NSNotFound) {
            [[CEProbeHelper sharedHandler] performSelector:@selector(walkFacebookRootView:)
                                                withObject:controller.view
                                                afterDelay:0.8];
        }
        if (!firstTime) return;
        CEWriteLogLine([NSString stringWithFormat:@"VC hien: %@", className]);
        if (CEVCNameIsInteresting(className)) {
            UIView *rootView = controller.view;
            if (rootView) {
                NSMutableDictionary *counts = [[NSMutableDictionary alloc] init];
                NSUInteger nodeCount = 0;
                CEWalkView(rootView, 0, &nodeCount, counts);
                NSMutableArray *lines = [[NSMutableArray alloc] init];
                [lines addObject:[NSString stringWithFormat:@"  view-tree %@: %lu nut, %lu loai view",
                                  className, (unsigned long)nodeCount,
                                  (unsigned long)[counts count]]];
                NSArray *sortedNames = [[counts allKeys] sortedArrayUsingSelector:@selector(compare:)];
                for (NSString *viewClass in sortedNames) {
                    [lines addObject:[NSString stringWithFormat:@"  view-tree %@: %@ x%lu",
                                      className, viewClass,
                                      (unsigned long)[counts[viewClass] unsignedLongValue]]];
                }
                CEWriteLogLines(lines);
            }
        }
    } @catch (NSException *exception) {
        // Hook do: moi loi deu nuot, khong anh huong app dich.
    }
}

- (void)viewDidDisappear:(BOOL)animated {
    %orig;
    @try {
        if (gCEIsMessenger && gCECurrentOverlay &&
            gCECurrentOverlay == (UIViewController *)self) {
            CERemoveEditPill();
            gCECurrentOverlay = nil;
        }
        if (gCEIsFacebook && gCEFBSelectionVC &&
            gCEFBSelectionVC == (UIViewController *)self) {
            CEFBRemoveEditPill();
            gCEFBSelectionVC = nil;
            CEScheduleFBApply();
        }
    } @catch (NSException *exception) {
    }
}

%end


// ---------------------------------------------------------------------------
// HOOK: bang / luoi tai nap du lieu (giu tu 1.0.0, da bo hook
// UIResponder nam tren duong nong cua 1.0.0)
// ---------------------------------------------------------------------------
%hook UITableView

- (void)reloadData {
    %orig;
    if (!gCEEnabled) return;
    CEEnsureState();
    @try {
        UITableView *tableView = (UITableView *)self;
        id dataSource = tableView.dataSource;
        NSString *dataSourceClass = dataSource ? NSStringFromClass([dataSource class]) : @"(nil)";
        NSString *comboKey = [NSString stringWithFormat:@"T|%@|%@",
                              NSStringFromClass([tableView class]), dataSourceClass];
        BOOL shouldLog = NO;
        [gCELock lock];
        if (![gCESeenReload containsObject:comboKey]) {
            [gCESeenReload addObject:comboKey];
            shouldLog = YES;
        }
        [gCELock unlock];
        if (shouldLog) {
            CEWriteLogLine([NSString stringWithFormat:@"table/collection reload: %@ dataSource=%@",
                            NSStringFromClass([tableView class]), dataSourceClass]);
        }
    } @catch (NSException *exception) {
    }
}

%end

%hook UICollectionView

- (void)reloadData {
    %orig;
    if (!gCEEnabled) return;
    CEEnsureState();
    @try {
        UICollectionView *collectionView = (UICollectionView *)self;
        id dataSource = collectionView.dataSource;
        NSString *dataSourceClass = dataSource ? NSStringFromClass([dataSource class]) : @"(nil)";
        NSString *comboKey = [NSString stringWithFormat:@"C|%@|%@",
                              NSStringFromClass([collectionView class]), dataSourceClass];
        BOOL shouldLog = NO;
        [gCELock lock];
        if (![gCESeenReload containsObject:comboKey]) {
            [gCESeenReload addObject:comboKey];
            shouldLog = YES;
        }
        [gCELock unlock];
        if (shouldLog) {
            CEWriteLogLine([NSString stringWithFormat:@"table/collection reload: %@ dataSource=%@",
                            NSStringFromClass([collectionView class]), dataSourceClass]);
        }
    } @catch (NSException *exception) {
    }
}

%end

// ---------------------------------------------------------------------------
// HOOK: cell vao cua so — gan cu chi an giu cho nhan chu trong cell.
// Day la noi DUY NHAT gan gesture trong 1.0.3: chay o luong chinh, moi
// cell mot lan khi cell vao cua so, khong nam tren duong nong cap chu.
// ---------------------------------------------------------------------------
%hook UITableViewCell

- (void)didMoveToWindow {
    %orig;
    if (![NSThread isMainThread]) return;
    @try {
        UIView *cellView = (UIView *)self;
        if (!cellView.window) return;
        if (gCEIsMessenger) CEProbeDeepWalkCellIfNeeded(cellView);
        if (gCEIsFacebook) { CEProbeFacebookCellIfNeeded(cellView); CEScheduleFBApply(); }
        if (gCEEditEnabled) {
            NSUInteger nodeCount = 0;
            CEAttachGesturesInView(cellView, 0, &nodeCount);
        }
    } @catch (NSException *exception) {
    }
}

%end

%hook UICollectionViewCell

- (void)didMoveToWindow {
    %orig;
    if (![NSThread isMainThread]) return;
    @try {
        UIView *cellView = (UIView *)self;
        if (!cellView.window) return;
        if (gCEIsMessenger) CEProbeDeepWalkCellIfNeeded(cellView);
        if (gCEIsFacebook) { CEProbeFacebookCellIfNeeded(cellView); CEScheduleFBApply(); }
        if (gCEEditEnabled) {
            NSUInteger nodeCount = 0;
            CEAttachGesturesInView(cellView, 0, &nodeCount);
            // 1.0.9: hen ap ban sua tre 0.35s cho cell bong bong (noi
            // dung LightSpeed dung xong moi co nhan that de ap).
            if ([NSStringFromClass([cellView class]) isEqualToString:@"MSGMessageRowCell"]) {
                [[CEProbeHelper sharedHandler] performSelector:@selector(applyEditsDelayed:)
                                                    withObject:cellView
                                                    afterDelay:0.35];
                // 1.0.28: them luot +0.9s — bat lan LightSpeed dat
                // lai khung luc cuon dung yen (nguon giat/an).
                [[CEProbeHelper sharedHandler] performSelector:@selector(applyEditsDelayed:)
                                                    withObject:cellView
                                                    afterDelay:0.9];
            }
        }
    } @catch (NSException *exception) {
    }
}

%end

// ---------------------------------------------------------------------------
// SOI DUONG SAU (1.0.29): hook sizeThatFits: CHI GHI LOG tren hai
// lop bong bong — tra loi cau hoi "co ai hoi kich thuoc qua view
// khong". Khong doi gia tri tra ve o bat ky truong hop nao.
// ---------------------------------------------------------------------------
%hook MDSLabel

- (CGSize)sizeThatFits:(CGSize)size {
    CGSize result = %orig;
    static NSUInteger ceProbeCount = 0;
    if (gCEIsMessenger && ceProbeCount < 24) {
        @try {
            UIView *ancestor = ((UIView *)self).superview;
            BOOL inBody = NO;
            NSUInteger hops = 0;
            while (ancestor && hops < 10) {
                if ([NSStringFromClass([ancestor class]) isEqualToString:@"MSGMessageBodyView"]) {
                    inBody = YES;
                    break;
                }
                ancestor = ancestor.superview;
                hops++;
            }
            if (inBody) {
                ceProbeCount++;
                CEWriteLogLine([NSString stringWithFormat:
                    @"soi-sau: MDSLabel sizeThatFits de xuat {%.0f,%.0f} -> {%.0f,%.0f}, chu dai %lu",
                    (double)size.width, (double)size.height,
                    (double)result.width, (double)result.height,
                    (unsigned long)[((UILabel *)self).text length]]);
            }
        } @catch (NSException *exception) {
        }
    }
    return result;
}

%end

%hook MSGMessageBodyView

- (CGSize)sizeThatFits:(CGSize)size {
    CGSize result = %orig;
    static NSUInteger ceProbeCount = 0;
    if (gCEIsMessenger && ceProbeCount < 24) {
        ceProbeCount++;
        CEWriteLogLine([NSString stringWithFormat:
            @"soi-sau: MSGMessageBodyView sizeThatFits de xuat {%.0f,%.0f} -> {%.0f,%.0f}",
            (double)size.width, (double)size.height,
            (double)result.width, (double)result.height]);
    }
    return result;
}

%end

// ---------------------------------------------------------------------------
// HOOK: UILabel (CHI Messenger, khi cong tac sua rieng bat) — CHI thay chu
// hien thi theo kho ban sua. Cong an toan 1.0.3: ngoai luong chinh thi
// cho qua nguyen ven, va hook khong con gan gesture / doc cua so nhu
// 1.0.1/1.0.2 (nguyen nhan vang Messenger khi dang dung).
// ---------------------------------------------------------------------------
%hook UILabel

- (void)setText:(NSString *)text {
    if (!gCEEditEnabled || CEIsApplying() || ![NSThread isMainThread]) { %orig; return; }
    UILabel *label = (UILabel *)self;
    @try {
        NSString *replacement = nil;
        if (text && [text length] > 0) {
            [gCELock lock];
            replacement = gCEEdits[text];
            [gCELock unlock];
        }
        if (replacement && CEViewIsInsideCell(label)) {
            CESetApplying(YES);
            %orig(replacement);
            CESetApplying(NO);
            // 1.0.25: co gian TRE (sau khi Messenger sap xep
            // xong) — co gian ngay tai day bi lan layout ke tiep
            // ghi de (1.0.23), con co gian trong layout thi gay
            // dung do (1.0.24).
            [[CEProbeHelper sharedHandler] performSelector:@selector(fitLabelDelayed:)
                                                withObject:label afterDelay:0.0];
            [[CEProbeHelper sharedHandler] performSelector:@selector(fitLabelDelayed:)
                                                withObject:label afterDelay:0.2];
        } else {
            %orig;
        }
    } @catch (NSException *exception) {
        %orig;
    }
}

- (void)setAttributedText:(NSAttributedString *)attributedText {
    if (!gCEEditEnabled || CEIsApplying() || ![NSThread isMainThread]) { %orig; return; }
    UILabel *label = (UILabel *)self;
    @try {
        NSString *plain = attributedText ? attributedText.string : nil;
        NSString *replacement = nil;
        if (plain && [plain length] > 0) {
            [gCELock lock];
            replacement = gCEEdits[plain];
            [gCELock unlock];
        }
        if (replacement && CEViewIsInsideCell(label)) {
            NSDictionary *attributes = nil;
            if ([attributedText length] > 0) {
                attributes = [attributedText attributesAtIndex:0 effectiveRange:NULL];
            }
            NSAttributedString *substituted = attributes
                ? [[NSAttributedString alloc] initWithString:replacement attributes:attributes]
                : [[NSAttributedString alloc] initWithString:replacement];
            CESetApplying(YES);
            %orig(substituted);
            CESetApplying(NO);
            // 1.0.25: co gian TRE (nhu setText).
            [[CEProbeHelper sharedHandler] performSelector:@selector(fitLabelDelayed:)
                                                withObject:label afterDelay:0.0];
            [[CEProbeHelper sharedHandler] performSelector:@selector(fitLabelDelayed:)
                                                withObject:label afterDelay:0.2];
        } else {
            %orig;
        }
    } @catch (NSException *exception) {
        %orig;
    }
}

%end

// (1.0.10: da bo han hook MSGContextMenu — mot trong cac nghi pham gay
// vang khi an giu o 1.0.9. Diem vao sua la nut noi trong overlay.)

// ---------------------------------------------------------------------------
// Diem nap: chi chay trong 7 app dich (filter chan o plist, kiem tra lai
// o day). KHONG con quet tu dong: chi ghi 1 dong tieu de + heartbeat,
// dang ky 2 thong bao Darwin (lenh quet + lenh nap lai ban sua), va rieng
// Messenger thi nap kho ban sua.
// ---------------------------------------------------------------------------
%ctor {
    @autoreleasepool {
        NSString *bundleID = [[NSBundle mainBundle] bundleIdentifier];
        NSString *shortName = CEShortNameForBundle(bundleID);
        if (!shortName) return;
        CEEnsureState();
        gCEBundleID = [bundleID copy];
        gCEShortName = [shortName copy];
        gCEIsMessenger = [shortName isEqualToString:@"messenger"];
        gCEIsFacebook = [shortName isEqualToString:@"facebook"];

        NSDictionary *info = [[NSBundle mainBundle] infoDictionary];
        gCEAppVersion = [info[@"CFBundleShortVersionString"] copy];
        gCEAppBuild = [info[@"CFBundleVersion"] copy];

        CELoadSettingsFile();
        BOOL masterEnabled = CEPrefBool(@"enabled", YES);
        NSString *appKey = CEPrefKeyForBundle(bundleID);
        BOOL appEnabled = appKey ? CEPrefBool(appKey, YES) : YES;
        gCEEnabled = masterEnabled && appEnabled;
        // Cong tac rieng cua module sua Messenger, MAC DINH TAT (1.0.3):
        // phan do chay doc lap, chi khi anh bat cong tac nay thi hai hook
        // UILabel + gan gesture moi lam viec.
        BOOL editSwitchOn = CEPrefBool(@"edit_messenger", NO);
        // Cong tac trong bang (Documents/ClownEditPanel.plist) ghi de sau
        // cung — uu tien cao nhat, la kenh chac chan cua rieng module.
        NSString *ceDocsDir = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory,
                                                                  NSUserDomainMask, YES) firstObject];
        if (ceDocsDir) {
            NSDictionary *panelDict = [NSDictionary dictionaryWithContentsOfFile:
                [ceDocsDir stringByAppendingPathComponent:@"ClownEditPanel.plist"]];
            id overrideValue = panelDict ? panelDict[@"edit_messenger"] : nil;
            if ([overrideValue isKindOfClass:[NSNumber class]]) {
                editSwitchOn = [overrideValue boolValue];
            }
        }
        gCEEditEnabled = gCEEnabled && gCEIsMessenger && editSwitchOn;
        gCEMasterOn = masterEnabled;
        gCEAppOn = appEnabled;
        gCEEditSwitchOn = editSwitchOn;
        gCEEditEffective = editSwitchOn;

        // Log lon hon 2MB thi cat ve 0 ngay khi nap, tranh phinh.
        NSDictionary *attributes = [[NSFileManager defaultManager]
            attributesOfItemAtPath:CELogPathPrimary error:nil];
        if (attributes && [attributes fileSize] > 2 * 1024 * 1024) {
            [@"" writeToFile:CELogPathPrimary atomically:NO
                    encoding:NSUTF8StringEncoding error:nil];
        }

        NSString *iosVersion = [[UIDevice currentDevice] systemVersion];
        CEWriteLogLine([NSString stringWithFormat:
            @"=== ClownEdit 1.0.37 | app=%@ | bundle=%@ | appVer=%@ (%@) | iOS=%@ | pid=%d | module=%@ ===",
            shortName, bundleID,
            gCEAppVersion ? gCEAppVersion : @"?", gCEAppBuild ? gCEAppBuild : @"?",
            iosVersion ? iosVersion : @"?", (int)getpid(),
            gCEEnabled ? @"BAT" : @"TAT (cong tac)"]);

        CEWriteLogLine([NSString stringWithFormat:@"nguon cai dat: %@",
                        gCESettingsSource ? gCESettingsSource : @"?"]);

        if (gCEIsMessenger) {
            CEReloadEdits();
            NSUInteger editCount = 0;
            [gCELock lock];
            editCount = [gCEEdits count];
            [gCELock unlock];
            CEWriteLogLine([NSString stringWithFormat:
                @"module sua Messenger: %@ (cong tac rieng edit_messenger=%@, %lu ban sua trong kho)",
                gCEEditEnabled ? @"BAT" : @"TAT",
                editSwitchOn ? @"BAT" : @"TAT", (unsigned long)editCount]);
        }

        CEWriteHeartbeat(gCEEnabled ? @"vua nap module" : @"tat theo cong tac");

        CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(),
                                        NULL, CEScanNotificationCallback,
                                        (__bridge CFStringRef)CEScanNotification,
                                        NULL, CFNotificationSuspensionBehaviorDeliverImmediately);
        if (gCEIsMessenger) {
            CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(),
                                            NULL, CEEditsNotificationCallback,
                                            (__bridge CFStringRef)CEEditsNotification,
                                            NULL, CFNotificationSuspensionBehaviorDeliverImmediately);
            CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(),
                                            NULL, CEClearEditsNotificationCallback,
                                            (__bridge CFStringRef)CEClearEditsNotification,
                                            NULL, CFNotificationSuspensionBehaviorDeliverImmediately);
        }

        // Bang trong app: hen gan nut tron sau 1.2s (cho app dung xong
        // giao dien); viewDidAppear cung thu gan lai neu luc nay chua co
        // cua so.
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.2 * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{
            CEInstallBadgeIfNeeded();
        });
        // Them nhip thu gan lai moi khi app quay lai foreground (1.0.6).
        [[NSNotificationCenter defaultCenter]
            addObserverForName:UIApplicationDidBecomeActiveNotification
                        object:nil
                         queue:[NSOperationQueue mainQueue]
                    usingBlock:^(NSNotification *note) {
                        CEInstallBadgeIfNeeded();
                    }];
    }
}
