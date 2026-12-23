//
//  Use this file to import your target's public headers that you would like to expose to Swift.
//

#ifndef HelloSpace_Bridging_Header_h
#define HelloSpace_Bridging_Header_h

    // Working for Swift Invoke, @2020-01-01
    // Ref. https://developer.apple.com/documentation/swift/imported_c_and_objective-c_apis/importing_objective-c_into_swift
    #ifdef __OBJC__
        #import <SharedKit/BDSharedKit.h>
        //#import <SharedControl/SharedControl.h>
        //#import <SharedPlayer/SharedPlayer.h>
        //#import <SharedComponent/BDSharedComponent.h>
        #import "BDCheckManager+Crash.h"
        // Migrated to Swift: Check/BDCheckManager+Sample.swift
        //#import "BDCheckController.h"
    #endif

//#import <SharedKit/SharedKit-Swift.h>
//#import <SharedComponent/SharedComponent-Swift.h>

#endif /* HelloSpace_Bridging_Header_h */
