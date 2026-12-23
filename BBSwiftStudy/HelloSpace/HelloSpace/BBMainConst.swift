//
//  BBMainConst.swift
//  HelloSpace
//
//  Created by Heyrix@GMail.com on 2016-06-07.
//  Copyright © 2016 HiX Studio. All rights reserved.
//

import Foundation

enum BBWorkTitleKey: Int {
    case home;
    case discover;
    case about;
    case hot;
    case solor;
    
    func show() -> String {
        switch (self) {
        case .home:     return "首页";
        case .discover: return "发现";
        case .about:    return "我的";
        case .hot:      return "热榜";
        case .solor:    return "Solor";
        default:        fatalError();
        }
    }
}
