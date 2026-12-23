//
//  BBConnectivityTestController.swift
//  HelloSpace
//
//  Created by Kilo on 2026-08-14.
//  Copyright © 2026 HiX Studio. All rights reserved.
//

import UIKit
import SharedKit
import CoreBluetooth

// MARK: - BBConnectivityTestController

@objc public final class BBConnectivityTestController: BDSharedControllerBase2, UITableViewDelegate, UITableViewDataSource {

    // MARK: - Test Status

    enum TestStatus: Int {
        case pending = 0
        case running
        case passed
        case failed
    }

    // MARK: - Test Item Model

    struct TestItem {
        let name: String
        var status: TestStatus
        var duration: TimeInterval?
        var error: String?
    }

    // MARK: - Properties

    private var tableView: UITableView!
    private var testItems: [TestItem] = []
    private var isBatchRunning: Bool = false

    private let dbTestKey = "BBConnectivityTest_DBProbe"
    private let pingURL = "https://www.baidu.com"
    private let weatherAPIURL = "https://api.open-meteo.com/v1/forecast?latitude=39.9042&longitude=116.4074&current_weather=true"

    // MARK: - Life Cycle

    public override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "连通性检测"
        self.view.backgroundColor = UIColor.white
        self.isNavPushSupported = false
        self.initAll()
    }
    
    public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    // MARK: - UI Setup

    private func initAll() {
        tableView = UITableView(frame: self.view.bounds, style: .grouped)
        tableView.backgroundColor = self.view.backgroundColor
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(BBConnectivityTestCell.self, forCellReuseIdentifier: "BBConnectivityTestCell")
        self.view.addSubview(tableView)

        testItems = [
            TestItem(name: "写入测试", status: .pending, duration: nil, error: nil),
            TestItem(name: "读取验证", status: .pending, duration: nil, error: nil),
            TestItem(name: "删除清理", status: .pending, duration: nil, error: nil),
            TestItem(name: "Ping 检测", status: .pending, duration: nil, error: nil),
            TestItem(name: "天气 API", status: .pending, duration: nil, error: nil),
        ]

        let deviceInfoItems: [TestItem] = [
            TestItem(name: "App 版本", status: .passed, duration: nil, error: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String),
            TestItem(name: "Build 版本", status: .passed, duration: nil, error: Bundle.main.infoDictionary?["CFBundleVersion"] as? String),
            TestItem(name: "设备型号", status: .passed, duration: nil, error: UIDevice.current.model),
            TestItem(name: "系统版本", status: .passed, duration: nil, error: UIDevice.current.systemVersion),
        ]
        testItems.append(contentsOf: deviceInfoItems)
    }

    // MARK: - UITableViewDataSource

    public func numberOfSections(in tableView: UITableView) -> Int {
        return 4
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch section {
        case 0:
            return 1
        case 1:
            return 3
        case 2:
            return 2
        case 3:
            return 4
        default:
            return 0
        }
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = UITableViewCell(style: .default, reuseIdentifier: "BatchTestCell")
            cell.textLabel?.text = "一键检测"
            cell.textLabel?.textAlignment = .center
            cell.textLabel?.textColor = UIColor.white
            cell.textLabel?.font = UIFont.boldSystemFont(ofSize: 16)
            cell.backgroundColor = UIColor(red: 0.2, green: 0.5, blue: 1.0, alpha: 1.0)
            return cell
        }

        if indexPath.section == 3 {
            let cell = UITableViewCell(style: .value1, reuseIdentifier: "DeviceInfoCell")
            let itemIndex = indexPath.row
            let item = testItems[5 + itemIndex]
            cell.textLabel?.text = item.name
            cell.detailTextLabel?.text = item.error
            cell.selectionStyle = .none
            return cell
        }

        let cell = tableView.dequeueReusableCell(withIdentifier: "BBConnectivityTestCell", for: indexPath) as! BBConnectivityTestCell
        let itemIndex: Int
        if indexPath.section == 1 {
            itemIndex = indexPath.row
        } else {
            itemIndex = 3 + indexPath.row
        }
        let item = testItems[itemIndex]
        cell.nameLabel.text = item.name
        cell.statusDot.backgroundColor = colorForStatus(item.status)
        cell.resultLabel.text = resultText(for: item)

        cell.runButton.tag = itemIndex
        cell.runButton.isEnabled = !isBatchRunning && item.status != .running
        cell.runButton.setTitle(buttonTitle(for: item.status), for: .normal)
        cell.runButton.removeTarget(nil, action: nil, for: .allEvents)
        cell.runButton.addTarget(self, action: #selector(onRunButtonTapped(_:)), for: .touchUpInside)

        return cell
    }

    public func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        switch section {
        case 1:
            return "数据库"
        case 2:
            return "网络"
        case 3:
            return "设备信息"
        default:
            return nil
        }
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        if indexPath.section == 0 {
            runBatchTest()
        }
    }

    // MARK: - Helper Methods

    private func colorForStatus(_ status: TestStatus) -> UIColor {
        switch status {
        case .pending:
            return UIColor.lightGray
        case .running:
            return UIColor(red: 1.0, green: 0.8, blue: 0.0, alpha: 1.0)
        case .passed:
            return UIColor(red: 0.0, green: 0.8, blue: 0.0, alpha: 1.0)
        case .failed:
            return UIColor.red
        }
    }

    private func resultText(for item: TestItem) -> String {
        switch item.status {
        case .pending:
            return "等待检测"
        case .running:
            return "检测中..."
        case .passed:
            if let duration = item.duration {
                return String(format: "%.0f ms", duration * 1000)
            }
            return "通过"
        case .failed:
            return item.error ?? "失败"
        }
    }

    private func buttonTitle(for status: TestStatus) -> String {
        switch status {
        case .pending, .passed, .failed:
            return "运行"
        case .running:
            return "检测中"
        }
    }

    private func updateTestItem(at index: Int, status: TestStatus, duration: TimeInterval? = nil, error: String? = nil) {
        guard index < testItems.count else { return }
        testItems[index].status = status
        testItems[index].duration = duration
        testItems[index].error = error
        tableView.reloadData()
    }

    // MARK: - Actions

    @objc private func onRunButtonTapped(_ sender: UIButton) {
        let index = sender.tag
        guard index < 3 else { return }
        runSingleTest(at: index)
    }

    // MARK: - Batch Test

    private func runBatchTest() {
        guard !isBatchRunning else { return }
        isBatchRunning = true
        tableView.reloadData()

        let overlay = BDBluetoothStateConnectingView.showConnectingView()
        overlay.tipLbl.text = "正在检测..."
        overlay.tipNameLbl.text = "请稍候"

        var currentIndex = 0
        let totalTests = 5

        func runNextTest() {
            guard currentIndex < totalTests else {
                BDBluetoothStateConnectingView.hideConnectingView()
                isBatchRunning = false
                tableView.reloadData()

                let failedCount = testItems.prefix(5).filter { $0.status == .failed }.count
                if failedCount == 0 {
                    showStatusAlert(title: "检测完成", message: "全部 \(totalTests) 项测试通过", isSuccess: true)
                } else {
                    showStatusAlert(title: "检测完成", message: "\(failedCount) 项测试失败", isSuccess: false)
                }
                return
            }

            updateTestItem(at: currentIndex, status: .running)
            let startTime = Date().timeIntervalSince1970

            executeTest(at: currentIndex) { [weak self] duration, error in
                guard let self = self else { return }
                let status: TestStatus = (error == nil) ? .passed : .failed
                self.updateTestItem(at: currentIndex, status: status, duration: duration, error: error)

                let itemName = self.testItems[currentIndex].name
                if status == .passed {
                    self.showStatusAlert(title: "\(itemName) 通过", message: String(format: "耗时 %.0f ms", duration! * 1000), isSuccess: true)
                } else {
                    self.showStatusAlert(title: "\(itemName) 失败", message: error ?? "未知错误", isSuccess: false)
                }

                currentIndex += 1
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    runNextTest()
                }
            }
        }

        runNextTest()
    }

    // MARK: - Single Test

    private func runSingleTest(at index: Int) {
        guard index < 3, testItems[index].status != .running else { return }
        updateTestItem(at: index, status: .running)
        let startTime = Date().timeIntervalSince1970

        executeTest(at: index) { [weak self] duration, error in
            guard let self = self else { return }
            let status: TestStatus = (error == nil) ? .passed : .failed
            self.updateTestItem(at: index, status: status, duration: duration, error: error)

            let itemName = self.testItems[index].name
            if status == .passed {
                self.showStatusAlert(title: "\(itemName) 通过", message: String(format: "耗时 %.0f ms", duration! * 1000), isSuccess: true)
            } else {
                self.showStatusAlert(title: "\(itemName) 失败", message: error ?? "未知错误", isSuccess: false)
            }
        }
    }

    // MARK: - Test Execution

    private func executeTest(at index: Int, completion: @escaping (TimeInterval?, String?) -> Void) {
        let startTime = Date().timeIntervalSince1970

        switch index {
        case 0:
            testDBWrite { duration, error in
                let elapsed = Date().timeIntervalSince1970 - startTime
                completion(elapsed > 0 ? elapsed : nil, error)
            }
        case 1:
            testDBRead { duration, error in
                let elapsed = Date().timeIntervalSince1970 - startTime
                completion(elapsed > 0 ? elapsed : nil, error)
            }
        case 2:
            testDBDelete { duration, error in
                let elapsed = Date().timeIntervalSince1970 - startTime
                completion(elapsed > 0 ? elapsed : nil, error)
            }
        case 3:
            testPing { duration, error in
                let elapsed = Date().timeIntervalSince1970 - startTime
                completion(elapsed > 0 ? elapsed : nil, error)
            }
        case 4:
            testWeatherAPI { duration, error in
                let elapsed = Date().timeIntervalSince1970 - startTime
                completion(elapsed > 0 ? elapsed : nil, error)
            }
        default:
            completion(nil, "未知测试")
        }
    }

    // MARK: - Database Tests

    private func testDBWrite(completion: @escaping (TimeInterval?, String?) -> Void) {
        let probe = BBConnectivityDBProbe(name: "测试数据", timestamp: Date().timeIntervalSince1970)
        let data = NSKeyedArchiver.archivedData(withRootObject: probe)
        BDStorageManager.addOrUpdateStorageDataEntity(data as NSCoding, forKey: dbTestKey)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            if BDStorageManager.hasStorageDataEntity(self.dbTestKey) {
                completion(nil, nil)
            } else {
                completion(nil, "数据未持久化")
            }
        }
    }

    private func testDBRead(completion: @escaping (TimeInterval?, String?) -> Void) {
        guard let dataEntity = BDStorageManager.fetchStorageDataEntity(dbTestKey) as? Data else {
            completion(nil, "未找到测试数据，请先执行写入测试")
            return
        }
        let probe = NSKeyedUnarchiver.unarchiveObject(with: dataEntity) as? BBConnectivityDBProbe
        guard let _ = probe else {
            completion(nil, "数据解析失败")
            return
        }
        completion(nil, nil)
    }

    private func testDBDelete(completion: @escaping (TimeInterval?, String?) -> Void) {
        BDStorageManager.deleteStorageDataEntityWithKey(dbTestKey)
        if BDStorageManager.hasStorageDataEntity(dbTestKey) {
            completion(nil, "删除失败: 数据仍存在")
        } else {
            completion(nil, nil)
        }
    }

    // MARK: - Network Tests

    private func testPing(completion: @escaping (TimeInterval?, String?) -> Void) {
        guard let url = URL(string: pingURL) else {
            completion(nil, "URL 无效")
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "HEAD"
        request.timeoutInterval = 10

        let task = URLSession.shared.dataTask(with: request) { [weak self] _, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(nil, "网络错误: \(error.localizedDescription)")
                    return
                }
                guard let httpResponse = response as? HTTPURLResponse else {
                    completion(nil, "无效响应")
                    return
                }
                if httpResponse.statusCode == 200 {
                    completion(nil, nil)
                } else {
                    completion(nil, "HTTP \(httpResponse.statusCode)")
                }
            }
        }
        task.resume()
    }

    private func testWeatherAPI(completion: @escaping (TimeInterval?, String?) -> Void) {
        guard let url = URL(string: weatherAPIURL) else {
            completion(nil, "URL 无效")
            return
        }

        let task = BDSharedObject.initObject("BBConnectivityTest_WeatherAPI", sceneModule: "Diagnostic")
        task.httpURL = url.absoluteString
        task.httpMethod = BDNetConst.httpGet
        task.needCache = false

        BDNetManager.handleNetSpaceObjectAsync(task, withNetCompletedCallBack: { [weak self] taskObject, error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(nil, "网络错误: \(error.localizedDescription)")
                    return
                }
                guard let data = taskObject.dataContent else {
                    completion(nil, "无响应数据")
                    return
                }
                if let json = try? JSONSerialization.jsonObject(with: data, options: []), json is [String: Any] {
                    completion(nil, nil)
                } else {
                    completion(nil, "JSON 解析失败")
                }
            }
        }, andNetProgressCallBack: { _, _ in })
    }

    // MARK: - Status Alert

    private func showStatusAlert(title: String, message: String, isSuccess: Bool) {
        let alert = StatusAlert.init(frame: .zero)
        alert.appearance = StatusAlert.Appearance.copyCommon()
        alert.sizesAndDistances = StatusAlert.SizesAndDistances.copyCommon()
        alert.title = title
        alert.message = message
        alert.alertShowingDuration = 1.5

        if isSuccess {
            let checkmark = self.checkmarkImage(size: 60, color: UIColor(red: 0.0, green: 0.7, blue: 0.0, alpha: 1.0))
            alert.image = checkmark
            alert.appearance.tintColor = UIColor(red: 0.0, green: 0.7, blue: 0.0, alpha: 1.0)
        } else {
            let cross = self.crossImage(size: 60, color: UIColor.red)
            alert.image = cross
            alert.appearance.tintColor = UIColor.red
        }

        alert.showInKeyWindow()
    }

    private func checkmarkImage(size: CGFloat, color: UIColor) -> UIImage? {
        let rect = CGRect(x: 0, y: 0, width: size, height: size)
        UIGraphicsBeginImageContextWithOptions(rect.size, false, 0)
        let ctx = UIGraphicsGetCurrentContext()
        ctx?.setStrokeColor(color.cgColor)
        ctx?.setLineWidth(size * 0.15)
        ctx?.setLineCap(.round)
        ctx?.move(to: CGPoint(x: size * 0.2, y: size * 0.5))
        ctx?.addLine(to: CGPoint(x: size * 0.4, y: size * 0.7))
        ctx?.addLine(to: CGPoint(x: size * 0.8, y: size * 0.3))
        ctx?.strokePath()
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return image
    }

    private func crossImage(size: CGFloat, color: UIColor) -> UIImage? {
        let rect = CGRect(x: 0, y: 0, width: size, height: size)
        UIGraphicsBeginImageContextWithOptions(rect.size, false, 0)
        let ctx = UIGraphicsGetCurrentContext()
        ctx?.setStrokeColor(color.cgColor)
        ctx?.setLineWidth(size * 0.15)
        ctx?.setLineCap(.round)
        ctx?.move(to: CGPoint(x: size * 0.3, y: size * 0.3))
        ctx?.addLine(to: CGPoint(x: size * 0.7, y: size * 0.7))
        ctx?.move(to: CGPoint(x: size * 0.7, y: size * 0.3))
        ctx?.addLine(to: CGPoint(x: size * 0.3, y: size * 0.7))
        ctx?.strokePath()
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return image
    }
}

// MARK: - BBConnectivityTestCell

private final class BBConnectivityTestCell: UITableViewCell {
    let statusDot = UIView()
    let nameLabel = UILabel()
    let runButton = UIButton(type: .system)
    let resultLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        self.initAll()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        self.initAll()
    }

    private func initAll() {
        selectionStyle = .none

        statusDot.translatesAutoresizingMaskIntoConstraints = false
        statusDot.layer.cornerRadius = 5
        statusDot.backgroundColor = UIColor.lightGray
        contentView.addSubview(statusDot)

        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        nameLabel.font = UIFont.systemFont(ofSize: 15)
        nameLabel.textColor = UIColor.darkText
        contentView.addSubview(nameLabel)

        runButton.translatesAutoresizingMaskIntoConstraints = false
        runButton.setTitle("运行", for: .normal)
        runButton.setTitleColor(UIColor.white, for: .normal)
        runButton.backgroundColor = UIColor(red: 0.2, green: 0.5, blue: 1.0, alpha: 1.0)
        runButton.layer.cornerRadius = 4
        runButton.titleLabel?.font = UIFont.systemFont(ofSize: 13)
        contentView.addSubview(runButton)

        resultLabel.translatesAutoresizingMaskIntoConstraints = false
        resultLabel.font = UIFont.systemFont(ofSize: 12)
        resultLabel.textColor = UIColor.gray
        resultLabel.text = "等待检测"
        contentView.addSubview(resultLabel)

        NSLayoutConstraint.activate([
            statusDot.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            statusDot.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            statusDot.widthAnchor.constraint(equalToConstant: 10),
            statusDot.heightAnchor.constraint(equalToConstant: 10),

            nameLabel.leadingAnchor.constraint(equalTo: statusDot.trailingAnchor, constant: 12),
            nameLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),

            runButton.trailingAnchor.constraint(equalTo: resultLabel.leadingAnchor, constant: -8),
            runButton.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            runButton.widthAnchor.constraint(equalToConstant: 50),
            runButton.heightAnchor.constraint(equalToConstant: 28),

            resultLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            resultLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
        ])
    }
}

// MARK: - BBConnectivityDBProbe

@objc public final class BBConnectivityDBProbe: NSObject, NSCoding {
    @objc public var name: String
    @objc public var timestamp: TimeInterval

    init(name: String, timestamp: TimeInterval) {
        self.name = name
        self.timestamp = timestamp
    }

    public func encode(with coder: NSCoder) {
        coder.encode(name, forKey: "name")
        coder.encode(timestamp, forKey: "timestamp")
    }

    public required init?(coder: NSCoder) {
        name = coder.decodeObject(forKey: "name") as? String ?? ""
        timestamp = coder.decodeDouble(forKey: "timestamp")
    }
}
