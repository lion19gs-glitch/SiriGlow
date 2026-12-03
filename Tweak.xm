#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <CoreFoundation/CoreFoundation.h>

static NSString * const SGDomain = @"com.codex.siriglow";
@class SGIslandView;
static SGIslandView *sgIsland;
static CAGradientLayer *sgGlow;
static BOOL sgAssistantActive = NO;
static BOOL sgEnabled = YES;

@interface SGIslandView : UIView
@end

@implementation SGIslandView
- (instancetype)initWithFrame:(CGRect)frame {
    if ((self = [super initWithFrame:frame])) {
        self.backgroundColor = UIColor.clearColor;
        self.userInteractionEnabled = NO;
        self.layer.cornerRadius = frame.size.height / 2.0;
        self.layer.masksToBounds = YES;

        CAGradientLayer *glass = [CAGradientLayer layer];
        glass.frame = self.bounds;
        glass.cornerRadius = self.layer.cornerRadius;
        glass.colors = @[(id)[UIColor colorWithWhite:0.015 alpha:0.98].CGColor,
                         (id)[UIColor colorWithWhite:0.0 alpha:0.99].CGColor,
                         (id)[UIColor colorWithWhite:0.025 alpha:0.98].CGColor];
        glass.startPoint = CGPointMake(0.5, 0.0);
        glass.endPoint = CGPointMake(0.5, 1.0);
        [self.layer addSublayer:glass];

        sgGlow = [CAGradientLayer layer];
        CGFloat lineWidth = MIN(frame.size.width * 0.72, 190.0);
        sgGlow.frame = CGRectMake((frame.size.width-lineWidth)/2.0, frame.size.height * 0.56, lineWidth, 3.0);
        sgGlow.colors = @[(id)[UIColor colorWithRed:0.20 green:0.42 blue:1 alpha:0].CGColor,
                          (id)[UIColor colorWithRed:0.38 green:0.60 blue:1 alpha:0.95].CGColor,
                          (id)[UIColor colorWithRed:0.78 green:0.70 blue:1 alpha:1].CGColor,
                          (id)[UIColor colorWithRed:1 green:0.73 blue:0.43 alpha:0.95].CGColor,
                          (id)[UIColor colorWithRed:1 green:0.45 blue:0.23 alpha:0].CGColor];
        sgGlow.locations = @[@0, @0.24, @0.50, @0.74, @1];
        sgGlow.startPoint = CGPointMake(0, 0.5);
        sgGlow.endPoint = CGPointMake(1, 0.5);
        sgGlow.cornerRadius = 1.5;
        sgGlow.shadowColor = [UIColor colorWithRed:0.38 green:0.55 blue:1 alpha:1].CGColor;
        sgGlow.shadowRadius = 9;
        sgGlow.shadowOpacity = 0.95;
        sgGlow.shadowOffset = CGSizeZero;
        [self.layer addSublayer:sgGlow];

        self.layer.borderWidth = 0.7;
        self.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.14].CGColor;
        self.alpha = 0;
        self.transform = CGAffineTransformMakeScale(0.72, 0.72);
    }
    return self;
}
@end

static void SGSetVisible(BOOL visible) {
    if (!sgIsland) return;
    BOOL show = visible && sgEnabled;
    [UIView animateWithDuration:show ? 0.38 : 0.22
                          delay:0
         usingSpringWithDamping:0.78
          initialSpringVelocity:0.35
                        options:UIViewAnimationOptionBeginFromCurrentState | UIViewAnimationOptionAllowUserInteraction
                     animations:^{
        sgIsland.alpha = show ? 1.0 : 0.0;
        sgIsland.transform = show ? CGAffineTransformIdentity : CGAffineTransformMakeScale(0.72, 0.72);
    } completion:nil];
    if (show && ![sgGlow animationForKey:@"sg-flow"]) {
        CABasicAnimation *flow = [CABasicAnimation animationWithKeyPath:@"transform.translation.x"];
        flow.fromValue = @(-12); flow.toValue = @12; flow.duration = 1.8;
        flow.autoreverses = YES; flow.repeatCount = HUGE_VALF;
        flow.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
        [sgGlow addAnimation:flow forKey:@"sg-flow"];
        CABasicAnimation *pulse = [CABasicAnimation animationWithKeyPath:@"opacity"];
        pulse.fromValue = @0.68; pulse.toValue = @1.0; pulse.duration = 1.1;
        pulse.autoreverses = YES; pulse.repeatCount = HUGE_VALF;
        [sgGlow addAnimation:pulse forKey:@"sg-pulse"];
    } else if (!show) {
        [sgGlow removeAnimationForKey:@"sg-flow"];
        [sgGlow removeAnimationForKey:@"sg-pulse"];
    }
}

static void SGRefreshEnabled(void) {
    CFPreferencesAppSynchronize((__bridge CFStringRef)SGDomain);
    CFPropertyListRef value = CFPreferencesCopyAppValue(CFSTR("enabled"), (__bridge CFStringRef)SGDomain);
    sgEnabled = value ? [(__bridge id)value boolValue] : YES;
    if (value) CFRelease(value);
    SGSetVisible(sgAssistantActive);
}

%hook SBAssistantController
- (void)activateAssistantWithOptions:(id)options {
    %orig;
    sgAssistantActive = YES;
    SGSetVisible(YES);
}
- (void)deactivateAssistant {
    %orig;
    sgAssistantActive = NO;
    SGSetVisible(NO);
}
%end

%hook SpringBoard
- (void)applicationDidFinishLaunching:(id)application {
    %orig;
    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindow *window = [UIApplication sharedApplication].keyWindow;
        if (!window) for (UIWindow *candidate in [UIApplication sharedApplication].windows)
            if (candidate.windowLevel == UIWindowLevelNormal) { window = candidate; break; }
        if (!window || sgIsland) return;
        CGFloat width = MIN(window.bounds.size.width * 0.62, 300.0);
        width = MAX(width, 190.0);
        CGFloat top = 30.0;
        if (@available(iOS 11.0, *)) top += window.safeAreaInsets.top;
        sgIsland = [[SGIslandView alloc] initWithFrame:CGRectMake((window.bounds.size.width-width)/2.0, top, width, 102.0)];
        sgIsland.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleRightMargin;
        [window addSubview:sgIsland];
        SGRefreshEnabled();
        // Settings değişikliklerini SpringBoard yeniden başlatmadan uygula.
        [NSTimer scheduledTimerWithTimeInterval:0.6 repeats:YES block:^(NSTimer *timer) { SGRefreshEnabled(); }];
    });
}
%end

%ctor {
    if ([NSBundle.mainBundle.bundleIdentifier isEqualToString:@"com.apple.springboard"]) %init;
}
