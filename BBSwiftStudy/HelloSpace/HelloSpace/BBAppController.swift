//
//  BBAppController.swift
//  HelloSpace
//
//  Created by Heyrix@GMail.com on 2016-06-07.
//  Copyright © 2016 HiX Studio. All rights reserved.
//

import UIKit
import SharedKit

@objc public
class BBAppController: BDSharedControllerBase2 {
    public override func viewDidLoad() {
        super.viewDidLoad();
        self.title = "";
        self.view.backgroundColor = .white;
        self.initAll();
    }

    private func initAll() {
        let tabBarController = UITabBarController.init();
        tabBarController.view.backgroundColor = .white;
        
        let vc1 = BDHomeController.init();
        vc1.title = BBWorkTitleKey.home.show();
        tabBarController.addOrUpdateController(vc1, barImages: [], isNavEnabled: true, isHidePush: true);
        //vc1.title = ""; // Keep tab label, remove header title
        
        let vc2 = BDHotController.init();
        vc2.title = BBWorkTitleKey.hot.show();
        tabBarController.addOrUpdateController(vc2, barImages: [], isNavEnabled: true, isHidePush: true);
        
        let vc3 = BBDiscoverController.init();
        vc3.title = BBWorkTitleKey.discover.show();
        tabBarController.addOrUpdateController(vc3, barImages: [], isNavEnabled: true, isHidePush: true);
        
        let vc4 = BDAboutController.init();
        vc4.title = BBWorkTitleKey.about.show();
        tabBarController.addOrUpdateController(vc4, barImages: [], isNavEnabled: true, isHidePush: true);
        
        self.addChild(tabBarController);
        self.view.addSubview(tabBarController.view);
        tabBarController.selectedIndex = 0;
    }

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated);
        #if DEBUG
        self.autoEnterSolarForDebugIfNeeded();
        #endif
    }

    #if DEBUG
    /// 自动化测试钩子: 启动参数 -BDSolarAutoEnterAR / -BDSolarAutoEnterVR 时自动进入对应模式
    private func autoEnterSolarForDebugIfNeeded() -> Void {
        let args = ProcessInfo.processInfo.arguments;
        guard args.contains("-BDSolarAutoEnterAR") || args.contains("-BDSolarAutoEnterVR") else { return };
        let mode: BDSharedRunnerCode = args.contains("-BDSolarAutoEnterVR") ? .solarVirtualRealityMode : .solarAugmentedRealityMode;
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            guard let tab = self.children.first as? UITabBarController else { return };
            tab.selectedIndex = 1; // Hot 页
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                let based = (tab.selectedViewController as? UINavigationController)?.topViewController ?? tab.selectedViewController ?? self;
                BDSharedRunner.showController(mode, onBasedController: based);
            }
        }
    }
    #endif

    /**
    获取首个页面的Controller。
    @return 经过内部处理过的首个Controller。
    */
    @objc public static func initController() -> UIViewController {
        return BBAppController.init();
    }
}

extension UITabBarController {
    func addOrUpdateController(_ vc: UIViewController, barImages: [String], isNavEnabled: Bool, isHidePush: Bool) {
        var hController: UIViewController = vc;
        if (isNavEnabled) {
            let navController = vc.navigationController ?? UINavigationController.init(rootViewController: vc);
            navController.isNavigationBarHidden = true;
            //baseController.addChild(navController);
            hController = navController;
        }
        
        // if (barImages.count >= 1) {
        //     hController.tabBarItem.image = UIImage(named: barImages[0]); // Default Image
        // }
        let defImage = (barImages.count >= 1) ? UIImage(named: barImages[0]) : nil;
        // if (barImages.count >= 2) {
        //     hController.tabBarItem.selectedImage = UIImage(named: barImages[1]); // Selected Image
        // }
        let selImage = (barImages.count >= 2) ? UIImage(named: barImages[1]) : nil;
        hController.tabBarItem = UITabBarItem(title: vc.title, image: defImage, selectedImage: selImage);
        //hController.tabBarItem.title = vc.title;
        hController.hidesBottomBarWhenPushed = isHidePush;
        //vc.view.backgroundColor = UIColor.white;
        self.addChild(hController);
        self.tabBarItem = hController.tabBarItem;
    }
}
