//
//  BBHttpServerTestController.swift
//  HelloSpace
//
//  HTTP Server test entry — backend management, data sync, import/export Web API.
//  Created by HeyRix on 2026-08-17.
//  Copyright © 2026 HiX Studio. All rights reserved.
//

import UIKit
import SharedKit

// MARK: - BBHttpServerTestController

@objc public final class BBHttpServerTestController: BDSharedControllerBase2, UITableViewDelegate, UITableViewDataSource {

    // MARK: - Constants

    private static let defaultPort: UInt16 = 19090
    private static let logPrefix = "[HttpServerTest]"

    // MARK: - Properties

    private var tableView: UITableView!
    private let server = BDHttpServer.shared
    private var serverLogs: [String] = []
    private let maxLogCount = 200
    private var qrCodeImage: UIImage?
    private var qrOverlay: UIView?

    // MARK: - Life Cycle

    public override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "HttpServer Test"
        self.view.backgroundColor = UIColor.white
        self.isNavPushSupported = false
        self.initAll()
        self.registerRoutes()
    }

    public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.setNavigationBarHidden(false, animated: animated)
        BDHttpServerFloatingControl.shared.show()
        self.qrCodeImage = nil
        tableView.reloadData()
    }

    public override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
    }

    // MARK: - UI Setup

    private func initAll() {
        tableView = UITableView(frame: self.view.bounds, style: .grouped)
        tableView.backgroundColor = self.view.backgroundColor
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "Cell")
        self.view.addSubview(tableView)
    }

    // MARK: - UITableViewDataSource

    public func numberOfSections(in tableView: UITableView) -> Int {
        return 5
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch section {
        case 0: return server.isRunning ? 4 : 3   // Server control + status + QR
        case 1: return 2   // Access control (token + authorized URL)
        case 2: return 9   // API routes
        case 3: return 4   // Device info
        case 4: return min(serverLogs.count, 20) // Recent logs
        default: return 0
        }
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath)
        cell.selectionStyle = .default

        switch indexPath.section {
        case 0:
            configureServerCell(cell, at: indexPath.row)
        case 1:
            configureAccessCell(cell, at: indexPath.row)
        case 2:
            configureRouteCell(cell, at: indexPath.row)
        case 3:
            configureInfoCell(cell, at: indexPath.row)
        case 4:
            let logIndex = serverLogs.count - 1 - indexPath.row
            cell.textLabel?.text = serverLogs[logIndex]
            cell.textLabel?.font = UIFont(name: "Menlo", size: 11) ?? .systemFont(ofSize: 11)
            cell.textLabel?.numberOfLines = 0
            cell.selectionStyle = .none
        default:
            break
        }
        return cell
    }

    public func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        switch section {
        case 0: return "Server Control"
        case 1: return "Access Control"
        case 2: return "API Routes (tap to test)"
        case 3: return "Device Info"
        case 4: return "Recent Logs (\(serverLogs.count))"
        default: return nil
        }
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)

        switch indexPath.section {
        case 0:
            handleServerAction(at: indexPath.row)
        case 1:
            handleAccessAction(at: indexPath.row)
        case 2:
            testRoute(at: indexPath.row)
        default:
            break
        }
    }

    // MARK: - Cell Configuration

    private func configureServerCell(_ cell: UITableViewCell, at row: Int) {
        switch row {
        case 0:
            cell.textLabel?.text = server.isRunning ? "Stop Server" : "Start Server"
            cell.textLabel?.textColor = server.isRunning ? .red : UIColor(red: 0.2, green: 0.5, blue: 1.0, alpha: 1.0)
            cell.textLabel?.font = UIFont.boldSystemFont(ofSize: 16)
            cell.accessoryType = .none
        case 1:
            cell.textLabel?.text = "Status: \(server.isRunning ? "Running" : "Stopped")"
            cell.textLabel?.textColor = server.isRunning ? .green : .gray
            cell.textLabel?.font = UIFont.systemFont(ofSize: 14)
            cell.accessoryType = .none
            cell.selectionStyle = .none
        case 2:
            if server.isRunning {
                let ip = Self.deviceIP()
                cell.textLabel?.text = "http://\(ip):\(server.port)"
                cell.textLabel?.textColor = UIColor(red: 0.2, green: 0.5, blue: 1.0, alpha: 1.0)
            } else {
                cell.textLabel?.text = "Server not running"
                cell.textLabel?.textColor = .gray
            }
            cell.textLabel?.font = UIFont(name: "Menlo", size: 13) ?? .systemFont(ofSize: 13)
            cell.accessoryType = .disclosureIndicator
        case 3:
            if server.isRunning {
                let url = BBHttpServerAccess.authorizedURL(path: "/", host: Self.deviceIP(), port: server.port)?.absoluteString ?? ""
                if qrCodeImage == nil {
                    qrCodeImage = try? BDQrCodeGenerator.generateSquare(url, size: 60.0)
                }
                cell.textLabel?.text = "QR Code · tap to enlarge"
                cell.textLabel?.font = .systemFont(ofSize: 14)
                cell.imageView?.image = qrCodeImage
                cell.imageView?.contentMode = .scaleAspectFit
                cell.accessoryType = .none
            }

        default:
            break
        }
    }

    private func configureRouteCell(_ cell: UITableViewCell, at row: Int) {
        let routes: [(String, String)] = [
            ("GET  /", "Dashboard HTML"),
            ("GET  /api/status", "Device status JSON"),
            ("GET  /api/storage", "Query storage data"),
            ("POST /api/storage/export", "Export all storage"),
            ("POST /api/storage/import", "Import storage data"),
            ("POST /api/log", "Write log entry"),
            ("GET  /api/log", "Read log entries"),
            ("GET  /api/routes", "List registered routes"),
            ("GET  /files/", "Static file browser"),
        ]
        guard row < routes.count else { return }
        let (method, desc) = routes[row]
        cell.textLabel?.text = "\(method)  \(desc)"
        cell.textLabel?.font = UIFont(name: "Menlo", size: 12) ?? .systemFont(ofSize: 12)
        cell.textLabel?.textColor = UIColor.darkText
        cell.accessoryType = .disclosureIndicator
    }

    private func configureInfoCell(_ cell: UITableViewCell, at row: Int) {
        switch row {
        case 0:
            cell.textLabel?.text = "App: \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?")"
        case 1:
            cell.textLabel?.text = "Build: \(Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "?")"
        case 2:
            cell.textLabel?.text = "Model: \(UIDevice.current.model)"
        case 3:
            cell.textLabel?.text = "iOS: \(UIDevice.current.systemVersion)"
        default:
            break
        }
        cell.textLabel?.textColor = .gray
        cell.textLabel?.font = UIFont.systemFont(ofSize: 13)
        cell.selectionStyle = .none
    }

    // MARK: - Server Actions

    private func handleServerAction(at row: Int) {
        if row == 0 {
            if server.isRunning {
                server.stop()
                appendLog("Server stopped on port \(server.port)")
                qrCodeImage = nil
                tableView.reloadData()
            } else {
                // start() blocks while accepting connections — run on background queue
                DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                    guard let self = self else { return }
                    let started = self.server.start(port: Self.defaultPort)
                    DispatchQueue.main.async {
                        if started {
                            self.appendLog("Server started on port \(self.server.port)")
                        } else {
                            self.appendLog("ERROR: Failed to start server on port \(Self.defaultPort)")
                        }
                        self.qrCodeImage = nil
                        self.tableView.reloadData()
                    }
                }
            }
        } else if row == 2 && server.isRunning {
            guard let url = BBHttpServerAccess.authorizedURL(path: "/", host: Self.deviceIP(), port: server.port) else {
                showToast("Failed to build URL")
                return
            }
            UIPasteboard.general.string = url.absoluteString
            showToast("Authorized URL copied")
        } else if row == 3 && server.isRunning {
            showEnlargedQr()
        }
    }

    // MARK: - QR Overlay

    private func showEnlargedQr() {
        guard qrOverlay == nil else { return }
        guard let url = BBHttpServerAccess.authorizedURL(path: "/", host: Self.deviceIP(), port: server.port) else {
            showToast("Failed to build URL")
            return
        }
        let urlString = url.absoluteString

        let overlay = UIView(frame: self.view.bounds)
        overlay.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        overlay.backgroundColor = UIColor.black.withAlphaComponent(0.6)

        let cardSize: CGFloat = 300
        let card = UIView(frame: CGRect(x: (overlay.bounds.width - cardSize) / 2,
                                        y: (overlay.bounds.height - cardSize) / 2,
                                        width: cardSize, height: cardSize))
        card.backgroundColor = .white
        card.layer.cornerRadius = 8
        card.clipsToBounds = true
        overlay.addSubview(card)

        let qrSide: CGFloat = 240
        let qrView = UIImageView(frame: CGRect(x: (cardSize - qrSide) / 2, y: 20, width: qrSide, height: qrSide))
        qrView.contentMode = .scaleAspectFit
        // 2x pixel density for crisp modules
        qrView.image = try? BDQrCodeGenerator.generateSquare(urlString, size: qrSide * 2)
        card.addSubview(qrView)

        let label = UILabel(frame: CGRect(x: 12, y: qrView.frame.maxY + 8, width: cardSize - 24, height: 24))
        label.text = urlString
        label.font = UIFont(name: "Menlo", size: 13) ?? .systemFont(ofSize: 13)
        label.textAlignment = .center
        label.textColor = .darkGray
        label.adjustsFontSizeToFitWidth = true
        card.addSubview(label)

        let tap = UITapGestureRecognizer(target: self, action: #selector(onDismissQrOverlay))
        overlay.addGestureRecognizer(tap)

        self.view.addSubview(overlay)
        qrOverlay = overlay
    }

    @objc private func onDismissQrOverlay() {
        qrOverlay?.removeFromSuperview()
        qrOverlay = nil
    }

    // MARK: - Access Control

    private func configureAccessCell(_ cell: UITableViewCell, at row: Int) {
        switch row {
        case 0:
            cell.textLabel?.text = "Access Token: \(BBHttpServerAccess.token)"
            cell.textLabel?.font = UIFont(name: "Menlo", size: 13) ?? .systemFont(ofSize: 13)
            cell.textLabel?.textColor = UIColor(red: 0.2, green: 0.5, blue: 1.0, alpha: 1.0)
            cell.accessoryType = .none
        case 1:
            cell.textLabel?.text = server.isRunning ? "Copy authorized URL" : "Server not running"
            cell.textLabel?.textColor = server.isRunning ? .darkText : .gray
            cell.textLabel?.font = .systemFont(ofSize: 14)
            cell.accessoryType = .none
        default:
            break
        }
    }

    private func handleAccessAction(at row: Int) {
        switch row {
        case 0:
            UIPasteboard.general.string = BBHttpServerAccess.token
            showToast("Access token copied")
        case 1:
            guard server.isRunning else {
                showToast("Start server first")
                return
            }
            guard let url = BBHttpServerAccess.authorizedURL(path: "/", host: Self.deviceIP(), port: server.port) else {
                showToast("Failed to build URL")
                return
            }
            UIPasteboard.general.string = url.absoluteString
            showToast("Authorized URL copied")
        default:
            break
        }
    }

    // MARK: - Route Testing

    private func testRoute(at row: Int) {
        guard server.isRunning else {
            showToast("Start server first")
            return
        }
        let host = Self.deviceIP()
        let port = server.port
        let paths: [String] = [
            "/",
            "/api/status",
            "/api/storage?key=test",
            "/api/storage/export",
            "/api/storage/import",
            "/api/log",
            "/api/log",
            "/api/routes",
            "/files/",
        ]
        guard row < paths.count else { return }
        guard let url = BBHttpServerAccess.authorizedURL(path: paths[row], host: host, port: port) else { return }
        if #available(iOS 10.0, *) {
            UIApplication.shared.open(url)
        } else {
            UIApplication.shared.openURL(url)
        }
    }

    // MARK: - Route Registration

    private func registerRoutes() {
        // Access policy: the shared server fails closed, this installs the
        // per-launch access token and opens the heart rate public API.
        BBHttpServerAccess.apply(to: server)

        // GET / — Dashboard HTML
        server.get("/") { [weak self] _ in
            self?.appendLog("GET /")
            let html = Self.dashboardHTML(port: self?.server.port ?? 0)
            return BDHttpResponse.htmlResponse(html)
        }

        // GET /api/status — Device status JSON
        server.get("/api/status") { [weak self] _ in
            self?.appendLog("GET /api/status")
            let status: [String: Any] = [
                "app_version": Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "",
                "build_version": Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "",
                "device_model": UIDevice.current.model,
                "system_version": UIDevice.current.systemVersion,
                "server_port": self?.server.port ?? 0,
                "server_uptime": ProcessInfo.processInfo.systemUptime,
                "device_ip": Self.deviceIP(),
                "memory_usage": Self.memoryUsage(),
                "disk_usage": Self.diskUsage(),
            ]
            return Self.jsonResponse(status)
        }

        // GET /api/storage — Query storage
        server.get("/api/storage") { [weak self] req in
            self?.appendLog("GET /api/storage")
            if let key = req.value(forQuery: "key") {
                if BDStorageManager.hasStorageDataEntity(key) {
                    let data = BDStorageManager.fetchStorageDataEntity(key)
                    return Self.jsonResponse(["exists": true, "key": key])
                } else {
                    return Self.jsonResponse(["exists": false, "key": key])
                }
            }
            // List storage directory files
            let storagePath = Self.storageDirectory()
            let files = (try? FileManager.default.contentsOfDirectory(atPath: storagePath)) ?? []
            return Self.jsonResponse(["files": files, "count": files.count])
        }

        // POST /api/storage/export — Export all storage
        server.post("/api/storage/export") { [weak self] _ in
            self?.appendLog("POST /api/storage/export")
            let storagePath = Self.storageDirectory()
            let files = (try? FileManager.default.contentsOfDirectory(atPath: storagePath)) ?? []
            var exportData: [[String: Any]] = []
            for file in files {
                let filePath = (storagePath as NSString).appendingPathComponent(file)
                if let data = FileManager.default.contents(atPath: filePath) {
                    exportData.append([
                        "filename": file,
                        "size": data.count,
                        "base64": data.base64EncodedString(),
                    ])
                }
            }
            return Self.jsonResponse(["count": exportData.count, "data": exportData])
        }

        // POST /api/storage/import — Import storage
        server.post("/api/storage/import") { [weak self] req in
            self?.appendLog("POST /api/storage/import")
            guard let json = try? JSONSerialization.jsonObject(with: req.body, options: []) as? [String: Any],
                  let data = json["data"] as? [[String: Any]] else {
                return Self.jsonResponse(["success": false, "error": "Invalid JSON body"], code: 400)
            }
            let storagePath = Self.storageDirectory()
            var imported = 0
            var rejected: [[String: String]] = []
            for item in data {
                guard let filename = item["filename"] as? String else {
                    rejected.append(["filename": "<missing>", "reason": "filenameNotString"])
                    continue
                }
                // The name is whatever the poster typed. `appendingPathComponent` does not
                // collapse `..`, so it has to be adjudicated before it becomes a path:
                // otherwise this route is a "write anywhere in the sandbox" endpoint.
                let destination: String
                switch BDWritePath.resolveName(root: storagePath, fileName: filename) {
                case .allowed(let path):
                    destination = path
                case .rejected(let reason):
                    rejected.append(["filename": filename, "reason": "\(reason)"])
                    continue
                }
                // Staying inside the directory is not the same as being harmless: a legal
                // name still lands on a file the app itself reads back. Cache entries only.
                guard (destination as NSString).pathExtension == BDSharedConstant.kBDStorageDefaultCacheExtension else {
                    rejected.append(["filename": filename, "reason": "extensionNotCache"])
                    continue
                }
                guard let base64 = item["base64"] as? String, let fileData = Data(base64Encoded: base64) else {
                    rejected.append(["filename": filename, "reason": "missingOrInvalidBase64"])
                    continue
                }
                if (fileData as NSData).write(toFile: destination, atomically: true) {
                    imported += 1
                } else {
                    rejected.append(["filename": filename, "reason": "writeFailed"])
                }
            }
            self?.appendLog("Imported \(imported), refused \(rejected.count) of \(data.count) files")
            return Self.jsonResponse(["success": true, "imported": imported, "rejected": rejected, "total": data.count])
        }

        // POST /api/log — Write log
        server.post("/api/log") { [weak self] req in
            if let body = String(data: req.body, encoding: .utf8) {
                self?.appendLog("[Remote] \(body)")
            }
            return Self.jsonResponse(["success": true])
        }

        // GET /api/log — Read logs
        server.get("/api/log") { [weak self] _ in
            self?.appendLog("GET /api/log")
            return Self.jsonResponse(["logs": self?.serverLogs ?? []])
        }

        // GET /api/routes — List routes
        server.get("/api/routes") { [weak self] _ in
            self?.appendLog("GET /api/routes")
            return Self.jsonResponse(["routes": self?.server.routes ?? []])
        }

        // POST /api/command — removed.
        // The route used to execute "restart" (exit(0)) and "gc" on the device,
        // reachable from the LAN without credentials. Remote command execution
        // has no place in a diagnostics server: the route is gone, not gated.

        // GET /files/* — Static file browser (document root)
        server.documentRoot = Self.storageDirectory()
        appendLog("Routes registered (\(server.routes.count) routes)")
    }

    // MARK: - Dashboard HTML

    private static func dashboardHTML(port: UInt16) -> String {
        let ip = deviceIP()
        // Every link carries the access token: the diagnostics API is not
        // anonymous, the dashboard is only reachable with the token.
        let tokenQuery = "?\(BDHttpServerCore.accessTokenQueryName)=\(BBHttpServerAccess.token)"
        return """
        <!DOCTYPE html>
        <html lang="en">
        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <title>SharedKit HttpServer</title>
            <style>
                body { font-family: -apple-system, sans-serif; max-width: 800px; margin: 40px auto; padding: 0 20px; background: #f5f5f7; color: #1d1d1f; }
                h1 { font-size: 28px; }
                .card { background: white; border-radius: 12px; padding: 20px; margin: 16px 0; box-shadow: 0 1px 3px rgba(0,0,0,0.1); }
                .card h2 { font-size: 18px; margin-top: 0; color: #333; }
                table { width: 100%; border-collapse: collapse; }
                th, td { text-align: left; padding: 8px 12px; border-bottom: 1px solid #eee; }
                th { color: #666; font-size: 13px; }
                td { font-size: 14px; }
                code { background: #f0f0f0; padding: 2px 6px; border-radius: 4px; font-size: 13px; }
                .method { display: inline-block; width: 50px; font-weight: bold; color: #007AFF; }
                a { color: #007AFF; text-decoration: none; }
                a:hover { text-decoration: underline; }
                .note { background: #fff8e1; border-left: 4px solid #ffb300; padding: 10px 14px; margin: 16px 0; font-size: 13px; }
            </style>
        </head>
        <body>
            <h1>SharedKit HttpServer</h1>
            <div class="card">
                <h2>Server Status</h2>
                <table>
                    <tr><th>IP</th><td>\(ip)</td></tr>
                    <tr><th>Port</th><td>\(port)</td></tr>
                    <tr><th>URL</th><td><a href="/\(tokenQuery)">http://\(ip):\(port)/\(tokenQuery)</a></td></tr>
                </table>
                <p class="note">This server requires an access token. The links below carry the current token; requests without it are answered with 401.</p>
            </div>
            <div class="card">
                <h2>API Routes</h2>
                <table>
                    <tr><th>Method</th><th>Path</th><th>Description</th></tr>
                    <tr><td><span class="method">GET</span></td><td><a href="/api/status\(tokenQuery)">/api/status</a></td><td>Device status JSON</td></tr>
                    <tr><td><span class="method">GET</span></td><td><a href="/api/storage\(tokenQuery)">/api/storage</a></td><td>Query storage data</td></tr>
                    <tr><td><span class="method">POST</span></td><td>/api/storage/export</td><td>Export all storage</td></tr>
                    <tr><td><span class="method">POST</span></td><td>/api/storage/import</td><td>Import storage data</td></tr>
                    <tr><td><span class="method">POST</span></td><td>/api/log</td><td>Write log entry</td></tr>
                    <tr><td><span class="method">GET</span></td><td><a href="/api/log\(tokenQuery)">/api/log</a></td><td>Read log entries</td></tr>
                    <tr><td><span class="method">GET</span></td><td><a href="/api/routes\(tokenQuery)">/api/routes</a></td><td>List all routes</td></tr>
                    <tr><td><span class="method">GET</span></td><td><a href="/files/\(tokenQuery)">/files/</a></td><td>Static file browser</td></tr>
                </table>
            </div>
            <div class="card">
                <h2>Quick Test</h2>
                <p><a href="/api/status\(tokenQuery)">Check device status</a></p>
                <p><a href="/api/log\(tokenQuery)">View server logs</a></p>
                <p><a href="/api/routes\(tokenQuery)">List all routes</a></p>
            </div>
        </body>
        </html>
        """
    }


    // MARK: - Log

    private func appendLog(_ message: String) {
        let timestamp = Self.logTimestamp()
        let entry = "\(timestamp) \(message)"
        serverLogs.append(entry)
        if serverLogs.count > maxLogCount {
            serverLogs.removeFirst(serverLogs.count - maxLogCount)
        }
    }

    private static func logTimestamp() -> String {
        let fmt = DateFormatter()
        fmt.dateFormat = "HH:mm:ss"
        return "[\(fmt.string(from: Date()))]"
    }

    // MARK: - Helpers

    private static func jsonResponse(_ object: Any, code: Int = 200) -> BDHttpResponse {
        return BDHttpResponse.jsonResponse(object, statusCode: code, options: [.prettyPrinted])
    }

    private static func deviceIP() -> String {
        var en0Address = ""
        var fallbackAddress = ""
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0, let firstAddr = ifaddr else { return "127.0.0.1" }
        defer { freeifaddrs(ifaddr) }
        for ptr in sequence(first: firstAddr, next: { $0.pointee.ifa_next }) {
            guard let sa = ptr.pointee.ifa_addr, sa.pointee.sa_family == UInt8(AF_INET) else { continue }
            let name = String(cString: ptr.pointee.ifa_name)
            // 跳过回环与 VPN/虚拟接口
            guard !name.hasPrefix("lo"), !name.hasPrefix("utun"), !name.hasPrefix("ap"), !name.hasPrefix("bridge") else { continue }
            var hostname = [CChar](repeating: 0, count: Int(NI_MAXHOST))
            getnameinfo(sa, socklen_t(sa.pointee.sa_len), &hostname, socklen_t(hostname.count), nil, 0, NI_NUMERICHOST)
            let ip = String(cString: hostname)
            if name == "en0" { en0Address = ip; break }
            if fallbackAddress.isEmpty { fallbackAddress = ip }
        }
        if !en0Address.isEmpty { return en0Address }
        if !fallbackAddress.isEmpty { return fallbackAddress }
        return "127.0.0.1"
    }

    private static func storageDirectory() -> String {
        let paths = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)
        return paths.first ?? NSTemporaryDirectory()
    }

    private static func memoryUsage() -> String {
        var info = task_vm_info_data_t()
        var count = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size) / 4
        let result = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: 1) {
                task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), $0, &count)
            }
        }
        guard result == KERN_SUCCESS else { return "N/A" }
        let bytes = info.phys_footprint
        return ByteCountFormatter.string(fromByteCount: Int64(bytes), countStyle: .memory)
    }

    private static func diskUsage() -> String {
        guard let attrs = try? FileManager.default.attributesOfFileSystem(forPath: NSHomeDirectory()),
              let total = attrs[.systemSize] as? Int64,
              let free = attrs[.systemFreeSize] as? Int64 else { return "N/A" }
        let used = total - free
        return "\(ByteCountFormatter.string(fromByteCount: used, countStyle: .file)) / \(ByteCountFormatter.string(fromByteCount: total, countStyle: .file))"
    }

    private func showToast(_ message: String) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        self.present(alert, animated: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            alert.dismiss(animated: true)
        }
    }
}

// MARK: - BBHttpServerAccess

/// Access policy of the sample app's shared HTTP server.
///
/// The shared library fails closed: without this policy every request is
/// answered with 401. The diagnostics API (status, storage export/import,
/// logs, route list, file browser) requires the per-launch access token, the
/// heart rate public API is explicitly opened because it is meant to be read
/// by other devices on the LAN.
enum BBHttpServerAccess {

    /// Token required by every protected path. New on every app launch.
    static let token: String = {
        let raw = UUID().uuidString.replacingOccurrences(of: "-", with: "")
        return String(raw.prefix(16))
    }()

    /// Paths served without authentication.
    static let publicPaths: Set<String> = BBHeartRateHttpHandler.publicPaths

    /// Install the policy on the given server.
    static func apply(to server: BDHttpServer) {
        server.accessToken = token
        server.isPasswordProtected = { path in !publicPaths.contains(path) }
        // GET /api/storage/export emits the whole Documents directory as base64 in one
        // JSON body, and the dashboard posts that same body back to /api/storage/import.
        // The library default would refuse the app's own round trip, so this server
        // raises it deliberately — 16 MiB is memory the process holds per connection.
        server.maxContentLengthBytes = 16 * 1024 * 1024
    }

    /// Build an authorized URL for the given path ("/api/storage?key=test" is
    /// accepted, the access token is appended to the query).
    static func authorizedURL(path: String, host: String, port: UInt16) -> URL? {
        let normalized = path.hasPrefix("/") ? path : "/" + path
        guard var components = URLComponents(string: "http://\(host):\(port)\(normalized)") else { return nil }
        var items = components.queryItems ?? []
        items.append(URLQueryItem(name: BDHttpServerCore.accessTokenQueryName, value: token))
        components.queryItems = items
        return components.url
    }
}
