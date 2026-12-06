#import "CERootListController.h"
#import "CELogViewController.h"
#import "CEStatusViewController.h"
#import <CoreFoundation/CoreFoundation.h>

static NSString * const CELogFilePrimary = @"/var/mobile/Library/Preferences/ClownEdit.log";
static NSString * const CELogFileFallback = @"/var/tmp/ClownEdit.log";
static NSString * const CEExportFileName = @"ClownEdit-1.0.31-log.txt";
static NSString * const CEPrefsDomain = @"com.anhdang.clownedit";
static NSString * const CEScanNotifyName = @"com.anhdang.clownedit.scan";
static NSString * const CEEditsNotifyName = @"com.anhdang.clownedit.editsChanged";
static NSString * const CEClearEditsNotifyName = @"com.anhdang.clownedit.clearEdits";

@implementation CERootListController

- (NSArray *)specifiers {
    if (!_specifiers) {
        _specifiers = [self loadSpecifiersFromPlistName:@"Root" target:self];
    }
    return _specifiers;
}

- (void)showSimpleAlertWithTitle:(NSString *)title message:(NSString *)message {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:title
                                                                   message:message
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"OK"
                                              style:UIAlertActionStyleDefault
                                            handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)scanNowTapped {
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(),
                                         (__bridge CFStringRef)CEScanNotifyName,
                                         NULL, NULL, true);
    [self showSimpleAlertWithTitle:@"Đã phát lệnh dò"
                           message:@"App nào đang mở sẽ quét trong vài giây — quay lại app đó chờ ~10 giây rồi về đây xem Trạng thái module / xuất log."];
}

- (void)statusTapped {
    CEStatusViewController *controller = [[CEStatusViewController alloc] init];
    [self.navigationController pushViewController:controller animated:YES];
}

// Log kenh chinh (tu 1.0.3): mang dong log trong domain cai dat, khoa
// "log_<app>", do module trong tung app ghi qua cfprefsd.
- (NSString *)prefsLogText {
    NSArray *apps = @[
        @[ @"messenger", @"Messenger" ], @[ @"whatsapp", @"WhatsApp" ],
        @[ @"imessage", @"Tin nhan (iMessage)" ], @[ @"instagram", @"Instagram" ],
        @[ @"telegram", @"Telegram" ], @[ @"facebook", @"Facebook" ],
        @[ @"tiktok", @"TikTok" ],
    ];
    NSMutableString *text = [[NSMutableString alloc] init];
    for (NSArray *pair in apps) {
        NSString *key = [NSString stringWithFormat:@"log_%@", pair[0]];
        CFPropertyListRef value = CFPreferencesCopyAppValue((__bridge CFStringRef)key,
                                                              (__bridge CFStringRef)CEPrefsDomain);
        if (!value) continue;
        if (CFGetTypeID(value) == CFArrayGetTypeID()) {
            NSArray *lines = (__bridge NSArray *)value;
            if ([lines count] > 0) {
                [text appendFormat:@"===== LOG %@ (kenh cai dat) =====\n", pair[1]];
                for (id entry in lines) {
                    if ([entry isKindOfClass:[NSString class]]) {
                        [text appendString:(NSString *)entry];
                        [text appendString:@"\n"];
                    }
                }
                [text appendString:@"\n"];
            }
        }
        CFRelease(value);
    }
    return text;
}

- (void)exportLogTapped {
    NSFileManager *fileManager = [NSFileManager defaultManager];
    NSMutableString *combined = [[NSMutableString alloc] init];
    NSString *prefsText = [self prefsLogText];
    if (prefsText && [prefsText length] > 0) [combined appendString:prefsText];
    NSDictionary *primaryAttrs = [fileManager attributesOfItemAtPath:CELogFilePrimary error:nil];
    NSDictionary *fallbackAttrs = [fileManager attributesOfItemAtPath:CELogFileFallback error:nil];
    BOOL hasPrimary = primaryAttrs && [primaryAttrs fileSize] > 0;
    BOOL hasFallback = fallbackAttrs && [fallbackAttrs fileSize] > 0;
    if (hasPrimary) {
        [combined appendString:@"===== LOG FILE CHINH =====\n"];
        NSString *primaryText = [NSString stringWithContentsOfFile:CELogFilePrimary
                                                          encoding:NSUTF8StringEncoding error:nil];
        if (primaryText) [combined appendString:primaryText];
        [combined appendString:@"\n"];
    }
    if (hasFallback) {
        [combined appendString:@"===== LOG FILE DU PHONG (/var/tmp/ClownEdit.log) =====\n"];
        NSString *fallbackText = [NSString stringWithContentsOfFile:CELogFileFallback
                                                           encoding:NSUTF8StringEncoding error:nil];
        if (fallbackText) [combined appendString:fallbackText];
        [combined appendString:@"\n"];
    }
    if ([combined length] == 0) {
        [self showSimpleAlertWithTitle:@"Chưa có log"
                               message:@"Chưa có dữ liệu log ở cả kênh cài đặt lẫn file. Mở một app trong danh sách khoảng 20 giây, hoặc bấm Dò ngay khi app đang mở, rồi quay lại xuất log. Nếu vẫn trống, mở Trạng thái module xem app đó đã nạp chưa."];
        return;
    }
    NSString *destination = [NSTemporaryDirectory() stringByAppendingPathComponent:CEExportFileName];
    [fileManager removeItemAtPath:destination error:nil];
    NSError *error = nil;
    if (![combined writeToFile:destination atomically:YES encoding:NSUTF8StringEncoding error:&error]) {
        [self showSimpleAlertWithTitle:@"Xuất log lỗi"
                               message:[NSString stringWithFormat:@"Không ghi được file xuất: %@",
                                        error.localizedDescription ?: @"lỗi không rõ"]];
        return;
    }
    NSURL *fileURL = [NSURL fileURLWithPath:destination];
    UIActivityViewController *shareController =
        [[UIActivityViewController alloc] initWithActivityItems:@[ fileURL ]
                                          applicationActivities:nil];
    shareController.popoverPresentationController.sourceView = self.view;
    shareController.popoverPresentationController.sourceRect =
        CGRectMake(self.view.bounds.size.width / 2.0, self.view.bounds.size.height / 2.0, 1, 1);
    [self presentViewController:shareController animated:YES completion:nil];
}

- (void)openLogTapped {
    CELogViewController *controller = [[CELogViewController alloc] init];
    [self.navigationController pushViewController:controller animated:YES];
}

- (void)clearLogTapped {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Xoá log?"
                                                                   message:@"Toàn bộ log hiện tại (cả kênh cài đặt lẫn file chính và file dự phòng) sẽ bị xoá sạch. Chỉ xoá khi đã xuất log ra file rồi."
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"Xoá"
                                              style:UIAlertActionStyleDestructive
                                            handler:^(UIAlertAction *action) {
        NSArray *shortNames = @[ @"messenger", @"whatsapp", @"imessage", @"instagram",
                                 @"telegram", @"facebook", @"tiktok" ];
        for (NSString *shortName in shortNames) {
            NSString *key = [NSString stringWithFormat:@"log_%@", shortName];
            CFPreferencesSetAppValue((__bridge CFStringRef)key, NULL,
                                     (__bridge CFStringRef)CEPrefsDomain);
        }
        CFPreferencesAppSynchronize((__bridge CFStringRef)CEPrefsDomain);
        [@"" writeToFile:CELogFilePrimary atomically:NO encoding:NSUTF8StringEncoding error:nil];
        [@"" writeToFile:CELogFileFallback atomically:NO encoding:NSUTF8StringEncoding error:nil];
    }]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Huỷ"
                                              style:UIAlertActionStyleCancel
                                            handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)clearEditsTapped {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Xoá mọi bản sửa?"
                                                                   message:@"Toàn bộ nội dung đã sửa hiển thị (Messenger) sẽ bị xoá, mọi tin nhắn quay về nội dung gốc. Không khôi phục lại được."
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"Xoá hết"
                                              style:UIAlertActionStyleDestructive
                                            handler:^(UIAlertAction *action) {
        CFPreferencesSetAppValue(CFSTR("edits_messenger"), NULL,
                                 (__bridge CFStringRef)CEPrefsDomain);
        CFPreferencesAppSynchronize((__bridge CFStringRef)CEPrefsDomain);
        CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(),
                                             (__bridge CFStringRef)CEEditsNotifyName,
                                             NULL, NULL, true);
        CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(),
                                             (__bridge CFStringRef)CEClearEditsNotifyName,
                                             NULL, NULL, true);
        [self showSimpleAlertWithTitle:@"Đã gửi lệnh xoá"
                               message:@"Từ 1.0.5 kho bản sửa nằm trong chính app Messenger. Mở Messenger lên (đang mở sẵn càng tốt) để nó nhận lệnh và dọn kho; các bong bóng quay về nội dung gốc khi danh sách nạp lại."];
    }]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Huỷ"
                                              style:UIAlertActionStyleCancel
                                            handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

@end
