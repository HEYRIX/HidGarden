//
//  BDHomeController.swift
//  HelloCode
//
//  Created by Heyrix@GMail.com on 2016-06-07.
//  Copyright © 2016 HiX Studio. All rights reserved.
//

import UIKit
import SharedKit

class BDHomeController: BDSharedControllerBase2, BDQrCircleDelegate, BBBannerDelegate {

    private var weatherButton: BDWeatherAreaButton!
    private var serverStatusButton: UIButton!
    private var serverStatusTimer: Timer?

    override func viewDidLoad() {
        super.viewDidLoad();
        self.view.backgroundColor = .white;
        self.initAll();
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated);
        self.weatherButton.updateWeatherView();
        self.updateServerStatusAppearance();
        self.startServerStatusTimer();
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated);
        self.stopServerStatusTimer();
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated);
        // Defer network requests to avoid blocking initial rendering
        BDWeatherController.start();
    }

    private func initAll() -> Void {
        let horOffset: CGFloat = 10.0;

        // Weather Area + HttpServer Status Area (same row)
        let areaY: CGFloat = 44.0 + 16.0;
        let weatherHeight: CGFloat = 56.0;
        let serverAreaWidth: CGFloat = 72.0;
        let areaGap: CGFloat = 10.0;
        let weatherWidth: CGFloat = UIScreen.main.bounds.size.width - horOffset * 2 - serverAreaWidth - areaGap;
        let weatherRect: CGRect = CGRect.init(x: horOffset, y: areaY, width: weatherWidth, height: weatherHeight);
        self.weatherButton = BDWeatherAreaButton.init(frame: weatherRect);
        self.weatherButton.layer.cornerRadius = 4.0;
        self.weatherButton.backgroundColor = UIColor.init(0xFFF5F5F5);
        self.weatherButton.isUserInteractionEnabled = true;
        let tapGesture = UITapGestureRecognizer.init(target: self, action: #selector(onWeatherTapped));
        self.weatherButton.addGestureRecognizer(tapGesture);
        self.view.addSubview(self.weatherButton);

        BDWeatherController.showWeather(self.weatherButton);

        // HttpServer Status Area (far right of weather row)
        let serverRect: CGRect = CGRect.init(x: UIScreen.main.bounds.size.width - horOffset - serverAreaWidth, y: areaY, width: serverAreaWidth, height: weatherHeight);
        self.serverStatusButton = UIButton.init(type: .custom);
        self.serverStatusButton.frame = serverRect;
        self.serverStatusButton.layer.cornerRadius = 4.0;
        self.serverStatusButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 12);
        self.serverStatusButton.setTitleColor(.white, for: .normal);
        self.serverStatusButton.addTarget(self, action: #selector(onServerStatusTapped), for: .touchUpInside);
        self.view.addSubview(self.serverStatusButton);
        self.updateServerStatusAppearance();

        // Quick Action Buttons
        let btnImage = UIImage.init(named: "bbmall_pull_down_arrow")?.withRenderingMode(.alwaysTemplate);
        let buttonTitles = ["Scan", "Check", "Search"];
        let buttonSelectors = [#selector(onScanButtonClicked), #selector(onSampleButtonClicked), #selector(onSearchButtonClicked)];
        let buttonColors: [UIColor] = [
            UIColor.init(0xFF4A90D9),
            UIColor.init(0xFF4A4A4A),
            UIColor.init(0xFF7ED321),
        ];

        var yOffset: CGFloat = weatherRect.maxY + 20.0;
        for i in 0..<3 {
            let rect: CGRect = CGRect.init(x: horOffset + CGFloat(i) * 110.0, y: yOffset, width: 48, height: 48.0);
            let button = UIButton.init(frame: rect);
            button.setBackgroundImage(btnImage, for: .normal);
            button.tintColor = buttonColors[i];
            button.addTarget(self, action: buttonSelectors[i], for: .touchUpInside);
            self.view.addSubview(button);

            let labelRect = CGRect.init(x: rect.minX - 10, y: rect.maxY + 4.0, width: 68, height: 20);
            let label = UILabel.init(frame: labelRect);
            label.text = buttonTitles[i];
            label.font = UIFont.systemFont(ofSize: 12);
            label.textAlignment = .center;
            label.textColor = .darkGray;
            self.view.addSubview(label);
        }

        // Search Area
        yOffset += 80.0;
        let searchRect = CGRect.init(x: horOffset, y: yOffset, width: UIScreen.main.bounds.size.width - horOffset * 2, height: 44.0);
        let searchButton = UIButton.init(frame: searchRect);
        searchButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 14);
        searchButton.setTitleColor(.black, for: .normal);
        searchButton.backgroundColor = .lightGray;
        searchButton.layer.cornerRadius = 4.0;
        searchButton.setTitle("搜索一下，你就知道", for: .normal);
        self.view.addSubview(searchButton);
        searchButton.addTarget(self, action: #selector(onSearchButtonClicked), for: .touchUpInside);

        BDCheckManager.trySample();
    }

    @objc private func onWeatherTapped(_ sender: UITapGestureRecognizer) -> Void {
        let weatherVC = BDWeatherController.init();
        self.navigationController?.pushViewController(weatherVC, animated: true);
    }

    @objc private func onServerStatusTapped() -> Void {
        let vc = BBHttpServerTestController.init();
        self.navigationController?.pushViewController(vc, animated: true);
    }

    private func updateServerStatusAppearance() -> Void {
        let running = BDHttpServer.shared.isRunning;
        self.serverStatusButton.setTitle(running ? "HTTP ON" : "HTTP OFF", for: .normal);
        self.serverStatusButton.backgroundColor = running ? UIColor.init(0xFF34C759) : UIColor.init(0xFFBDBDBD);
    }

    private func startServerStatusTimer() -> Void {
        self.stopServerStatusTimer();
        if #available(iOS 10.0, *) {
            self.serverStatusTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
                self?.updateServerStatusAppearance();
            }
        } else {
            self.serverStatusTimer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(serverStatusTimerFired), userInfo: nil, repeats: true);
        }
    }

    private func stopServerStatusTimer() -> Void {
        self.serverStatusTimer?.invalidate();
        self.serverStatusTimer = nil;
    }

    @objc private func serverStatusTimerFired() -> Void {
        self.updateServerStatusAppearance();
    }

    @objc private func onSampleButtonClicked(_ sender: UIButton) -> Void {
        let vc = BDCheckController.init();
        self.navigationController?.pushViewController(vc, animated: true);
    }

    @objc private func onScanButtonClicked(_ sender: UIButton) -> Void {
    }

    @objc private func onSearchButtonClicked(sender: UIButton) -> Void {
    }

    @objc internal func cameraViewController(didFinishScanning: String) {
        print("This round case finished ...");
    }

    @objc internal func cameraViewControllerDidCancel() {
    }
}

extension BDHomeController {
    //fileprivate let bannerViewReuseIdentifier: String = "bannerView"
    private func initBanner() -> Void {
        let v0 = UIView.init();
        v0.backgroundColor = UIColor.red;
        let v1 = UIView.init();
        v1.backgroundColor = .yellow;
        let v2 = UIView.init();
        v2.backgroundColor = .blue;
        let v3 = UIView.init();
        v3.backgroundColor = .orange;
        let v4 = UIView.init();
        v4.backgroundColor = .cyan;
        let v5 = UIView.init();
        v5.backgroundColor = .lightGray;
        //let subviews = [v0, v1, v2, v3, v4, v5];
        
        let size = CGSize.init(width: 350, height: 200);
        let rect = CGRect(x: (view.frame.width - size.width)/2 , y: (view.frame.height - size.height)/2+30, width: size.width, height: size.height);
        let bannerView = BBBannerView(frame: rect, isCyclic: true, scrollDirection: .vertical)
        //BBBannerView(subviews, isCyclic: true, direction: .vertical);
        bannerView.delegate = self
        bannerView.frame = rect;
        //let bannerViewReuseIdentifier: String = "bannerView";
        //bannerView.registView(UIImageView.self, forViewWithReuseIdentifier: bannerViewReuseIdentifier)
        //bannerView.showIndicator = true
        bannerView.startRollingLoop(2) //.startRollingLoop(withTimeInterval: 2)
        self.view.addSubview(bannerView)
        BDSharedUtils.showBorder(bannerView, .red);
    }
    
    //@objc func bannerView(_ bannerView:BDBannerControl, viewAt index: Int) -> UIView {
    //    let bannerViewReuseIdentifier: String = "bannerView"
    //    let view = bannerView.dequeueView(withReuseIdentifier: bannerViewReuseIdentifier) as! UIImageView
    //    //view.image = UIImage(named: "img\(index + 1)")
    //    let image1 = BDNetBtUtils.fetchBtStrengthImage(rssi: 20);
    //    let image2 = BDNetBtUtils.fetchBtStrengthImage(rssi: 50);
    //    let image3 = BDNetBtUtils.fetchBtStrengthImage(rssi: 60);
    //    let array = [image1, image2, image3];
    //    view.image = array[index]
    //    return view
    //}
    
    @objc func bannerView(numberOfViewsIn bannerView: BBBannerView) -> Int {
        return 3
    }
    
    @objc func bannerView(_ bannerView: BBBannerView, didSelectItemAt index: Int) {
        //let data = bannerView.datArray[index];
        //print("\(data.width)");
    }
    
    func bannerView(_ banner: BBBannerView, viewAt index: Int) -> UIView {
        let v0 = UIView.init();
        v0.backgroundColor = UIColor.red;
        let v1 = UIView.init();
        v1.backgroundColor = .yellow;
        let v2 = UIView.init();
        v2.backgroundColor = .blue;
        let v3 = UIView.init();
        v3.backgroundColor = .orange;
        let v4 = UIView.init();
        v4.backgroundColor = .cyan;
        let v5 = UIView.init();
        v5.backgroundColor = .lightGray;
        let subviews = [v0, v1, v2, v3, v4, v5];
        
        return subviews[index]
    }
    
    func bannerView(didRoolToEnd bannerView: BBBannerView) {
        
    }
    
    func bannerView(willRoolToEnd bannerView: BBBannerView) {
        
    }
    
    func bannerViewDidEndDecelerating(_ bannerView: BBBannerView, index: Int) {
        
    }
}
