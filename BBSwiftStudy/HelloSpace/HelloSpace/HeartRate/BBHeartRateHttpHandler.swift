//
//  BBHeartRateHttpHandler.swift
//  HelloSpace
//
//  HTTP route handler providing heart rate data API.
//

import Foundation
import UIKit
import SharedKit

public final class BBHeartRateHttpHandler {
    public static let shared = BBHeartRateHttpHandler()

    /// Paths served without authentication: the heart rate API is meant to be
    /// read by other devices on the LAN, so it is explicitly opened while
    /// every other path of the shared server requires the access token.
    public static let publicPaths: Set<String> = ["/heartbeat", "/heartbeat.json", "/live"]

    private weak var controller: BBHeartRateController?

    private init() {}

    public func registerRoutes(to server: BDHttpServer, controller: BBHeartRateController) {
        self.controller = controller

        server["/heartbeat"] = { [weak self] request in
            guard let bpm = self?.controller?.heartRate else {
                return BDHttpResponse.textResponse("0")
            }
            return BDHttpResponse.textResponse("\(bpm)")
        }

        server["/heartbeat.json"] = { [weak self] request in
            guard let controller = self?.controller else {
                return BDHttpResponse.jsonResponse(["error": "not available"])
            }
            let json: [String: Any] = [
                "bpm": controller.heartRate,
                "isContact": controller.isContact,
                "lastUpdate": ISO8601DateFormatter().string(from: controller.lastUpdateTime ?? Date()),
                "timestamp": Int(Date().timeIntervalSince1970),
            ]
            return BDHttpResponse.jsonResponse(json)
        }

        server["/live"] = { [weak self] request in
            return self?.handleLive() ?? BDHttpResponse.textResponse("unavailable", statusCode: 500)
        }

        server["/"] = { [weak self] request in
            return self?.handleIndex() ?? BDHttpResponse.textResponse("unavailable", statusCode: 500)
        }
    }

    public func unregisterRoutes(from server: BDHttpServer) {
        server["/heartbeat"] = nil
        server["/heartbeat.json"] = nil
        server["/live"] = nil
        server["/"] = nil
    }

    private func handleLive() -> BDHttpResponse {
        guard let bpm = controller?.heartRate else {
            return BDHttpResponse.textResponse("Heart Rate: -- BPM")
        }
        let html = """
        <!DOCTYPE html>
        <html>
        <head>
            <meta charset="utf-8">
            <meta name="viewport" content="width=device-width, initial-scale=1">
            <title>Heart Rate Live</title>
            <style>
                body { background: #1a1a1a; color: #fff; font-family: -apple-system; display: flex; justify-content: center; align-items: center; height: 100vh; margin: 0; }
                .container { text-align: center; }
                .bpm { font-size: 72px; font-weight: bold; color: #FF3366; }
                .label { font-size: 24px; color: #aaa; }
            </style>
        </head>
        <body>
            <div class="container">
                <div class="bpm" id="bpm">--</div>
                <div class="label">BPM</div>
            </div>
            <script>
                setInterval(function() {
                    fetch('/heartbeat.json')
                        .then(r => r.json())
                        .then(d => document.getElementById('bpm').textContent = d.bpm);
                }, 1000);
            </script>
        </body>
        </html>
        """
        return BDHttpResponse.htmlResponse(html)
    }

    private func handleIndex() -> BDHttpResponse {
        let html = """
        <!DOCTYPE html>
        <html>
        <head>
            <meta charset="utf-8">
            <title>Heart Rate API</title>
            <style>
                body { font-family: -apple-system; max-width: 600px; margin: 40px auto; padding: 0 20px; }
                h1 { color: #333; }
                .endpoint { background: #f5f5f5; padding: 12px; margin: 8px 0; border-radius: 8px; }
                .method { color: #0066cc; font-weight: bold; }
                .path { font-family: monospace; }
            </style>
        </head>
        <body>
            <h1>Heart Rate API</h1>
            <div class="endpoint">
                <span class="method">GET</span> <span class="path">/heartbeat</span><br>
                Returns plain text BPM value
            </div>
            <div class="endpoint">
                <span class="method">GET</span> <span class="path">/heartbeat.json</span><br>
                Returns JSON format heart rate data
            </div>
            <div class="endpoint">
                <span class="method">GET</span> <span class="path">/live</span><br>
                Real-time heart rate web page
            </div>
        </body>
        </html>
        """
        return BDHttpResponse.htmlResponse(html)
    }
}
