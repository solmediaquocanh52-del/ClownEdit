#import <Preferences/PSListController.h>
#import <Preferences/PSSpecifier.h>
#import <Preferences/PSListItemsController.h>

@interface CERootListController : PSListController
- (void)showSimpleAlertWithTitle:(NSString *)title message:(NSString *)message;
- (void)scanNowTapped;
- (void)statusTapped;
- (void)exportLogTapped;
- (void)openLogTapped;
- (void)clearLogTapped;
- (void)clearEditsTapped;
@end
