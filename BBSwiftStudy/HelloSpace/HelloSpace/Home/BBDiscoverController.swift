//
//  BBDiscoverController.swift
//  HelloSpace
//
//  Created by Heyrix@GMail.com on 2016-01-28.
//  Copyright © 2016 HiX Studio. All rights reserved.
//

import UIKit
import SharedKit

@objc
class BBDiscoverController: BDSharedControllerBase2
{
    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = BBWorkTitleKey.discover.show();
        self.view.backgroundColor = UIColor.white;
    }
}
