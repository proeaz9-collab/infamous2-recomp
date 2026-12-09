#import <QuartzCore/CAMetalLayer.h>
#import <UIKit/UIKit.h>

#include "rsx_metal_backend.h"

// There is no guest address space in the standalone renderer check.
u8* vm_base = NULL;
u32 ppu_vm_size = 0;

@interface IF2MetalView : UIView
@end

@implementation IF2MetalView
+ (Class)layerClass { return CAMetalLayer.class; }
@end

@interface IF2MetalController : UIViewController
@end

@implementation IF2MetalController {
    BOOL started_;
}

- (void)loadView {
    self.view = [[IF2MetalView alloc] initWithFrame:CGRectZero];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    if (started_) return;
    started_ = YES;

    rsx_metal_backend_set_ios_layer((CAMetalLayer*)self.view.layer);
    const BOOL ready = rsx_metal_backend_init(1280, 720, "RSX Metal Check") == 0;
    if (ready) {
        rsx_metal_backend_present();
    } else {
        rsx_metal_backend_shutdown();
    }

    UILabel* status = [[UILabel alloc] initWithFrame:CGRectZero];
    status.translatesAutoresizingMaskIntoConstraints = NO;
    status.text = ready ? @"RSX Metal backend initialized" : @"RSX Metal initialization failed";
    status.textColor = UIColor.whiteColor;
    status.textAlignment = NSTextAlignmentCenter;
    status.numberOfLines = 0;
    [self.view addSubview:status];
    UILayoutGuide* safe = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [status.centerXAnchor constraintEqualToAnchor:safe.centerXAnchor],
        [status.centerYAnchor constraintEqualToAnchor:safe.centerYAnchor],
        [status.leadingAnchor constraintGreaterThanOrEqualToAnchor:safe.leadingAnchor constant:16],
        [status.trailingAnchor constraintLessThanOrEqualToAnchor:safe.trailingAnchor constant:-16]
    ]];
}
@end

@interface IF2MetalAppDelegate : UIResponder <UIApplicationDelegate>
@property(nonatomic, strong) UIWindow* window;
@end

@implementation IF2MetalAppDelegate
- (BOOL)application:(UIApplication*)application didFinishLaunchingWithOptions:(NSDictionary*)options {
    (void)application;
    (void)options;
    self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    self.window.rootViewController = [IF2MetalController new];
    [self.window makeKeyAndVisible];
    return YES;
}
@end

int main(int argc, char** argv) {
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, NSStringFromClass(IF2MetalAppDelegate.class));
    }
}
