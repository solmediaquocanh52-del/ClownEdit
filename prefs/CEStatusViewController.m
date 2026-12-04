#import "CEStatusViewController.h"
#import <CoreFoundation/CoreFoundation.h>

static NSString * const CEStatusDomain = @"com.anhdang.clownedit";

@interface CEStatusViewController ()
@property (nonatomic, strong) UITextView *textView;
@end

@implementation CEStatusViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Trạng thái module";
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
    self.navigationItem.rightBarButtonItem = refreshButton;

    [self reloadStatus];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self reloadStatus];
}

- (void)refreshTapped {
    [self reloadStatus];
}

- (void)reloadStatus {
    // shortname phai khop dinh dang khoa heartbeat_<shortname> ben Tweak.x
    NSArray *apps = @[
        @[ @"messenger", @"Messenger" ],
        @[ @"whatsapp", @"WhatsApp" ],
        @[ @"imessage", @"Tin nhắn (iMessage)" ],
        @[ @"instagram", @"Instagram" ],
        @[ @"telegram", @"Telegram" ],
        @[ @"facebook", @"Facebook" ],
        @[ @"tiktok", @"TikTok" ],
    ];
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
    formatter.dateFormat = @"yyyy-MM-dd HH:mm:ss";

    NSMutableString *text = [[NSMutableString alloc] init];
    [text appendString:@"Trang thai tung module (doc tu heartbeat trong domain dung chung).\n"
                       @"App chua tung nap se ghi 'chua tung nap'.\n\n"];
    for (NSArray *pair in apps) {
        NSString *shortName = pair[0];
        NSString *displayName = pair[1];
        NSString *key = [NSString stringWithFormat:@"heartbeat_%@", shortName];
        CFPropertyListRef value = CFPreferencesCopyAppValue((__bridge CFStringRef)key,
                                                              (__bridge CFStringRef)CEStatusDomain);
        [text appendFormat:@"== %@ ==\n", displayName];
        NSDictionary *info = nil;
        if (value) {
            if (CFGetTypeID(value) == CFDictionaryGetTypeID()) {
                info = (__bridge NSDictionary *)value;
            }
            CFRelease(value);
        }
        if (!info) {
            [text appendString:@"chua tung nap\n\n"];
            continue;
        }
        NSNumber *lastLoad = info[@"lastLoad"];
        if ([lastLoad isKindOfClass:[NSNumber class]] && [lastLoad doubleValue] > 0) {
            NSDate *date = [NSDate dateWithTimeIntervalSince1970:[lastLoad doubleValue]];
            [text appendFormat:@"da nap luc: %@\n", [formatter stringFromDate:date]];
        } else {
            [text appendString:@"da nap luc: (khong ro)\n"];
        }
        [text appendFormat:@"app: %@ (%@)  bundle: %@\n",
         info[@"appVersion"] ?: @"?", info[@"appBuild"] ?: @"?", info[@"bundle"] ?: @"?"];
        [text appendFormat:@"tweak: %@\n", info[@"tweakVersion"] ?: @"?"];
        [text appendFormat:@"buoc: %@\n", info[@"step"] ?: @""];
        NSString *logPath = info[@"logPath"];
        NSString *logError = info[@"logError"];
        if (logPath && [logPath length] > 0) {
            [text appendFormat:@"log: %@\n", logPath];
        }
        if (logError && [logError length] > 0) {
            [text appendFormat:@"loi log: %@\n", logError];
        }
        [text appendString:@"\n"];
    }
    self.textView.text = text;
}

@end
