//
//  BDCheckManager+Sample.swift
//  HelloSpace
//
//  Created by Heyrix@GMail.com on 2016-06-03.
//  Copyright © 2016 HiX Studio. All rights reserved.
//

import Foundation
import SharedKit

// MARK: - BBNetClassObject1

@objc class BBNetClassObject1: NSObject, Codable {
    @objc var name: String?
    @objc var num: Int = 0
    @objc var siteArray: [String]?
    @objc var type1: String?
    @objc var type2Dict: [String: String]?

    enum CodingKeys: String, CodingKey {
        case name, num
        case siteArray = "site"
        case type1
        case type2Dict = "type2"
    }
}

// MARK: - BDCheckSampleManager

@objc public class BDCheckSampleManager: NSObject {

    // MARK: - Life Cycle

    @objc public static let sharedInstance: BDCheckSampleManager = {
        return BDCheckSampleManager()
    }()

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Checker

    @objc public static func runChecker() {
        // facebook api: https://api.github.com/users/facebook
    }

    @objc public static func checkGotoAppleStore() {
        let urlStr = "https://buy.itunes.apple.com/WebObjects/MZFinance.woa/wa/redeemLandingPage?code=RWAPJ7XLTHN7"
        guard let url = URL(string: urlStr) else { return }
        if #available(iOS 10.0, *) {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        } else {
            UIApplication.shared.openURL(url)
        }
    }

    @objc public static func checkAppRelative() {
        if let appIconPath = BDAppUtils.fetchAppIconPath() as String? {
            print("[BDCheckManager+Sample] appIconPath: \(appIconPath)")
        }
        if let appIconImage = BDAppUtils.fetchAppIconImage() {
            print("[BDCheckManager+Sample] appIconImage: \(appIconImage)")
        }
    }

    // MARK: - DMS work flow

    @objc public static func checkSharedSpaceCode() {
        runChecker()
    }

    @objc public static func doSomeNetworkWorkWithProgress() {
        let url = "https://support.apple.com/library/APPLE/APPLECARE_ALLGEOS/HT1425/sample_iPod.m4v.zip"
        let task = BDSharedObject.initObject(url, sceneModule: "Check")
        task.httpMethod = BDNetConst.httpGet
        task.httpURL = url
        task.needCache = true
    }

    // MARK: - Net Context

    @objc public static func checkNetContext() {
        checkNetContext2()
    }

    @objc public static func checkNetContext2() {
        // Request 1: Single object JSON
        let taskKey = "task_net_context_JSON_data_entity"
        let url = "https://run.mocky.io/v3/2212c60d-ec4c-456c-a0b9-3f3381dfe1cf"
        let task = BDSharedObject.initObject(taskKey, sceneModule: "NetCheck")
        task.httpURL = url
        task.httpMethod = BDNetConst.httpGet
        task.needCache = true

        BDNetManager.handleNetSpaceObjectAsync(task, withNetCompletedCallBack: { taskObject, errObject in
            if let error = errObject {
                print("[CheckCode] Error: \(error)")
                return
            }

            // Parse as dictionary via BDSharedUtils
            if let data = taskObject.dataContent,
               let dict = BDSharedUtils.fetchClassObject(with: data, for: NSDictionary.self) as? NSDictionary {
                print("[CheckCode] Check AFNetworking Request Successfully: \(dict)")
            }

            // Parse via Codable (equivalent to toCreatedClassObjectWithDataEntity:)
            if let data = taskObject.dataContent {
                let decoder = JSONDecoder()
                if let datObject1 = try? decoder.decode(BBNetClassObject1.self, from: data) {
                    if let jsonData = try? JSONSerialization.data(withJSONObject: datObject1.dictionary ?? [:], options: .prettyPrinted),
                       let jsonString = String(data: jsonData, encoding: .utf8) {
                        print("[CheckCode] datObject1::[Codable]: \(jsonString)")
                    }
                }
            }

            // Parse via BDSharedUtils (strips NSNull)
            if let data = taskObject.dataContent,
               let datObject2 = BDSharedUtils.fetchClassObject(with: data, for: BBNetClassObject1.self) as? BBNetClassObject1 {
                print("[CheckCode] datObject2::[Rmv NSNull]: \(datObject2)")
            }
        }, andNetProgressCallBack: { _, _ in })

        // Request 2: Array JSON
        let taskKey2 = "task_net_context_JSON_data_entity222"
        let url2 = "https://run.mocky.io/v3/bf2b4fc5-83c2-4360-9c75-41c4901b8faa"
        let task2 = BDSharedObject.initObject(taskKey2, sceneModule: "NetCheck")
        task2.httpURL = url2
        task2.httpMethod = BDNetConst.httpGet
        task2.needCache = true

        BDNetManager.handleNetSpaceObjectAsync(task2, withNetCompletedCallBack: { taskObject, errObject in
            if let error = errObject {
                print("[CheckCode] Error: \(error)")
                return
            }

            if let data = taskObject.dataContent,
               let dict = BDSharedUtils.fetchClassObject(with: data, for: NSDictionary.self) as? NSDictionary {
                print("[CheckCode] Check AFNetworking Request Successfully: \(dict)")
            }

            if let data = taskObject.dataContent {
                let decoder = JSONDecoder()
                if let datObject1 = try? decoder.decode(BBNetClassObject1.self, from: data) {
                    if let jsonData = try? JSONSerialization.data(withJSONObject: datObject1.dictionary ?? [:], options: .prettyPrinted),
                       let jsonString = String(data: jsonData, encoding: .utf8) {
                        print("[CheckCode] datObject1::[Codable]: \(jsonString)")
                    }
                }
            }

            if let data = taskObject.dataContent,
               let datObjectArray2 = BDSharedUtils.fetchClassObject(with: data, for: BBNetClassObject1.self) as? BBNetClassObject1 {
                print("[CheckCode] datObject2::[Rmv NSNull]: \(datObjectArray2)")
            }
        }, andNetProgressCallBack: { _, _ in })
    }

    private static let _mediaPathArray: [String] = {
        [
            // Local Media
            BDSharedUtils.fetchAssetPath(inBundle: BDSharedConstant.kBDSharedBundleTitle, withAssetTitle: "/testOnly/test_video_01.mp4") ?? "",
            BDSharedUtils.fetchAssetPath(inBundle: BDSharedConstant.kBDSharedBundleTitle, withAssetTitle: "/testOnly/test_video_02.mp4") ?? "",
            // Online Media
            "http://yxfile.idealsee.com/9f6f64aca98f90b91d260555d3b41b97_mp4.mp4",
            "http://aliuwmp3.changba.com/userdata/video/3B1DDE764577E0529C33DC5901307461.mp4",
            "http://qiniuuwmp3.changba.com/941946870.mp4",
            "http://lzaiuw.changba.com/userdata/video/940071102.mp4",
            "http://aliuwmp3.changba.com/userdata/video/45F6BD5E445E4C029C33DC5901307461.mp4",
            "http://www.crowncake.cn:18080/wav/no.9.mp4",
            "http://www.crowncake.cn:18080/wav/day_by_day.mp4",
            "http://www.crowncake.cn:18080/wav/Lovey_Dovey.mp4",
            "http://www.crowncake.cn:18080/wav/ganghaoyujianni.mp4",
            "http://7xplva.com2.z0.glb.qiniucdn.com/%E5%BA%8F%E5%88%97%2002_1.mp4",
            "http://group.file.dachentech.com.cn/o_1bjrg7i8p40211ad4si1b94c4o4s",
            "https://video.uning.tv/b8d3c6c8-26e3-11e6-96db-008cfae40bc8/film/6456e3cd-1954-47d3-b7f9-8ca15b1d0227.mp4?s=53760559",
            "http://mov.bn.netease.com/open-movie/nos/mp4/2015/03/25/SAKKKQR8I_sd.mp4",
            "http://cache.utovr.com/201508270528174780.m3u8",
            // VR Video
            BDSharedUtils.fetchAssetPath(inBundle: BDSharedConstant.kBDSharedBundleTitle, withAssetTitle: "/testOnly/google-help-vr.mp4") ?? "",
        ]
    }()

    @objc public static func fetchMediaPathArray() -> [String] {
        return _mediaPathArray
    }
}

// MARK: - BBNetClassObject1 + Helpers

private extension BBNetClassObject1 {
    var dictionary: [String: Any]? {
        guard let data = try? JSONEncoder().encode(self),
              let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }
        return dict
    }
}
