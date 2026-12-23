//
//  BBHeartRateVideoRenderer.swift
//  HelloSpace
//
//  心率视频帧生成，用于 PiP 悬浮窗显示。
//

import Foundation
import UIKit
import AVFoundation

public final class BBHeartRateVideoRenderer {
    public static let shared = BBHeartRateVideoRenderer()

    private let videoSize = CGSize(width: 240, height: 160)
    private let fps: Int32 = 15
    private let duration: TimeInterval = 2.0
    private let backgroundOpacity: CGFloat = 0.7

    private init() {}

    @available(iOS 11.0, *)
    public func generateVideo(heartRate: Int,
                              fontSize: CGFloat,
                              fontColor: UIColor,
                              backgroundColor: UIColor,
                              position: BBHeartRatePosition) -> URL? {
        let tempDir = NSTemporaryDirectory()
        let fileName = "pip_hr_\(Date().timeIntervalSince1970).mp4"
        let fileURL = URL(fileURLWithPath: tempDir).appendingPathComponent(fileName)

        let totalFrames = Int(Double(fps) * duration)
        guard let writer = try? AVAssetWriter(outputURL: fileURL, fileType: .mp4) else {
            return nil
        }

        let settings: [String: Any] = [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: videoSize.width,
            AVVideoHeightKey: videoSize.height,
        ]

        let writerInput = AVAssetWriterInput(mediaType: .video, outputSettings: settings)
        let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: writerInput,
                                                            sourcePixelBufferAttributes: nil)

        writer.add(writerInput)
        writer.startWriting()
        writer.startSession(atSourceTime: .zero)

        let frameDuration = CMTime(value: 1, timescale: fps)
        var frameIndex = 0

        while frameIndex < totalFrames {
            if writerInput.isReadyForMoreMediaData {
                let presentationTime = CMTime(value: CMTimeValue(frameIndex), timescale: fps)
                let image = renderFrame(heartRate: heartRate,
                                        fontSize: fontSize,
                                        fontColor: fontColor,
                                        backgroundColor: backgroundColor,
                                        position: position)
                guard let pixelBuffer = image.pixelBuffer(size: videoSize) else {
                    frameIndex += 1
                    continue
                }
                adaptor.append(pixelBuffer, withPresentationTime: presentationTime)
                frameIndex += 1
            } else {
                Thread.sleep(forTimeInterval: 0.01)
            }
        }

        writerInput.markAsFinished()
        writer.finishWriting {
            if writer.status != .completed {
                try? FileManager.default.removeItem(at: fileURL)
            }
        }

        return writer.status == .completed ? fileURL : nil
    }

    private func renderFrame(heartRate: Int,
                             fontSize: CGFloat,
                             fontColor: UIColor,
                             backgroundColor: UIColor,
                             position: BBHeartRatePosition) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: videoSize)
        return renderer.image { ctx in
            backgroundColor.withAlphaComponent(backgroundOpacity).setFill()
            ctx.fill(CGRect(origin: .zero, size: videoSize))

            let numberText = "\(heartRate)"
            let labelText = "BPM"

            let numberFont = UIFont.boldSystemFont(ofSize: fontSize)
            let labelFont = UIFont.systemFont(ofSize: fontSize * 0.4)

            let numberAttr: [NSAttributedString.Key: Any] = [
                .font: numberFont,
                .foregroundColor: fontColor,
            ]
            let labelAttr: [NSAttributedString.Key: Any] = [
                .font: labelFont,
                .foregroundColor: fontColor,
            ]

            let numberSize = numberText.size(withAttributes: numberAttr)
            let labelSize = labelText.size(withAttributes: labelAttr)

            let totalHeight = numberSize.height + labelSize.height + 4
            let startY: CGFloat
            switch position {
            case .top:
                startY = 20
            case .bottom:
                startY = videoSize.height - totalHeight - 20
            case .left, .right:
                startY = (videoSize.height - totalHeight) / 2
            }

            let numberOrigin = CGPoint(x: (videoSize.width - numberSize.width) / 2, y: startY)
            let labelOrigin = CGPoint(x: (videoSize.width - labelSize.width) / 2,
                                      y: startY + numberSize.height + 4)

            numberText.draw(at: numberOrigin, withAttributes: numberAttr)
            labelText.draw(at: labelOrigin, withAttributes: labelAttr)
        }
    }
}

// MARK: - UIImage Pixel Buffer

private extension UIImage {
    func pixelBuffer(size: CGSize) -> CVPixelBuffer? {
        var pixelBuffer: CVPixelBuffer?
        let attrs: [String: Any] = [
            kCVPixelBufferCGImageCompatibilityKey as String: true,
            kCVPixelBufferCGBitmapContextCompatibilityKey as String: true,
        ]
        let status = CVPixelBufferCreate(kCFAllocatorDefault,
                                         Int(size.width),
                                         Int(size.height),
                                         kCVPixelFormatType_32ARGB,
                                         attrs as CFDictionary,
                                         &pixelBuffer)
        guard status == kCVReturnSuccess, let buffer = pixelBuffer else {
            return nil
        }

        CVPixelBufferLockBaseAddress(buffer, [])
        defer { CVPixelBufferUnlockBaseAddress(buffer, []) }

        let rgbColorSpace = CGColorSpaceCreateDeviceRGB()
        guard let context = CGContext(data: CVPixelBufferGetBaseAddress(buffer),
                                       width: Int(size.width),
                                       height: Int(size.height),
                                       bitsPerComponent: 8,
                                       bytesPerRow: CVPixelBufferGetBytesPerRow(buffer),
                                       space: rgbColorSpace,
                                       bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue) else {
            return nil
        }

        context.clear(CGRect(origin: .zero, size: size))
        context.draw(cgImage!, in: CGRect(origin: .zero, size: size))

        return buffer
    }
}
