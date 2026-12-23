//
//  BDAboutController.swift
//  DailyTV
//
//  Created by Heyrix@GMail.com on 2011-08-09.
//  Copyright (c) 2011 HiX Studio. All rights reserved.
//

import Foundation;
import UIKit;
import SharedKit

@objc
public class BDAboutController: BDSharedControllerBase2 {
    // MARK: - Life Cycle
    public override func viewDidLoad() {
        super.viewDidLoad();
        self.view.backgroundColor = UIColor.white;
        self.title = BBWorkTitleKey.about.show();
        self.initAll();
    }
    
    private func initAll() -> Void {
        let xOffset: CGFloat = 8.0, totalSize:CGSize = self.view.bounds.size;
        let buttonWidth: CGFloat = (totalSize.width - xOffset * 2), buttonHeight: CGFloat = 60.0;
        var yOffset: CGFloat = 100.0;        
        
        let btButton = UIButton.initButton(onTarget: self, withAction: #selector(onBtButtonClicked));
        btButton.frame = CGRect.init(x: xOffset, y: yOffset, width: buttonWidth, height: buttonHeight);
        btButton.setTitle("BtStar", for: .normal);
        btButton.backgroundColor = .darkGray;
        self.view.addSubview(btButton);
        
        yOffset += 70.0;
        let checkButton = UIButton.initButton(onTarget: self, withAction: #selector(onCheckModeButtonClicked));
        checkButton.frame = CGRect.init(x: xOffset, y: yOffset, width: buttonWidth, height: buttonHeight);
        checkButton.setTitle("Check Mode", for: .normal);
        checkButton.backgroundColor = .darkGray;
        self.view.addSubview(checkButton);
        
        yOffset += 70.0;
        let connectivityButton = UIButton.initButton(onTarget: self, withAction: #selector(onConnectivityTestButtonClicked));
        connectivityButton.frame = CGRect.init(x: xOffset, y: yOffset, width: buttonWidth, height: buttonHeight);
        connectivityButton.setTitle("Infra Test", for: .normal);
        connectivityButton.backgroundColor = .darkGray;
        self.view.addSubview(connectivityButton);

        yOffset += 70.0;
        let heartRateButton = UIButton.initButton(onTarget: self, withAction: #selector(onHeartRateButtonClicked));
        heartRateButton.frame = CGRect.init(x: xOffset, y: yOffset, width: buttonWidth, height: buttonHeight);
        heartRateButton.setTitle("心率悬浮", for: .normal);
        heartRateButton.backgroundColor = .darkGray;
        self.view.addSubview(heartRateButton);

        yOffset += 70.0;
        let httpServerButton = UIButton.initButton(onTarget: self, withAction: #selector(onHttpServerTestButtonClicked));
        httpServerButton.frame = CGRect.init(x: xOffset, y: yOffset, width: buttonWidth, height: buttonHeight);
        httpServerButton.setTitle("HttpServer", for: .normal);
        httpServerButton.backgroundColor = .darkGray;
        self.view.addSubview(httpServerButton);
        
        yOffset += 70.0;
        let showButton = UIButton.initButton(onTarget: self, withAction: #selector(onShowModeButtonClicked));
        showButton.frame = CGRect.init(x: xOffset, y: yOffset, width: buttonWidth, height: buttonHeight);
        showButton.setTitle("Show Mode", for: .normal);
        showButton.backgroundColor = .darkGray;
        self.view.addSubview(showButton);
        
        yOffset += 70.0;
        let navButton = UIButton.initButton(onTarget: self, withAction: #selector(onDailyProximityNavStartButtonClicked));
        navButton.frame = CGRect.init(x: xOffset, y: yOffset, width: buttonWidth, height: buttonHeight);
        navButton.setTitle("NavStart", for: .normal);
        navButton.backgroundColor = .darkGray;
        //self.view.addSubview(navButton);
        
        yOffset += 70.0;
        //self.showSampleButton(yOffset, title: "ColorStyle.Main", tagCode: .kBDSharedRunCheckColor2);
        // Geo
        yOffset += 70.0;
        //self.showSampleButton(yOffset, title: "CoreImage.Main", tagCode: .KBDSharedRunCodeCompass);

        // Graphics.CoreImage.Main
        yOffset += 70.0;
        //self.showSampleButton(yOffset, title: "CoreImage.Main", tagCode: .kBDRunCoreImageMainMode);
        // Graphics.CoreImage.ShaderMode
        yOffset += 70.0;
        //self.showSampleButton(yOffset, title: "CoreImage.ShaderMode", tagCode: .kBDRunCoreImageTiktokMode);
        // Graphics.CoreImage.Camera
        yOffset += 70.0;
        //self.showSampleButton(yOffset, title: "CoreImage.Camera.Beauty01", tagCode: .kBDSharedContextStaticBeauty);
        
        yOffset += 70.0;
        let camBeautyButton02 = UIButton.initButton(onTarget: self, withAction: #selector(onCamBeauty02ButtonClicked));
        camBeautyButton02.frame = CGRect.init(x: xOffset, y: yOffset, width: buttonWidth, height: buttonHeight);
        camBeautyButton02.setTitle("Cam.Beauty02", for: .normal);
        camBeautyButton02.backgroundColor = .darkGray;
        //self.view.addSubview(camBeautyButton02);
    }
    
    private func showSampleButton(_ yOffset: CGFloat, title: String, tagCode:BDSharedRunnerCode) -> Void {
        let xOffset: CGFloat = 8.0, totalSize:CGSize = self.view.bounds.size;
        let buttonWidth: CGFloat = (totalSize.width - xOffset * 2), buttonHeight: CGFloat = 60.0;
        let rect: CGRect = CGRect.init(x: xOffset, y: yOffset, width: buttonWidth, height: buttonHeight);
        let button = BDSharedControlUtils.initButton(frame: rect, title: title, font: .systemFont(ofSize: 18.0), onTarget: self, withAction: #selector(onSampleButtonClicked));
        button.setTitleColor(.white, for: .normal);
        button.backgroundColor = .darkGray;
        button.tag = Int(tagCode.rawValue);
        self.view.addSubview(button);
    }
    
    @objc private func onBtButtonClicked() -> Void {
        BDSharedRunner.showController(.netBluetooth, onBasedController: self);
    }
    
    @objc private func onCheckModeButtonClicked() -> Void {
        BDSharedRunner.showController(.check, onBasedController: self);
    }
    
    @objc private func onConnectivityTestButtonClicked() -> Void {
        let vc = BBConnectivityTestController()
        self.navigationController?.pushViewController(vc, animated: true)
    }

    @objc private func onHeartRateButtonClicked() -> Void {
        let vc = BBHeartRateController()
        self.navigationController?.pushViewController(vc, animated: true)
    }

    @objc private func onHttpServerTestButtonClicked() -> Void {
        let vc = BBHttpServerTestController()
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @objc private func onShowModeButtonClicked() -> Void {
        BDSharedRunner.showController(.showMode, onBasedController: self);
    }
    
    @objc private func onDailyProximityNavStartButtonClicked() -> Void {
        BDSharedRunner.showController(.navStart, onBasedController: self);
    }
    
    @objc private func onColorButtonClicked() -> Void {
        BDSharedRunner.showController(.color, onBasedController: self);
    }
    
    @objc private func onGeoCompassButtonClicked() -> Void {
        BDSharedRunner.showController(.runCodeCompass, onBasedController: self);
    }
    
    @objc private func onCoreImageButtonClicked() -> Void {
        BDSharedRunner.showController(.coreImageMainMode, onBasedController: self);
    }
    
    @objc private func onCamBeauty01ButtonClicked() -> Void {
        BDSharedRunner.showController(.staticBeauty, onBasedController: self);
    }
    
    @objc private func onCamBeauty02ButtonClicked() -> Void {
        BDSharedRunner.showController(.dynamicBeauty, onBasedController: self);
    }
    
    @objc private func onSampleButtonClicked(_ sender: UIButton) -> Void {
        let tag:BDSharedRunnerCode = BDSharedRunnerCode(rawValue: BDSharedRunnerCode.RawValue(sender.tag))!;
        BDSharedRunner.showController(tag, onBasedController: self);
    }
    
    @objc
    func fetchTitle() -> String {
        let str = BDSharedUtils.fetchAppleIDFA();
        return "Swift: " + str;
    }
}
