//
//  BDQrCodeHubController.swift
//  HelloSpace
//
//  Created by Heyrix@GMail.com on 2026-08-21.
//  Copyright © 2026 HiX Studio. All rights reserved.
//
//  QrCode 融合页：生成(方形/圆形) + 扫描(方形/圆形) 闭环展示
//

import UIKit
import SharedKit

class BDQrCodeHubController: BDSharedControllerBase2 {

    private var qrInputField: UITextField!
    private var qrStyleSegment: UISegmentedControl!
    private var qrResultView: UIImageView!
    private var scanResultLabel: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad();
        self.title = "QrCode";
        self.initPanel();
        // 进入即生成默认内容，直接展示效果
        self.onQrGenerateTapped();
    }

    private func initPanel() -> Void {
        let areaX: CGFloat = 20.0;
        let areaWidth: CGFloat = UIScreen.main.bounds.size.width - areaX * 2;
        // push 页导航栏可见：顶部偏移用 NavBar 高度(刘海屏已含 SafeArea 顶部)
        let yOffset: CGFloat = BDSharedUtils.fetchNavBarHeight();

        let fieldRect = CGRect.init(x: areaX, y: yOffset + 24.0, width: areaWidth, height: 40.0);
        self.qrInputField = UITextField.init(frame: fieldRect);
        self.qrInputField.borderStyle = .roundedRect;
        self.qrInputField.font = UIFont.systemFont(ofSize: 14);
        self.qrInputField.placeholder = "输入二维码内容";
        self.qrInputField.text = "https://hix.studio/hello-space";
        self.qrInputField.clearButtonMode = .whileEditing;
        self.qrInputField.delegate = self;
        self.view.addSubview(self.qrInputField);

        let segmentRect = CGRect.init(x: areaX, y: yOffset + 76.0, width: areaWidth, height: 32.0);
        self.qrStyleSegment = UISegmentedControl.init(items: ["方形码", "圆形码"]);
        self.qrStyleSegment.frame = segmentRect;
        self.qrStyleSegment.selectedSegmentIndex = 0;
        self.view.addSubview(self.qrStyleSegment);

        let buttonRect = CGRect.init(x: areaX, y: yOffset + 120.0, width: areaWidth, height: 40.0);
        let generateButton = UIButton.init(type: .custom);
        generateButton.frame = buttonRect;
        generateButton.setTitle("生成二维码", for: .normal);
        generateButton.setTitleColor(.white, for: .normal);
        generateButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 15);
        generateButton.backgroundColor = UIColor.init(0xFF4A90D9);
        generateButton.layer.cornerRadius = 4.0;
        generateButton.addTarget(self, action: #selector(onQrGenerateTapped), for: .touchUpInside);
        self.view.addSubview(generateButton);

        let resultSize: CGFloat = 220.0;
        let resultRect = CGRect.init(x: (UIScreen.main.bounds.size.width - resultSize) / 2, y: yOffset + 176.0, width: resultSize, height: resultSize);
        self.qrResultView = UIImageView.init(frame: resultRect);
        self.qrResultView.contentMode = .scaleAspectFit;
        self.qrResultView.layer.cornerRadius = 4.0;
        self.qrResultView.clipsToBounds = true;
        self.view.addSubview(self.qrResultView);

        let scanButtonRect = CGRect.init(x: areaX, y: yOffset + 420.0, width: areaWidth, height: 40.0);
        let scanButton = UIButton.init(type: .custom);
        scanButton.frame = scanButtonRect;
        scanButton.setTitle("扫描二维码", for: .normal);
        scanButton.setTitleColor(.white, for: .normal);
        scanButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 15);
        scanButton.backgroundColor = UIColor.init(0xFF34A853);
        scanButton.layer.cornerRadius = 4.0;
        scanButton.addTarget(self, action: #selector(onScanTapped), for: .touchUpInside);
        self.view.addSubview(scanButton);

        let labelRect = CGRect.init(x: areaX, y: yOffset + 476.0, width: areaWidth, height: 60.0);
        self.scanResultLabel = UILabel.init(frame: labelRect);
        self.scanResultLabel.font = UIFont.systemFont(ofSize: 12);
        self.scanResultLabel.textColor = .darkGray;
        self.scanResultLabel.numberOfLines = 2;
        self.scanResultLabel.textAlignment = .center;
        self.scanResultLabel.text = "扫描结果将显示在这里";
        self.view.addSubview(self.scanResultLabel);
    }

    // MARK: - Generate

    @objc private func onQrGenerateTapped() -> Void {
        self.view.endEditing(true);
        let message = (self.qrInputField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines);
        guard message.count > 0 else {
            self.showTip("请输入二维码内容");
            return;
        }
        let config = BDQrGenerateConfig.init();
        config.message = message;
        config.size = 280.0;
        config.shapeStyle = (self.qrStyleSegment.selectedSegmentIndex == 1) ? .kCircleMode : .kSquareMode;
        do {
            self.qrResultView.image = try BDQrCodeGenerator.generate(config);
        } catch {
            self.showTip("生成失败：\(error.localizedDescription)");
        }
    }

    // MARK: - Scan

    @objc private func onScanTapped() -> Void {
        self.view.endEditing(true);
        let scanner = BDQrCodeScanController.init();
        scanner.delegate = self;
        self.present(scanner, animated: true);
    }

    private func handleScanResult(_ message: String, style: BDQrScanStyle) -> Void {
        let styleName = (style == .circle) ? "圆形码" : "方形码";
        self.scanResultLabel.text = "[\(styleName)] \(message)";
        // 闭环：扫描结果回填到生成输入框，可直接再生成
        self.qrInputField.text = message;
        let alert = UIAlertController.init(title: "扫描成功(\(styleName))", message: message, preferredStyle: .alert);
        alert.addAction(UIAlertAction.init(title: "知道了", style: .cancel));
        self.present(alert, animated: true);
    }

    private func showTip(_ text: String) -> Void {
        let alert = UIAlertController.init(title: nil, message: text, preferredStyle: .alert);
        alert.addAction(UIAlertAction.init(title: "知道了", style: .cancel));
        self.present(alert, animated: true);
    }
}

extension BDQrCodeHubController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder();
        return true;
    }
}

extension BDQrCodeHubController: BDQrCodeScanDelegate {
    func scanController(didFinish message: String, style: BDQrScanStyle) {
        // 等扫码页 dismiss 动画结束后再弹结果，避免 presentation 冲突
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
            self?.handleScanResult(message, style: style);
        };
    }

    @objc func scanControllerDidCancel() {
    }
}
