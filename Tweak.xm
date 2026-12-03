#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <CoreFoundation/CoreFoundation.h>
#import <objc/message.h>

static NSString * const SGDomain = @"com.codex.siriglow";
@class SGIslandView;
static SGIslandView *sgIsland;
static UIWindow *sgOverlayWindow;
static CAGradientLayer *sgGlow;
static BOOL sgAssistantActive = NO;
static BOOL sgHookAssistantActive = NO;
static BOOL sgEnabled = YES;

@interface SGIslandView : UIView
@end

@interface SGOverlayWindow : UIWindow
@end

@implementation SGOverlayWindow
- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    return nil; // Siri'nin altındaki dokunmaları engelleme.
}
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
    if (!sgIsland || !sgOverlayWindow) return;
    BOOL show = visible && sgEnabled;
    if (show) sgOverlayWindow.hidden = NO;
    [UIView animateWithDuration:show ? 0.38 : 0.22
                          delay:0
         usingSpringWithDamping:0.78
          initialSpringVelocity:0.35
                        options:UIViewAnimationOptionBeginFromCurrentState | UIViewAnimationOptionAllowUserInteraction
                     animations:^{
        sgIsland.alpha = show ? 1.0 : 0.0;
        sgIsland.transform = show ? CGAffineTransformIdentity : CGAffineTransformMakeScale(0.72, 0.72);
    } completion:^(BOOL finished) {
        if (finished && !show) sgOverlayWindow.hidden = YES;
    }];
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
    BOOL newEnabled = value ? [(__bridge id)value boolValue] : YES;
    if (value) CFRelease(value);
    if (newEnabled != sgEnabled) {
        sgEnabled = newEnabled;
        SGSetVisible(sgAssistantActive);
        // Apply the setting immediately if Siri is already open.
        for (UIWindow *window in [UIApplication sharedApplication].windows) {
            NSMutableArray<UIView *> *pending = [NSMutableArray arrayWithObject:window];
            while (pending.count) {
                UIView *view = pending.lastObject;
                [pending removeLastObject];
                NSString *name = NSStringFromClass(view.class);
                if ([name isEqualToString:@"SUICFlamesView"] || [name isEqualToString:@"SiriUIFlamesView"])
                    view.alpha = sgEnabled ? 0.0 : 1.0;
                [pending addObjectsFromArray:view.subviews];
            }
        }
    }
}

// Replace the old Siri flame/orb while leaving Siri and its answer UI active.
%group HideSUICFlames
%hook SUICFlamesView
- (void)setAlpha:(CGFloat)alpha {
    %orig(sgEnabled ? 0.0 : alpha);
}
%end
%end

%group HideSiriUIFlames
%hook SiriUIFlamesView
- (void)setAlpha:(CGFloat)alpha {
    %orig(sgEnabled ? 0.0 : alpha);
}
%end
%end

static void SGStyleSiriBackground(UIViewController *controller) {
    if (!controller.isViewLoaded) return;
    controller.view.backgroundColor = UIColor.clearColor;
    controller.view.opaque = NO;
    for (UIView *subview in controller.view.subviews) {
        if ([subview isKindOfClass:[UIVisualEffectView class]])
            subview.alpha = sgEnabled ? 0.0 : 1.0;
    }
}

// Remove the legacy full-screen blur/backdrop, but leave Siri's response
// views in place. The new island is rendered in the separate overlay window.
%group SiriBackgroundPresentation
%hook SiriUIBackgroundBlurViewController
- (void)viewWillAppear:(BOOL)animated {
    %orig;
    SGStyleSiriBackground(self);
}
- (void)viewDidAppear:(BOOL)animated {
    %orig;
    SGStyleSiriBackground(self);
}
%end
%end

// iOS 12 reports Siri visibility through this class method. Polling avoids
// relying on activation selectors that moved between SpringBoard releases.
static BOOL SGReadAssistantActive(void) {
    Class assistant = NSClassFromString(@"SBAssistantController");
    if (!assistant) return NO;
    SEL selector = NSSelectorFromString(@"isAssistantVisible");
    if (![assistant respondsToSelector:selector]) selector = NSSelectorFromString(@"isVisible");
    if (![assistant respondsToSelector:selector]) return NO;
    return ((BOOL (*)(id, SEL))objc_msgSend)(assistant, selector);
}

static BOOL SGHideNativeFlames(void) {
    BOOL found = NO;
    for (UIWindow *window in [UIApplication sharedApplication].windows) {
        NSMutableArray<UIView *> *pending = [NSMutableArray arrayWithObject:window];
        while (pending.count) {
            UIView *view = pending.lastObject;
            [pending removeLastObject];
            NSString *name = NSStringFromClass(view.class);
            BOOL isSiriOrb = [name isEqualToString:@"SUICFlamesView"] || [name isEqualToString:@"SiriUIFlamesView"];
            if (isSiriOrb) {
                found = YES;
                if (sgEnabled) view.alpha = 0.0;
            }
            [pending addObjectsFromArray:view.subviews];
        }
    }
    return found;
}

static void SGUpdateAssistantState(void) {
    BOOL active = SGReadAssistantActive() || sgHookAssistantActive;
    // Some iOS 12 builds create the orb after SpringBoard starts; detect and
    // hide it here as well as through the early Logos hooks above.
    SGHideNativeFlames();
    if (active != sgAssistantActive) {
        sgAssistantActive = active;
        SGSetVisible(active);
    }
}

// Catch the iOS 12 hardware-button activation path directly as a backup to
// visibility polling. Siri can also be started by voice; polling covers that.
%hook SBAssistantController
- (void)handleSiriButtonDownEventFromSource:(int)source activationEvent:(int)event {
    %orig;
    dispatch_async(dispatch_get_main_queue(), ^{
        sgHookAssistantActive = YES;
        sgAssistantActive = YES;
        SGSetVisible(YES);
    });
}

- (void)dismissPluginForEvent:(int)event {
    %orig;
    sgHookAssistantActive = NO;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.35 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{ SGUpdateAssistantState(); });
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
        sgOverlayWindow = [[SGOverlayWindow alloc] initWithFrame:window.bounds];
        sgOverlayWindow.windowLevel = UIWindowLevelAlert + 1;
        sgOverlayWindow.backgroundColor = UIColor.clearColor;
        sgOverlayWindow.userInteractionEnabled = NO;
        sgOverlayWindow.hidden = YES;
        sgIsland = [[SGIslandView alloc] initWithFrame:CGRectMake((window.bounds.size.width-width)/2.0, top, width, 102.0)];
        sgIsland.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleRightMargin;
        [sgOverlayWindow addSubview:sgIsland];
        SGRefreshEnabled();
        // Ayar anahtarını ve Siri durumunu yeniden başlatma gerektirmeden izle.
        [NSTimer scheduledTimerWithTimeInterval:0.35 repeats:YES block:^(NSTimer *timer) {
            SGRefreshEnabled();
            SGUpdateAssistantState();
        }];
    });
}
%end

%ctor {
    if ([NSBundle.mainBundle.bundleIdentifier isEqualToString:@"com.apple.springboard"]) {
        %init;
        if (NSClassFromString(@"SUICFlamesView")) %init(HideSUICFlames);
        if (NSClassFromString(@"SiriUIFlamesView")) %init(HideSiriUIFlames);
        if (NSClassFromString(@"SiriUIBackgroundBlurViewController")) %init(SiriBackgroundPresentation);
    }
}
