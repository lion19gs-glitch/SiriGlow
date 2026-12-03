#import <UIKit/UIKit.h>

@interface PSListController : UIViewController
- (NSArray *)loadSpecifiersFromPlistName:(NSString *)name target:(id)target;
@end

@interface SiriGlowPrefsController : PSListController
@end

@implementation SiriGlowPrefsController
- (NSArray *)specifiers {
    if (![self respondsToSelector:@selector(loadSpecifiersFromPlistName:target:)]) return @[];
    return [self loadSpecifiersFromPlistName:@"Root" target:self] ?: @[];
}
@end
