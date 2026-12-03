#import <UIKit/UIKit.h>

@interface PSListController : UIViewController
{
    NSMutableArray *_specifiers;
}
- (NSArray *)loadSpecifiersFromPlistName:(NSString *)name target:(id)target;
- (NSArray *)loadSpecifiersFromPlistName:(NSString *)name target:(id)target bundle:(NSBundle *)bundle;
@end

@interface SiriGlowPrefsController : PSListController
@end

@implementation SiriGlowPrefsController
- (NSArray *)specifiers {
    if (_specifiers) return _specifiers;
    NSBundle *bundle = [NSBundle bundleForClass:[self class]];
    NSArray *items = nil;
    SEL withBundle = @selector(loadSpecifiersFromPlistName:target:bundle:);
    if ([self respondsToSelector:withBundle]) {
        items = [self loadSpecifiersFromPlistName:@"Root" target:self bundle:bundle];
    } else {
        SEL legacy = @selector(loadSpecifiersFromPlistName:target:);
        if ([self respondsToSelector:legacy]) items = [self loadSpecifiersFromPlistName:@"Root" target:self];
    }
    _specifiers = [items mutableCopy] ?: [NSMutableArray new];
    return _specifiers;
}
@end
