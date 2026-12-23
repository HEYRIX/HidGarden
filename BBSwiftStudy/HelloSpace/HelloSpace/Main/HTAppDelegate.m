//
//  HTAppDelegate.m
//  HelloCode
//
//  Created by Heyrix@GMail.com on 2016-05-29.
//  Copyright © 2016 HiX Studio. All rights reserved.
//
#import "HTAppDelegate.h"
//#import "HTAppController.h"
//#import <SharedComponent/BDSharedComponent.h>
//#import <SharedComponent/SharedComponent-Swift.h>
#import "HelloSpace-Swift.h"
#import <SharedKit/SharedKit-Swift.h>
//@UIApplicationMain
@interface HTAppDelegate ()
@end

@implementation HTAppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    // Override point for customization after application launch.
    //self.window.rootViewController = [HTAppController fetchEntryController];
    //[self handleChecker];
    // 自定义的全局样式渲染
    //[QDCommonUI renderGlobalAppearances];
    
    // 预加载QQ表情，避免第一次使用时卡顿
    //dispatch_async(dispatch_get_global_queue(0, 0), ^{
        //[QDUIHelper qmuiEmotions];
    //});
    
    // UI Style
    self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    //[self createTabBarController];
    //UIViewController *vc = [[HTAppController alloc] init];
    UIViewController *rootVC = [BBAppController initController];
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:rootVC];
    self.window.rootViewController = nav;
    // Start Animation
    //[self startLaunchingAnimation];
    [BDSharedManager start];
    
    //[BDBizManager startBizCode];
    //[BDBizManager2 startBizCode];
    //[BDSocialManager handleSocialInitialContext];
    
    return YES;
}

- (void)applicationWillResignActive:(UIApplication *)application {
    // Sent when the application is about to move from active to inactive state. This can occur for certain types of temporary interruptions (such as an incoming phone call or SMS message) or when the user quits the application and it begins the transition to the background state.
    // Use this method to pause ongoing tasks, disable timers, and throttle down OpenGL ES frame rates. Games should use this method to pause the game.
}

- (void)applicationDidEnterBackground:(UIApplication *)application {
    // Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later.
    // If your application supports background execution, this method is called instead of applicationWillTerminate: when the user quits.
    
    // Play a muted music, avoiding be killed by System.
    //[[MMPDeepSleepPreventer sharedSingleton] startPreventSleep];
}

- (void)applicationWillEnterForeground:(UIApplication *)application {
    // Called as part of the transition from the background to the inactive state; here you can undo many of the changes made on entering the background.
}

- (void)applicationDidBecomeActive:(UIApplication *)application {
    // Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
}

- (void)applicationWillTerminate:(UIApplication *)application {
    // Called when the application is about to terminate. Save data if appropriate. See also applicationDidEnterBackground:.
}

- (void)application:(UIApplication *)application handleEventsForBackgroundURLSession:(NSString *)identifier completionHandler:(void (^)(void))completionHandler {
}

#pragma mark - UI

//- (void)createTabBarController
//{
//    QDTabBarViewController *tabBarViewController = [[QDTabBarViewController alloc] init];
//    
//    // QMUIKit
//    QDUIKitViewController *uikitViewController = [[QDUIKitViewController alloc] init];
//    uikitViewController.hidesBottomBarWhenPushed = NO;
//    QDNavigationController *uikitNavController = [[QDNavigationController alloc] initWithRootViewController:uikitViewController];
//    uikitNavController.tabBarItem = [QDUIHelper tabBarItemWithTitle:@"QMUIKit" image:[UIImageMake(@"icon_tabbar_uikit") imageWithRenderingMode: UIImageRenderingModeAlwaysOriginal] selectedImage: UIImageMake(@"icon_tabbar_uikit_selected") tag:0];
//    AddAccessibilityHint(uikitNavController.tabBarItem, @"展示一系列对系统原生控件的拓展的能力");
//    
//    // UIComponents
//    QDComponentsViewController *componentViewController = [[QDComponentsViewController alloc] init];
//    componentViewController.hidesBottomBarWhenPushed = NO;
//    QDNavigationController *componentNavController = [[QDNavigationController alloc] initWithRootViewController:componentViewController];
//    componentNavController.tabBarItem = [QDUIHelper tabBarItemWithTitle:@"Components" image:[UIImageMake(@"icon_tabbar_component") imageWithRenderingMode: UIImageRenderingModeAlwaysOriginal] selectedImage: UIImageMake(@"icon_tabbar_component_selected") tag:1];
//    AddAccessibilityHint(componentNavController.tabBarItem, @"展示 QMUI 自己的组件库");
//    
//    // Lab
//    QDLabViewController *labViewController = [[QDLabViewController alloc] init];
//    labViewController.hidesBottomBarWhenPushed = NO;
//    QDNavigationController *labNavController = [[QDNavigationController alloc] initWithRootViewController:labViewController];
//    labNavController.tabBarItem = [QDUIHelper tabBarItemWithTitle:@"Lab" image:[UIImageMake(@"icon_tabbar_lab") imageWithRenderingMode: UIImageRenderingModeAlwaysOriginal] selectedImage: UIImageMake(@"icon_tabbar_lab_selected") tag:2];
//    AddAccessibilityHint(labNavController.tabBarItem, @"集合一些非正式但可能很有用的小功能");
//    
//    // window root controller
//    tabBarViewController.viewControllers = @[uikitNavController, componentNavController, labNavController];
//    self.window.rootViewController = tabBarViewController;
//    [self.window makeKeyAndVisible];
//}

- (void)startLaunchingAnimation {
    UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
    UIView *launchScreenView = [[NSBundle mainBundle] loadNibNamed:@"LaunchScreen" owner:self options:nil].firstObject;
    launchScreenView.frame = window.bounds;
    [window addSubview:launchScreenView];
    
    UIImageView *backgroundImageView = launchScreenView.subviews[0];
    backgroundImageView.clipsToBounds = YES;
    
    UIImageView *logoImageView = launchScreenView.subviews[1];
    UILabel *copyrightLabel = launchScreenView.subviews.lastObject;
    
    UIView *maskView = [[UIView alloc] initWithFrame:launchScreenView.bounds];
    maskView.backgroundColor = UIColor.whiteColor;// UIColorWhite;
    [launchScreenView insertSubview:maskView belowSubview:backgroundImageView];
    
    [launchScreenView layoutIfNeeded];
    
    // [launchScreenView.constraints enumerateObjectsUsingBlock:^(__kindof NSLayoutConstraint * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
    //    if ([obj.identifier isEqualToString:@"bottomAlign"]) {
    //            obj.active = NO;
    //            [NSLayoutConstraint constraintWithItem:backgroundImageView attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationEqual toItem:launchScreenView attribute:NSLayoutAttributeTop multiplier:1 constant:NavigationContentTop].active = YES;
    //            *stop = YES;
    //    }
    // }];
    
    [UIView animateWithDuration:.15 delay:0.9 options:QMUIViewAnimationOptionsCurveOut animations:^{
        [launchScreenView layoutIfNeeded];
        logoImageView.alpha = 0.0;
        copyrightLabel.alpha = 0;
    } completion:nil];
    [UIView animateWithDuration:1.2 delay:0.9 options: UIViewAnimationOptionCurveEaseOut animations:^{
        maskView.alpha = 0;
        backgroundImageView.alpha = 0;
    } completion:^(BOOL finished) {
        [launchScreenView removeFromSuperview];
    }];
}

#pragma mark - Checker

- (void)handleChecker {
    [BDDevModeManager2 showUpdateRate];
}

@end
