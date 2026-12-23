//
//  BBHeartRateController.swift
//  HelloSpace
//
//  心率监测主控制器，集成 BLE、PiP 和 HTTP 服务。
//

import Foundation
import UIKit
import CoreBluetooth
import SharedKit

// Heart Rate for iOS
// https://github.com/maoyinshenzhihua/heartfloat-ios.git

@objc public final class BBHeartRateController: BDSharedControllerBase2 {
    @objc public static let shared = BBHeartRateController()

    // MARK: - Properties

    private let btManager = BluetoothManager.instance()
    private let httpServer = BDHttpServer.shared
    private let videoRenderer = BBHeartRateVideoRenderer.shared
    private let httpHandler = BBHeartRateHttpHandler.shared
    private let settings = BBHeartRateSetting.shared

    private var pipController: BBHeartRatePipController?
    private var currentPeripheral: CBPeripheral?
    private var heartRateCharacteristic: CBCharacteristic?

    public var heartRate: Int = 0
    public var isConnected: Bool = false
    public var isContact: Bool = false
    public var lastUpdateTime: Date?

    private var heartRateTableView: UITableView?

    // MARK: - Life Cycle

    public override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "心率悬浮"
        self.view.backgroundColor = UIColor.white
        self.isNavPushSupported = false
        setupTableView()
        initAll()
    }

    private func setupTableView() {
        let tv = UITableView(frame: .zero, style: .grouped)
        tv.translatesAutoresizingMaskIntoConstraints = false
        tv.dataSource = self
        tv.delegate = self
        tv.register(UITableViewCell.self, forCellReuseIdentifier: "HeartRateCell")
        view.addSubview(tv)
        NSLayoutConstraint.activate([
            tv.topAnchor.constraint(equalTo: view.topAnchor),
            tv.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tv.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tv.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])
        heartRateTableView = tv
    }

    public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    public override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
    }

    // MARK: - Init

    private func initAll() {
        setupBluetooth()
        setupPipController()
        updateUI()
    }

    // MARK: - Bluetooth

    private func setupBluetooth() {
        btManager.delegate = self
    }

    @objc public func startScan() {
        btManager.startScanPeripheral()
    }

    @objc public func stopScan() {
        btManager.stopScanPeripheral()
    }

    @objc public func connectPeripheral(_ peripheral: CBPeripheral) {
        currentPeripheral = peripheral
        let connectingView = BDBluetoothStateConnectingView.showConnectingView()
        connectingView.tipLbl.text = "正在连接心率设备..."
        connectingView.tipNameLbl.text = peripheral.name ?? "Unknown"
        btManager.connectPeripheral(peripheral)
        btManager.stopScanPeripheral()
    }

    @objc public func disconnectPeripheral() {
        if currentPeripheral != nil {
            btManager.disconnectPeripheral()
        }
    }

    private func handleHeartRateValue(_ data: Data) {
        guard data.count >= 2 else { return }

        let flags = data[0]
        let is16Bit = (flags & 0x01) != 0
        let hasContact = (flags & 0x02) != 0
        let contactSupported = (flags & 0x04) != 0

        let bpm: Int
        if is16Bit {
            guard data.count >= 3 else { return }
            bpm = Int(data[1]) | (Int(data[2]) << 8)
        } else {
            bpm = Int(data[1])
        }

        guard bpm >= 30 && bpm <= 220 else { return }

        heartRate = bpm
        isContact = contactSupported ? hasContact : true
        lastUpdateTime = Date()

        updateUI()
        updatePipVideo()
    }

    // MARK: - PiP

    private func setupPipController() {
        pipController = BBHeartRatePipController()
        pipController?.delegate = self
    }

    @objc public func startPip() {
        guard pipController != nil else { return }
        updatePipVideo()
    }

    @objc public func stopPip() {
        pipController?.stop()
    }

    private func updatePipVideo() {
        guard #available(iOS 11.0, *) else { return }
        guard let url = videoRenderer.generateVideo(heartRate: heartRate,
                                                    fontSize: settings.bpmNumberSize,
                                                    fontColor: settings.bpmNumberColor,
                                                    backgroundColor: settings.bpmNumberColor,
                                                    position: settings.position) else {
            return
        }

        if !(pipController?.isActive ?? false) {
            pipController?.start(with: url)
        }
    }

    // MARK: - HTTP Server

    @objc public func startHttpServer() {
        let port = settings.httpPushPort
        if httpServer.isRunning {
            httpServer.stop()
        }
        // The shared server fails closed: install the access policy so that the
        // heart rate API stays reachable while every other path needs the
        // access token.
        BBHttpServerAccess.apply(to: httpServer)
        _ = httpServer.start(port: port)
        httpHandler.registerRoutes(to: httpServer, controller: self)
    }

    @objc public func stopHttpServer() {
        httpHandler.unregisterRoutes(from: httpServer)
        httpServer.stop()
    }

    // MARK: - UI

    private func updateUI() {
        DispatchQueue.main.async { [weak self] in
            self?.heartRateTableView?.reloadData()
        }
    }
}

// MARK: - BluetoothManagerDelegate

extension BBHeartRateController: BDBluetoothDelegate {
    public func didUpdateState(_ state: CBCentralManagerState) {}

    public func didDiscoverPeripheral(_ peripheral: CBPeripheral, advertisementData: [String: Any], RSSI: NSNumber) {
        DispatchQueue.main.async { [weak self] in
            guard let tableView = self?.heartRateTableView else { return }
            if !tableView.isDragging && !tableView.isEditing && !tableView.isDecelerating {
                tableView.reloadData()
            }
        }
    }

    public func didConnectedPeripheral(_ connectedPeripheral: CBPeripheral) {
        isConnected = true
        BDBluetoothStateConnectingView.hideConnectingView()
        connectedPeripheral.discoverServices([CBUUID(string: "180D")])
    }

    public func failToConnectPeripheral(_ peripheral: CBPeripheral, error: Error) {
        isConnected = false
        BDBluetoothStateConnectingView.hideConnectingView()
    }

    public func didDiscoverServices(_ peripheral: CBPeripheral) {
        guard let service = peripheral.services?.first(where: { $0.uuid == CBUUID(string: "180D") }) else {
            return
        }
        peripheral.discoverCharacteristics([CBUUID(string: "2A37")], for: service)
    }

    public func didDisconnectPeripheral(_ peripheral: CBPeripheral) {
        isConnected = false
        heartRate = 0
        updateUI()
        DispatchQueue.main.asyncAfter(deadline: .now() + 10) { [weak self] in
            self?.startScan()
        }
    }

    public func didDiscoverCharacteritics(_ service: CBService) {
        guard let characteristic = service.characteristics?.first(where: { $0.uuid == CBUUID(string: "2A37") }) else {
            return
        }
        heartRateCharacteristic = characteristic
        service.peripheral?.setNotifyValue(true, for: characteristic)
    }

    public func didReadValueForCharacteristic(_ characteristic: CBCharacteristic) {
        guard characteristic.uuid == CBUUID(string: "2A37"),
              let data = characteristic.value else { return }
        handleHeartRateValue(data)
    }
}

// MARK: - BBHeartRatePipControllerDelegate

extension BBHeartRateController: BBHeartRatePipControllerDelegate {
    public func pipControllerDidStart(_ controller: BBHeartRatePipController) {}
    public func pipControllerDidStop(_ controller: BBHeartRatePipController) {}
    public func pipController(_ controller: BBHeartRatePipController, failedWithError error: Error) {}
}

// MARK: - UITableViewDataSource / UITableViewDelegate

extension BBHeartRateController: UITableViewDataSource, UITableViewDelegate {
    public func numberOfSections(in tableView: UITableView) -> Int {
        return 3
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch section {
        case 0: return 1
        case 1: return 4
        case 2: return 2
        default: return 0
        }
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .value1, reuseIdentifier: "HeartRateCell")
        cell.selectionStyle = .none

        switch indexPath.section {
        case 0:
            cell.textLabel?.text = "心率"
            cell.detailTextLabel?.text = "\(heartRate) BPM"
            cell.detailTextLabel?.textColor = settings.bpmNumberColor
            cell.detailTextLabel?.font = UIFont.boldSystemFont(ofSize: 36)
        case 1:
            switch indexPath.row {
            case 0:
                cell.textLabel?.text = "连接状态"
                cell.detailTextLabel?.text = isConnected ? "已连接" : "未连接"
            case 1:
                cell.textLabel?.text = "传感器接触"
                cell.detailTextLabel?.text = isContact ? "已接触" : "未接触"
            case 2:
                cell.textLabel?.text = "最后更新"
                cell.detailTextLabel?.text = lastUpdateTime.map { DateFormatter.localizedString(from: $0, dateStyle: .none, timeStyle: .medium) } ?? "--"
            case 3:
                cell.textLabel?.text = "PiP 状态"
                cell.detailTextLabel?.text = pipController?.isActive == true ? "运行中" : "已停止"
            default: break
            }
        case 2:
            switch indexPath.row {
            case 0:
                cell.textLabel?.text = "HTTP 服务"
                cell.detailTextLabel?.text = httpServer.isRunning ? "运行中" : "已停止"
            case 1:
                cell.textLabel?.text = "HTTP 端口"
                cell.detailTextLabel?.text = "\(settings.httpPushPort)"
            default: break
            }
        default: break
        }

        return cell
    }

    public func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        switch section {
        case 0: return "实时心率"
        case 1: return "状态"
        case 2: return "HTTP 服务"
        default: return nil
        }
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
}
