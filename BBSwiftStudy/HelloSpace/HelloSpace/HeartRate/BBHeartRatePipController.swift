//
//  BBHeartRatePipController.swift
//  HelloSpace
//
//  画中画悬浮窗控制器。
//

import Foundation
import UIKit
import AVKit

public protocol BBHeartRatePipControllerDelegate: NSObjectProtocol {
    func pipControllerDidStart(_ controller: BBHeartRatePipController)
    func pipControllerDidStop(_ controller: BBHeartRatePipController)
    func pipController(_ controller: BBHeartRatePipController, failedWithError error: Error)
}

public final class BBHeartRatePipController: NSObject {
    public weak var delegate: BBHeartRatePipControllerDelegate?

    private var player: AVQueuePlayer?
    private var playerLayer: AVPlayerLayer?
    private var pictureInPictureController: AVPictureInPictureController?
    private var videoURL: URL?
    private var looper: AVPlayerLooper?

    public var isActive: Bool {
        return pictureInPictureController?.isPictureInPictureActive ?? false
    }

    public func start(with videoURL: URL) -> Bool {
        guard let url = URL(string: videoURL.absoluteString) else { return false }

        if let currentPlayer = player {
            currentPlayer.pause()
            currentPlayer.replaceCurrentItem(with: nil)
        }

        self.videoURL = url

        let asset = AVAsset(url: url)
        let item = AVPlayerItem(asset: asset)
        player = AVQueuePlayer(items: [item])

        if let playerLayer = playerLayer {
            playerLayer.removeFromSuperlayer()
        }

        playerLayer = AVPlayerLayer(player: player)
        playerLayer?.frame = CGRect(x: 0, y: 0, width: 8, height: 8)
        playerLayer?.backgroundColor = UIColor.clear.cgColor
        playerLayer?.opacity = 0.01

        if let layer = playerLayer, let window = UIApplication.shared.keyWindow {
            window.layer.addSublayer(layer)
        }

        if #available(iOS 10.0, *) {
            looper = AVPlayerLooper(player: player!, templateItem: item)
        } else {
            NotificationCenter.default.addObserver(forName: .AVPlayerItemDidPlayToEndTime,
                                                   object: item,
                                                   queue: .main) { [weak self] _ in
                self?.player?.seek(to: .zero)
                self?.player?.play()
            }
        }

        if AVPictureInPictureController.isPictureInPictureSupported() {
            pictureInPictureController = AVPictureInPictureController(playerLayer: playerLayer!)
            pictureInPictureController?.delegate = self
            player?.play()
            pictureInPictureController?.startPictureInPicture()
            return true
        } else {
            delegate?.pipController(self, failedWithError: NSError(domain: "BBHeartRatePip",
                                                                   code: -1,
                                                                   userInfo: [NSLocalizedDescriptionKey: "PiP not supported"]))
            return false
        }
    }

    public func stop() {
        pictureInPictureController?.stopPictureInPicture()
        player?.pause()
        player?.replaceCurrentItem(with: nil)
        playerLayer?.removeFromSuperlayer()
        playerLayer = nil
        player = nil
        looper = nil
        pictureInPictureController = nil
    }
}

extension BBHeartRatePipController: AVPictureInPictureControllerDelegate {
    public func pictureInPictureControllerDidStartPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        delegate?.pipControllerDidStart(self)
    }

    public func pictureInPictureControllerDidStopPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        delegate?.pipControllerDidStop(self)
    }

    public func pictureInPictureController(_ pictureInPictureController: AVPictureInPictureController,
                                           failedToStartPictureInPictureWithError error: Error) {
        delegate?.pipController(self, failedWithError: error)
    }
}
