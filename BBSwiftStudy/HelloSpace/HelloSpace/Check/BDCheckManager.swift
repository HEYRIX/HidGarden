//
//  BDCheckManager.swift
//  HelloSpace
//
//  Created by Heyrix@GMail.com on 2016-06-07.
//  Copyright © 2016 HiX Studio. All rights reserved.
//

import UIKit

@objc(BDCheckManager) public
class BDCheckManager: NSObject
{
    @objc public static func trySample() -> Void {
        self.tryNativeSample();
        // self.tryCrashSample();
    }
    
    @objc public static func tryNativeSample() -> Void {
        //BDNativeManager.tryNativeSample();
    }
    
    @objc public static func tryCrashSample() -> Void {
        // BDCheckCrashManager.tryCrashSample();
    }
}
