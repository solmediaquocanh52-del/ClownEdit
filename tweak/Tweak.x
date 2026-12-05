// ClownEdit 1.0.6 — GAN LAI NUT TRON kieu het mu (sua vu Messenger khong
// hien nut o ca 1.0.4/1.0.5) + sua mo ta goi con sot chu 1.0.4.
//
// Bang chung may anh (1.0.5): module nap tot trong Messenger (log co du
// phien) nhung KHONG mot dong "da gan nut tron" nao — trong khi Facebook
// gan ngon bang cung doan code. Khan gan nut cu la mot hop den: khong co
// cua so thi im, trung tag thi lat co "da gan" gia, cua so bi app thay
// giua chung thi nut chet theo ma co khong bao gio reset, vang loi thi
// @catch nuot sach — khong duong nao ghi log. 1.0.6 viet lai:
// - Chon cua so rieng cho nut: uu tien cua so key cua scene dang active,
//   ke den cua so thuong (windowLevel normal) con thay duoc, cuoi cung
//   cua so thay duoc tren cung — kem chuoi chan doan (so scene, trang
//   thai tung scene, so cua so) ghi vao log khi chua gan duoc.
// - "Da gan" chi tinh khi nut cua chinh minh con nam tren mot cua so
//   dang song (kiem qua badge.superview/.window moi lan kiem tra);
//   nut mat cua so thi reset va gan lai — het chet vi app thay cua so.
// - Bo co lat theo viewWithTag (view la trung tag 771201 la bi danh lua).
// - Moi ket qua gan (thanh cong / chua co cua so / vang loi) deu ghi log
//   co tiet che trung lap; them nhip thu lai o DidBecomeActive.
//
// Giu nguyen tu 1.0.5: doc cai dat THANG tu file phia jailbreak
// (/var/jb/var/mobile/Library/Preferences/com.anhdang.clownedit.plist —
// da chung minh tren may: bang Facebook ghi nguon "file thang"),
// kho ban sua trong Documents cua app, cong tac sua trong bang,
// quet ghi don tung 100 dong.
// Log KHONG chua noi dung tin nhan: chi ten class/selector, do dai, so dem.

#import <UIKit/UIKit.h>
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
static NSString * const CETweakVersion = @"1.0.6";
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
        while ([stored count] > 300) [stored removeObjectAtIndex:0];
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
    while ([gCELogBuffer count] > 300) [gCELogBuffer removeObjectAtIndex:0];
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
    if (recognizer.state != UIGestureRecognizerStateBegan) return;
    UIView *view = recognizer.view;
    if (![view isKindOfClass:[UILabel class]]) return;
    UILabel *label = (UILabel *)view;
    UIWindow *window = label.window;
    if (!window) return;

    // Tim view controller tren cung de trinh bay bang sua.
    UIViewController *presenter = window.rootViewController;
    while (presenter.presentedViewController) {
        presenter = presenter.presentedViewController;
    }
    if (!presenter) {
        CEWriteLogLine(@"edit: khong tim thay presenter de mo bang sua");
        return;
    }

    // Giai quyet chu goc: neu chu dang hien la MOT BAN SUA thi goc la khoa
    // cua no; con khong thi chu dang hien chinh la goc.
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
    if ([original length] == 0) return;

    CEEditorViewController *editor =
        [[CEEditorViewController alloc] initWithLabel:label
                                         originalText:original
                                          currentText:displayed
                                             isEdited:isEdited];
    editor.modalPresentationStyle = UIModalPresentationPageSheet;
    [presenter presentViewController:editor animated:YES completion:nil];
    CEWriteLogLine([NSString stringWithFormat:@"edit: mo bang sua Messenger, goc dai %lu ky tu, da sua=%d",
                    (unsigned long)[original length], isEdited ? 1 : 0]);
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
        [iconView.topAnchor constraintEqualToAnchor:safe.topAnchor constant:18.0],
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

        [saveButton.topAnchor constraintEqualToAnchor:self.editTextView.bottomAnchor constant:18.0],
        [saveButton.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],

        [restoreButton.topAnchor constraintEqualToAnchor:saveButton.bottomAnchor constant:8.0],
        [restoreButton.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],

        [cancelButton.topAnchor constraintEqualToAnchor:restoreButton.bottomAnchor constant:8.0],
        [cancelButton.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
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

    NSString *applyText = ([newText length] == 0 || [newText isEqualToString:original])
        ? original : newText;
    if (label) {
        CESetApplying(YES);
        label.text = applyText;
        CESetApplying(NO);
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
    NSString *path = [NSTemporaryDirectory() stringByAppendingPathComponent:@"ClownEdit-1.0.6-log.txt"];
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
    if (!gCEEditEnabled || ![NSThread isMainThread]) return;
    @try {
        UIView *cellView = (UIView *)self;
        if (!cellView.window) return;
        NSUInteger nodeCount = 0;
        CEAttachGesturesInView(cellView, 0, &nodeCount);
    } @catch (NSException *exception) {
    }
}

%end

%hook UICollectionViewCell

- (void)didMoveToWindow {
    %orig;
    if (!gCEEditEnabled || ![NSThread isMainThread]) return;
    @try {
        UIView *cellView = (UIView *)self;
        if (!cellView.window) return;
        NSUInteger nodeCount = 0;
        CEAttachGesturesInView(cellView, 0, &nodeCount);
    } @catch (NSException *exception) {
    }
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
        } else {
            %orig;
        }
    } @catch (NSException *exception) {
        %orig;
    }
}

%end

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
            @"=== ClownEdit 1.0.6 | app=%@ | bundle=%@ | appVer=%@ (%@) | iOS=%@ | pid=%d | module=%@ ===",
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
