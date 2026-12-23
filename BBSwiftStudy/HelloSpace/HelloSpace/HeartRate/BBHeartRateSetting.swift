//
//  BBHeartRateSetting.swift
//  HelloSpace
//
//  心率悬浮窗设置模型
//

import Foundation
import UIKit

public enum BBHeartRatePosition: Int {
    case top = 0
    case bottom = 1
    case left = 2
    case right = 3
}

public final class BBHeartRateSetting: NSObject {
    public static let shared = BBHeartRateSetting()

    public var bpmNumberSize: CGFloat = 40
    public var bpmNumberColorHex: String = "#FF3366"
    public var bpmLabelSize: CGFloat = 16
    public var bpmLabelColorHex: String = "#FFFFFF"
    public var position: BBHeartRatePosition = .bottom
    public var backgroundOpacity: CGFloat = 0.3
    public var httpPushEnabled: Bool = false
    public var httpPushPort: UInt16 = 8080

    public var bpmNumberColor: UIColor {
        get { return UIColor(hex: bpmNumberColorHex) ?? .red }
        set { bpmNumberColorHex = newValue.toHexString() }
    }

    public var bpmLabelColor: UIColor {
        get { return UIColor(hex: bpmLabelColorHex) ?? .white }
        set { bpmLabelColorHex = newValue.toHexString() }
    }

    private override init() {
        super.init()
        loadSettings()
    }

    public func loadSettings() {
        let defaults = UserDefaults.standard
        bpmNumberSize = CGFloat(defaults.double(forKey: "BBHR_bpmNumberSize"))
        bpmNumberColorHex = defaults.string(forKey: "BBHR_bpmNumberColorHex") ?? "#FF3366"
        bpmLabelSize = CGFloat(defaults.double(forKey: "BBHR_bpmLabelSize"))
        bpmLabelColorHex = defaults.string(forKey: "BBHR_bpmLabelColorHex") ?? "#FFFFFF"
        position = BBHeartRatePosition(rawValue: defaults.integer(forKey: "BBHR_position")) ?? .bottom
        backgroundOpacity = CGFloat(defaults.double(forKey: "BBHR_backgroundOpacity"))
        httpPushEnabled = defaults.bool(forKey: "BBHR_httpPushEnabled")
        httpPushPort = UInt16(defaults.integer(forKey: "BBHR_httpPushPort"))
    }

    public func saveSettings() {
        let defaults = UserDefaults.standard
        defaults.set(Double(bpmNumberSize), forKey: "BBHR_bpmNumberSize")
        defaults.set(bpmNumberColorHex, forKey: "BBHR_bpmNumberColorHex")
        defaults.set(Double(bpmLabelSize), forKey: "BBHR_bpmLabelSize")
        defaults.set(bpmLabelColorHex, forKey: "BBHR_bpmLabelColorHex")
        defaults.set(position.rawValue, forKey: "BBHR_position")
        defaults.set(Double(backgroundOpacity), forKey: "BBHR_backgroundOpacity")
        defaults.set(httpPushEnabled, forKey: "BBHR_httpPushEnabled")
        defaults.set(Int(httpPushPort), forKey: "BBHR_httpPushPort")
    }
}

// MARK: - Hex Helpers

private extension UIColor {
    convenience init?(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.hasPrefix("#") ? String(hexSanitized.dropFirst()) : hexSanitized
        var rgb: UInt64 = 0
        guard Scanner(string: hexSanitized).scanHexInt64(&rgb) else { return nil }
        let length = hexSanitized.count
        switch length {
        case 6:
            self.init(red: CGFloat((rgb & 0xFF0000) >> 16) / 255,
                      green: CGFloat((rgb & 0x00FF00) >> 8) / 255,
                      blue: CGFloat(rgb & 0x0000FF) / 255,
                      alpha: 1.0)
        case 8:
            self.init(red: CGFloat((rgb & 0xFF000000) >> 24) / 255,
                      green: CGFloat((rgb & 0x00FF0000) >> 16) / 255,
                      blue: CGFloat((rgb & 0x0000FF00) >> 8) / 255,
                      alpha: CGFloat(rgb & 0x000000FF) / 255)
        default:
            return nil
        }
    }

    func toHexString() -> String {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        guard getRed(&r, green: &g, blue: &b, alpha: &a) else { return "#000000" }
        let rgb: Int = (Int(r * 255) << 16) | (Int(g * 255) << 8) | Int(b * 255)
        return String(format: "#%06X", rgb)
    }
}
