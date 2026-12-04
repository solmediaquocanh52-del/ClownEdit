#import "CELogViewController.h"
#import <CoreFoundation/CoreFoundation.h>

static NSString * const CELogViewFilePath = @"/var/mobile/Library/Preferences/ClownEdit.log";
static NSString * const CELogViewFallbackPath = @"/var/tmp/ClownEdit.log";
static NSString * const CELogViewExportName = @"ClownEdit-1.0.4-log.txt";
static NSString * const CELogViewDomain = @"com.anhdang.clownedit";
static const NSUInteger CELogViewTailBytes = 200 * 1024;

@interface CELogViewController ()
@property (nonatomic, strong) UITextView *textView;
@end

@implementation CELogViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Log ClownEdit";
    self.view.backgroundColor = [UIColor whiteColor];

    self.textView = [[UITextView alloc] initWithFrame:self.view.bounds];
    self.textView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.textView.editable = NO;
    UIFont *monoFont = [UIFont fontWithName:@"Menlo" size:11.0];
    self.textView.font = monoFont ? monoFont : [UIFont systemFontOfSize:11.0];
    [self.view addSubview:self.textView];

    UIBarButtonItem *refreshButton =
        [[UIBarButtonItem alloc] initWithTitle:@"Làm mới"
                                         style:UIBarButtonItemStylePlain
                                        target:self
                                        action:@selector(refreshTapped)];
    UIBarButtonItem *shareButton =
        [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemAction
                                                      target:self
                                                      action:@selector(shareLogTapped)];
    self.navigationItem.rightBarButtonItems = @[ shareButton, refreshButton ];

    [self reloadLog];
}

// Log kenh chinh (tu 1.0.3): mang dong log trong domain cai dat dung chung,
// khoa "log_<app>" do chinh module trong tung app ghi qua cfprefsd.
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
                                                              (__bridge CFStringRef)CELogViewDomain);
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

- (NSString *)fileLogText {
    NSFileHandle *handle = [NSFileHandle fileHandleForReadingAtPath:CELogViewFilePath];
    if (!handle) {
        handle = [NSFileHandle fileHandleForReadingAtPath:CELogViewFallbackPath];
    }
    if (!handle) return nil;
    NSData *data = nil;
    @try {
        unsigned long long fileSize = [handle seekToEndOfFile];
        unsigned long long offset = 0;
        if (fileSize > CELogViewTailBytes) offset = fileSize - CELogViewTailBytes;
        [handle seekToFileOffset:offset];
        data = [handle readDataToEndOfFile];
        [handle closeFile];
    } @catch (NSException *exception) {
        return nil;
    }
    if (!data || [data length] == 0) return nil;
    NSString *text = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    if (!text) {
        text = [[NSString alloc] initWithData:data encoding:NSISOLatin1StringEncoding];
    }
    return text;
}

- (NSString *)combinedLogText {
    NSMutableString *text = [[NSMutableString alloc] init];
    NSString *prefsText = [self prefsLogText];
    if (prefsText && [prefsText length] > 0) [text appendString:prefsText];
    NSString *fileText = [self fileLogText];
    if (fileText && [fileText length] > 0) {
        [text appendString:@"===== LOG FILE (kenh phu) =====\n"];
        [text appendString:fileText];
    }
    return text;
}

- (void)reloadLog {
    NSString *text = [self combinedLogText];
    if (!text || [text length] == 0) {
        self.textView.text = @"Chưa có log. Mở một app trong danh sách khoảng 20 giây, hoặc bấm Dò ngay khi app đang mở, rồi quay lại. Nếu vẫn trống, mở Trạng thái module xem app đó đã nạp chưa.";
        return;
    }
    self.textView.text = text;
    if (self.textView.text.length > 0) {
        [self.textView scrollRangeToVisible:NSMakeRange(self.textView.text.length - 1, 1)];
    }
}

- (void)refreshTapped {
    [self reloadLog];
}

- (void)shareLogTapped {
    NSFileManager *fileManager = [NSFileManager defaultManager];
    NSString *combined = [self combinedLogText];
    if (!combined || [combined length] == 0) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Chưa có log"
                                                                       message:@"Chưa có dữ liệu log để chia sẻ (cả kênh cài đặt lẫn file)."
                                                                preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"OK"
                                                  style:UIAlertActionStyleDefault
                                                handler:nil]];
        [self presentViewController:alert animated:YES completion:nil];
        return;
    }
    NSString *destination = [NSTemporaryDirectory() stringByAppendingPathComponent:CELogViewExportName];
    [fileManager removeItemAtPath:destination error:nil];
    NSError *error = nil;
    if (![combined writeToFile:destination atomically:YES encoding:NSUTF8StringEncoding error:&error]) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Chia sẻ lỗi"
                                                                       message:@"Không chép được file log."
                                                                preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"OK"
                                                  style:UIAlertActionStyleDefault
                                                handler:nil]];
        [self presentViewController:alert animated:YES completion:nil];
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

@end
