//
//  BDCheckCrashSample.m
//  HelloSpace
//
//  Created by Heyrix@GMail.com on 2016-06-07.
//  Copyright © 2016 HiX Studio. All rights reserved.
//

#import "BDCheckManager+Crash.h"
#import "signal.h"
#include <vector>
using namespace std;

class BDNativeSolution {
public:
    vector<vector<int>> generate(int numRows) {
        if (numRows <= 0) { return vector<vector<int>>(); }
        vector<vector<int>> ret;
        // [0, 2)
        
//            for (int i = 0; i < numRows; ++i) {
//                vector<int> item = vector<int>(i+1, 1);
//                ret.push_back(item);
//            }
        
        // [2, numRows)
        
            for (int i = 0; i < numRows; ++i) {
                vector<int> last;
                if (i > 1) {
                    last = ret[i-1];
                } else {
                    last = vector<int>(i+1, 1);
                    continue;;
                }

                vector<int> item;
                for (int j = 0; j < numRows; ++j) {
                    int lVal = (j >= 1) ? last[j-1] : 0;
                    int rVal = (j < last.size()) ? last[j] : 0;
                    // printf("left %d, right %d", lVal, rVal);
                    item.push_back(lVal + rVal);
                }
                ret.push_back(item);
            }
       
        return ret;
    }
};

//@class BDNativeSolution;
@interface BDCheckCrashManager ()

@property (nonatomic, strong) NSString *fixString;

@end

@implementation BDCheckCrashManager

#pragma mark - Life Cycle

+ (instancetype)sharedInstance
{
    static id instance = nil;
    static dispatch_once_t onceToken = 0;
    dispatch_once(&onceToken, ^{
        instance = [[self alloc] init];
    });
    return instance;
}

- (instancetype)init
{
    self = [super init];
    if (nil != self) {
    }
    return self;
}

- (void)dealloc
{
    [self handleWeakifySample];
}

#pragma mark - Crash Sample

+ (void)tryCrashSample
{    
    id newSampleObject = [[self.class alloc] init];
    HTLOG(@"===>>> Try %@", newSampleObject);
    // [self isSoBotHost];
    
    //[self tryNativeSample];
}

- (void)handleWeakifySample
{
    // Search Key: iOS dealloc weak
    // Ref
    // https://debugly.cn/2017/07/17-weakself-in-dealloc-cause-crash.html
    // https://stackoverflow.com/questions/19907616/how-can-i-reference-weak-self-in-dealloc-method
    // Crash Reproduce 100%
    __weak __typeof__(self) weakSelf = self; // This line gets a EXC_BAD_INSTRUCTION error in runtime
    weakSelf.fixString = @"";
}

- (void)handleWatchDogSample
{
    // https://developer.apple.com/documentation/xcode/addressing-watchdog-terminations
}

+ (BOOL)isSoBotHost
{
    /*
     // Issue: *** -[NSRegularExpression enumerateMatchesInString:options:range:usingBlock:]: nil argument
     // Stack
     CoreFoundation ___exceptionPreprocess  220
     libobjc.A.dylib _objc_exception_throw  60
     Foundation -[NSRegularExpression numberOfCaptureGroups]  0
     Foundation -[NSRegularExpression(NSMatching) matchesInString:options:range:]  196
     bili-universal -[NSURL(BBMall) bbmall_isSoBotHost]  196
     bili-universal -[BBMallWebBrowserViewController
     
     // Ref:
     // https://luochenxun.com/ios-bug-static-member-error-in-rctimageloader/
     // https://stackoverflow.com/questions/26172184/nsregularexpression-crash
     */
    static NSString *kBBMallSobotUrlRegrex = @"^(?:[\\w-]*\\.)*((?:sobot\\.(?:com)))$";
    NSRegularExpression *regrex = [NSRegularExpression regularExpressionWithPattern:kBBMallSobotUrlRegrex options:NSRegularExpressionCaseInsensitive error:nil];
    NSString *str = nil; // Reason is here. set nil to crash. 100%
    NSArray *matches = [regrex matchesInString:str.lowercaseString options:0 range:NSMakeRange(0, [str length])];
    if (matches.count > 0) {
        return YES;
    }
    return NO;
}

+ (void)tryCannotAddSelfAsSubViewCase
{
    // Crash
    // Search Key: Can't add self as subview
    // https://stackoverflow.com/questions/49309173/cant-add-self-as-subview-crash-with-sample-code-when-view-not-adding-itself
    // https://github.com/zeqinjie/UINavigationController-SafeTransition
    //
    // [iOS 13]: Fatal Exception: NSInvalidArgumentException Can't add self as subview ([NSCache init])
    // https://stackoverflow.com/questions/58321570/ios-13-fatal-exception-nsinvalidargumentexception-cant-add-self-as-subview
    // https://wisonlin.github.io/2014/06/01/2014-06-01-cant-add-self-as-subview/
    /*
     CoreFoundation ___exceptionPreprocess 220
     libobjc.A.dylib _objc_exception_throw 60
     CoreFoundation -[NSCache init] 0
     UIKitCore -[UIView(Internal) _addSubview:positioned:relativeTo:] 132
     UIKitCore ___53-[_UINavigationParallaxTransition animateTransition:]_block_invoke_2 1304
     UIKitCore +[UIView(Animation) performWithoutAnimation:] 104
     UIKitCore ___53-[_UINavigationParallaxTransition animateTransition:]_block_invoke 260
     UIKitCore +[UIView _performBlockDelayingTriggeringResponderEvents:forScene:] 252
     UIKitCore -[_UINavigationParallaxTransition animateTransition:] 1088
     UIKitCore -[UIPercentDrivenInteractiveTransition startInteractiveTransition:] 700
     UIKitCore -[_UINavigationInteractiveTransitionBase startInteractiveTransition:] 112
     UIKitCore ____UIViewControllerTransitioningRunCustomTransition_block_invoke_2 76
     UIKitCore +[UIInputResponderController _pinInputViewsForInputResponderController:onBehalfOfResponder:duringBlock:] 172
     UIKitCore ____UIViewControllerTransitioningRunCustomTransition_block_invoke.663 204
     UIKitCore +[UIView(Animation) _setAlongsideAnimations:toRunByEndOfBlock:] 204
     UIKitCore __UIViewControllerTransitioningRunCustomTransition 628
     UIKitCore -[UINavigationController _startCustomTransition:] 3244
     UIKitCore -[UINavigationController _startDeferredTransitionIfNeeded:] 704
     UIKitCore -[UINavigationController __viewWillLayoutSubviews] 168
     UIKitCore -[UILayoutContainerView layoutSubviews] 228 UIKitCore -[UIView(CALayerDelegate) layoutSublayersOfLayer:] 2576
     QuartzCore -[CALayer layoutSublayers] 308 QuartzCore CA::Layer::layout_if_needed(CA::Transaction*) 548
     QuartzCore CA::Layer::layout_and_display_if_needed(CA::Transaction*) 144 QuartzCore CA::Context::commit_transaction(CA::Transaction*, double, double*) 500
     QuartzCore CA::Transaction::commit() 684
     QuartzCore CA::Transaction::observer_callback(__CFRunLoopObserver*, unsigned long, void*) 96
     CoreFoundation ___CFRUNLOOP_IS_CALLING_OUT_TO_AN_OBSERVER_CALLBACK_FUNCTION__ 36
     CoreFoundation ___CFRunLoopDoObservers 572
     CoreFoundation ___CFRunLoopRun 1052
     CoreFoundation _CFRunLoopRunSpecific 600
     GraphicsServices _GSEventRunModal 164
     UIKitCore -[UIApplication _run] 1072
     UIKitCore _UIApplicationMain 168
     bili-universal _main 148
     libdyld.dylib _start 4     
     */
}

@end


