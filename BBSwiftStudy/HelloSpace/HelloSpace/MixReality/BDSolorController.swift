//
//  BDSolorController.swift
//  HelloSpace
//
//  Created by HEYRIX on 2016.01.27.
//  Copyright © 2016 HiX Studio. All rights reserved.
//

import UIKit
import SharedKit
import Foundation
import ARKit
import SceneKit

#if !targetEnvironment(macCatalyst)

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// MARK: - BDSolorController Class
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// BDSolorController.h
// HelloSpace
//
// Created by HEYRIX on 2016.01.27.
// Copyright © 2016 HiX Studio. All rights reserved.
//

/// BDSolorController 类
/// 继承自 BDSharedControllerBase1，提供卡板模式功能
/// - Note: 支持 iOS 9 及以上系统，所有公开接口均支持 Objective-C 调用
@available(iOS 11.3, *)
@objc public class BDSolorController: BDSharedControllerBase2, ARSCNViewDelegate, ARSessionDelegate {
    
    // MARK: - 属性
    // MARK: - 实例变量
        
    /// 节点添加状态标志
    private var addedNode: Bool = false
    
    // MARK: - AR视图属性
    
    /// AR主视图：展示3D界面
    @objc public var arSCNView: ARSCNView!
    
    /// 左眼AR视图（用于立体显示）
    @objc public var arLeftView: ARSCNView!
    
    /// 右眼AR视图（用于立体显示）
    @objc public var arRightView: ARSCNView!
    
    // MARK: - AR会话属性
    
    /// AR会话，负责管理相机追踪配置及3D相机坐标
    @objc public var arSession: ARSession!
    
    /// 会话追踪配置
    @objc public var arSessionConfiguration: ARWorldTrackingConfiguration!
    
    // MARK: - 太阳系节点对象
    
    /// 太阳节点
    @objc public var sunNode: SCNNode!
    
    /// 左眼太阳节点
    @objc public var sunNodeL: SCNNode!
    
    /// 地球节点
    @objc public var earthNode: SCNNode!
    
    /// 左眼地球节点
    @objc public var earthNodeL: SCNNode!
    
    /// 月球节点
    @objc public var moonNode: SCNNode!
    
    /// 左眼月球节点
    @objc public var moonNodeL: SCNNode!
    
    /// 火星节点
    @objc public var marsNode: SCNNode!
    
    /// 左眼火星节点
    @objc public var marsNodeL: SCNNode!
    
    /// 水星节点
    @objc public var mercuryNode: SCNNode!
    
    /// 左眼水星节点
    @objc public var mercuryNodeL: SCNNode!
    
    /// 金星节点
    @objc public var venusNode: SCNNode!
    
    /// 左眼金星节点
    @objc public var venusNodeL: SCNNode!
    
    /// 木星节点
    @objc public var jupiterNode: SCNNode!
    
    /// 左眼木星节点
    @objc public var jupiterNodeL: SCNNode!
    
    /// 木星环节点
    @objc public var jupiterLoopNode: SCNNode!
    
    /// 左眼木星环节点
    @objc public var jupiterLoopNodeL: SCNNode!
    
    /// 木星组节点
    @objc public var jupiterGroupNode: SCNNode!
    
    /// 左眼木星组节点
    @objc public var jupiterGroupNodeL: SCNNode!
    
    /// 土星节点
    @objc public var saturnNode: SCNNode!
    
    /// 左眼土星节点
    @objc public var saturnNodeL: SCNNode!
    
    /// 土星环节点
    @objc public var saturnLoopNode: SCNNode!
    
    /// 左眼土星环节点
    @objc public var saturnLoopNodeL: SCNNode!
    
    /// 土星组节点
    @objc public var sartunGruopNode: SCNNode!
    
    /// 左眼土星组节点
    @objc public var sartunGruopNodeL: SCNNode!
    
    /// 天王星节点
    @objc public var uranusNode: SCNNode!
    
    /// 左眼天王星节点
    @objc public var uranusNodeL: SCNNode!
    
    /// 天王星环节点
    @objc public var uranusLoopNode: SCNNode!
    
    /// 左眼天王星环节点
    @objc public var uranusLoopNodeL: SCNNode!
    
    /// 天王星组节点
    @objc public var uranusGroupNode: SCNNode!
    
    /// 左眼天王星组节点
    @objc public var uranusGroupNodeL: SCNNode!
    
    /// 海王星节点
    @objc public var neptuneNode: SCNNode!
    
    /// 左眼海王星节点
    @objc public var neptuneNodeL: SCNNode!
    
    /// 海王星环节点
    @objc public var neptuneLoopNode: SCNNode!
    
    /// 左眼海王星环节点
    @objc public var neptuneLoopNodeL: SCNNode!
    
    /// 海王星组节点
    @objc public var neptuneGroupNode: SCNNode!
    
    /// 左眼海王星组节点
    @objc public var neptuneGroupNodeL: SCNNode!
    
    /// 冥王星节点
    @objc public var plutoNode: SCNNode!
    
    /// 左眼冥王星节点
    @objc public var plutoNodeL: SCNNode!
    
    /// 地球组节点
    @objc public var earthGroupNode: SCNNode!
    
    /// 左眼地球组节点
    @objc public var earthGroupNodeL: SCNNode!
    
    /// 太阳光晕节点
    @objc public var sunHaloNode: SCNNode!
    
    /// 左眼太阳光晕节点
    @objc public var sunHaloNodeL: SCNNode!
    
    /// 卡板模式标志
    /// - Note: 表示是否启用卡板模式，默认为 false
    @objc public var isCardBoard: Bool = false
        
    // MARK: - 初始化方法
    
    /// 使用卡板模式状态初始化
    /// - Parameter isCardBoard: 卡板模式初始状态
    @objc public convenience init(isCardBoard: Bool) {
        self.init(isCardBoard: isCardBoard)
        self.isCardBoard = isCardBoard
        setupARKitComponents()
    }
    
    /// 使用编码器初始化（支持 NSCoding）
    /// - Parameter aDecoder: 解码器
    @objc public required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        // 解码卡板模式状态，如果不存在则默认为 false
        self.isCardBoard = aDecoder.decodeBool(forKey: "isCardBoard")
        setupARKitComponents()
    }
    
    private func setupARKitComponents() {
        // 检查ARKit可用性
        guard ARWorldTrackingConfiguration.isSupported else {
            print("设备不支持ARKit")
            return
        }
        
        // 初始化AR视图
        self.arSCNView = ARSCNView()
        self.arLeftView = ARSCNView()
        self.arRightView = ARSCNView()
        
        // 设置代理
        self.arSCNView.delegate = self
        self.arLeftView.delegate = self
        self.arRightView.delegate = self
        
        // 初始化AR会话
        self.arSession = ARSession()
        self.arSession.delegate = self
        
        // 配置AR会话
        self.arSessionConfiguration = ARWorldTrackingConfiguration()
        self.arSessionConfiguration.planeDetection = [.horizontal, .vertical]
        
        // 将会话分配给AR视图
        self.arSCNView.session = self.arSession
        self.arLeftView.session = self.arSession
        self.arRightView.session = self.arSession
        
        // 初始化所有节点
        initializeSolarSystemNodes()
    }
    
    /// 初始化太阳系节点
    private func initializeSolarSystemNodes() {
        // 初始化太阳节点
        self.sunNode = SCNNode()
        self.sunNodeL = SCNNode()
        
        // 初始化地球节点
        self.earthNode = SCNNode()
        self.earthNodeL = SCNNode()
        
        // 初始化月球节点
        self.moonNode = SCNNode()
        self.moonNodeL = SCNNode()
        
        // 初始化火星节点
        self.marsNode = SCNNode()
        self.marsNodeL = SCNNode()
        
        // 初始化水星节点
        self.mercuryNode = SCNNode()
        self.mercuryNodeL = SCNNode()
        
        // 初始化金星节点
        self.venusNode = SCNNode()
        self.venusNodeL = SCNNode()
        
        // 初始化木星节点
        self.jupiterNode = SCNNode()
        self.jupiterNodeL = SCNNode()
        self.jupiterLoopNode = SCNNode()
        self.jupiterLoopNodeL = SCNNode()
        self.jupiterGroupNode = SCNNode()
        self.jupiterGroupNodeL = SCNNode()
        
        // 初始化土星节点
        self.saturnNode = SCNNode()
        self.saturnNodeL = SCNNode()
        self.saturnLoopNode = SCNNode()
        self.saturnLoopNodeL = SCNNode()
        self.sartunGruopNode = SCNNode()
        self.sartunGruopNodeL = SCNNode()
        
        // 初始化天王星节点
        self.uranusNode = SCNNode()
        self.uranusNodeL = SCNNode()
        self.uranusLoopNode = SCNNode()
        self.uranusLoopNodeL = SCNNode()
        self.uranusGroupNode = SCNNode()
        self.uranusGroupNodeL = SCNNode()
        
        // 初始化海王星节点
        self.neptuneNode = SCNNode()
        self.neptuneNodeL = SCNNode()
        self.neptuneLoopNode = SCNNode()
        self.neptuneLoopNodeL = SCNNode()
        self.neptuneGroupNode = SCNNode()
        self.neptuneGroupNodeL = SCNNode()
        
        // 初始化冥王星节点
        self.plutoNode = SCNNode()
        self.plutoNodeL = SCNNode()
        
        // 初始化地球组节点
        self.earthGroupNode = SCNNode()
        self.earthGroupNodeL = SCNNode()
        
        // 初始化太阳光晕节点
        self.sunHaloNode = SCNNode()
        self.sunHaloNodeL = SCNNode()
    }
    
    // MARK: - AR会话控制方法
        
    /// 启动AR会话
    @objc public func startARSession() {
        guard let configuration = self.arSessionConfiguration else { return }
        
        // 检查相机权限
        AVCaptureDevice.requestAccess(for: .video) { granted in
            DispatchQueue.main.async {
                if granted {
                    self.arSession.run(configuration)
                } else {
                    print("相机权限被拒绝")
                }
            }
        }
    }
    
    /// 暂停AR会话
    @objc public func pauseARSession() {
        self.arSession.pause()
    }
    
    /// 重置AR会话
    @objc public func resetARSession() {
        guard let configuration = self.arSessionConfiguration else { return }
        self.arSession.run(configuration, options: [.resetTracking, .removeExistingAnchors])
    }
    
    // MARK: - 太阳系场景构建方法
    
    /// 构建太阳系场景
    @objc public func buildSolarSystemScene() {
        //guard let scene = self.arSCNView.scene else { return }
        let scene = self.arSCNView.scene
        // 清空现有节点
        scene.rootNode.childNodes.forEach {
            $0.removeFromParentNode()
        }
        // 构建太阳系 hierarchy
        buildSolarSystemHierarchy()
        // 标记节点已添加
        self.addedNode = true
    }
    
    /// 构建太阳系层级结构
    private func buildSolarSystemHierarchy() {
        // 这里实现太阳系行星的层级结构构建
        // 由于具体实现逻辑未提供，这里保持框架结构
        
        // 示例：创建太阳并添加到场景
        let sunGeometry = SCNSphere(radius: 0.1)
        sunGeometry.firstMaterial?.diffuse.contents = UIColor.red
        self.sunNode.geometry = sunGeometry
        self.arSCNView.scene.rootNode.addChildNode(self.sunNode)
        
        // 类似地创建其他行星...
    }
    
    /// 清除太阳系场景
    @objc public func clearSolarSystemScene() {
        //guard let scene = self.arSCNView.scene else { return }
        let scene = self.arSCNView.scene
        // 移除所有子节点
        scene.rootNode.childNodes.forEach {
            $0.removeFromParentNode()
        }
        // 重置节点添加状态
        self.addedNode = false
    }
    
    // MARK: - 视图生命周期管理
    
    /// 视图将要显示时调用
    @objc public func viewWillAppear() {
        self.startARSession()
    }
    
    /// 视图将要消失时调用
    @objc public func viewWillDisappear() {
        self.pauseARSession()
    }
    
    // MARK: - 立体显示支持
    
    /// 配置立体显示模式
    /// - Parameter enabled: 是否启用立体显示
    @objc public func setupStereoDisplay(_ enabled: Bool) {
        if enabled {
            // 配置左右眼视图用于立体显示
            // 具体实现取决于硬件支持
        } else {
            // 使用单视图模式
        }
    }
    
    // MARK: - 内存管理
    
    /// 释放资源
    @objc public func cleanup() {
        self.pauseARSession()
        self.clearSolarSystemScene()
        
        // 释放节点引用
        releaseAllNodes()
    }
    
    /// 释放所有节点引用
    private func releaseAllNodes() {
        // 释放所有节点引用
        self.sunNode = nil
        self.sunNodeL = nil
        self.earthNode = nil
        self.earthNodeL = nil
        self.moonNode = nil
        self.moonNodeL = nil
        self.marsNode = nil
        self.marsNodeL = nil
        self.mercuryNode = nil
        self.mercuryNodeL = nil
        self.venusNode = nil
        self.venusNodeL = nil
        self.jupiterNode = nil
        self.jupiterNodeL = nil
        self.jupiterLoopNode = nil
        self.jupiterLoopNodeL = nil
        self.jupiterGroupNode = nil
        self.jupiterGroupNodeL = nil
        self.saturnNode = nil
        self.saturnNodeL = nil
        self.saturnLoopNode = nil
        self.saturnLoopNodeL = nil
        self.sartunGruopNode = nil
        self.sartunGruopNodeL = nil
        self.uranusNode = nil
        self.uranusNodeL = nil
        self.uranusLoopNode = nil
        self.uranusLoopNodeL = nil
        self.uranusGroupNode = nil
        self.uranusGroupNodeL = nil
        self.neptuneNode = nil
        self.neptuneNodeL = nil
        self.neptuneLoopNode = nil
        self.neptuneLoopNodeL = nil
        self.neptuneGroupNode = nil
        self.neptuneGroupNodeL = nil
        self.plutoNode = nil
        self.plutoNodeL = nil
        self.earthGroupNode = nil
        self.earthGroupNodeL = nil
        self.sunHaloNode = nil
        self.sunHaloNodeL = nil
    }
    
    // MARK: - NSCoding 协议支持
    
    /// 编码方法
    /// - Parameter aCoder: 编码器
    @objc public override func encode(with aCoder: NSCoder) {
        super.encode(with: aCoder)
        aCoder.encode(isCardBoard, forKey: "isCardBoard")
    }
    
    // MARK: - 描述信息
    
    /// 对象描述信息
    @objc public override var description: String {
        return "BDSolorController(isCardBoard: \(isCardBoard), addedNode: \(addedNode))"
    }
        
    /// 设置太阳系组件
    private func setupSolarSystemComponents() {
        // 初始化所有节点
        initializeSolarSystemNodes()
        // 配置AR组件（仅在iOS 11+可用）
        setupARKitComponents()
    }
        
        /// 初始化太阳系节点
//        private func initializeSolarSystemNodes() {
//            // 初始化所有行星节点
//            sunNode = SCNNode()
//            sunNodeL = SCNNode()
//
//            mercuryNode = SCNNode()
//            mercuryNodeL = SCNNode()
//
//            venusNode = SCNNode()
//            venusNodeL = SCNNode()
//
//            earthNode = SCNNode()
//            earthNodeL = SCNNode()
//
//            moonNode = SCNNode()
//            moonNodeL = SCNNode()
//
//            marsNode = SCNNode()
//            marsNodeL = SCNNode()
//
//            jupiterNode = SCNNode()
//            jupiterNodeL = SCNNode()
//
//            saturnNode = SCNNode()
//            saturnNodeL = SCNNode()
//
//            uranusNode = SCNNode()
//            uranusNodeL = SCNNode()
//
//            neptuneNode = SCNNode()
//            neptuneNodeL = SCNNode()
//
//            plutoNode = SCNNode()
//            plutoNodeL = SCNNode()
//
//            earthGroupNode = SCNNode()
//            earthGroupNodeL = SCNNode()
//
//            sartunGruopNode = SCNNode()
//            sartunGruopNodeL = SCNNode()
//
//            sunHaloNode = SCNNode()
//            sunHaloNodeL = SCNNode()
//        }
        
        /// 设置ARKit组件（iOS 11+）
//        @available(iOS 11.0, *)
//        private func setupARKitComponents() {
//            // 初始化AR视图
//            arSCNView = ARSCNView()
//            arLeftView = ARSCNView()
//            arRightView = ARSCNView()
//
//            // 初始化AR会话
//            arSession = ARSession()
//
//            // 配置AR会话
//            arSessionConfiguration = ARWorldTrackingConfiguration()
//            arSessionConfiguration.planeDetection = [.horizontal, .vertical]
//            arSessionConfiguration.lightEstimationEnabled = true
//        }
        
    // MARK: - 生命周期方法
    
    /// 视图加载完成方法
    @objc public override func viewDidLoad() {
        super.viewDidLoad()
        // 进行任何额外的设置
    }
    
    /// 视图将要显示方法
    /// - Parameter animated: 是否动画显示
    @objc public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        // 当VR镜头模式下，显示左边视图
        if isCardBoard {
            view.addSubview(arLeftView)
        }
        view.addSubview(arRightView)
        
        initNode()
        
        // 启动AR会话（iOS 11+）
        arSession.run(arSessionConfiguration)
    }
    
    /// 内存警告处理方法
    @objc public override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // 释放任何可以重新创建的资源
    }
        
    // MARK: - 节点初始化方法
    
    /// 使用左节点初始化
    /// - Parameter scnView: 场景视图
    @objc public func initWithLeftNode(_ scnView: SCNView) {
        // 初始化左眼节点
        sunNodeL = SCNNode()
        mercuryNodeL = SCNNode()
        venusNodeL = SCNNode()
        earthNodeL = SCNNode()
        moonNodeL = SCNNode()
        marsNodeL = SCNNode()
        earthGroupNodeL = SCNNode()
        jupiterNodeL = SCNNode()
        saturnNodeL = SCNNode()
        sartunGruopNodeL = SCNNode()
        uranusNodeL = SCNNode()
        neptuneNodeL = SCNNode()
        plutoNodeL = SCNNode()
        
        // 设置几何体
        sunNodeL.geometry = SCNSphere(radius: 0.25)
        mercuryNodeL.geometry = SCNSphere(radius: 0.02)
        venusNodeL.geometry = SCNSphere(radius: 0.04)
        marsNodeL.geometry = SCNSphere(radius: 0.03)
        earthNodeL.geometry = SCNSphere(radius: 0.05)
        moonNodeL.geometry = SCNSphere(radius: 0.01)
        jupiterNodeL.geometry = SCNSphere(radius: 0.15)
        saturnNodeL.geometry = SCNSphere(radius: 0.12)
        uranusNodeL.geometry = SCNSphere(radius: 0.09)
        neptuneNodeL.geometry = SCNSphere(radius: 0.08)
        plutoNodeL.geometry = SCNSphere(radius: 0.04)
        
        moonNodeL.position = SCNVector3(0.1, 0, 0)
        earthGroupNodeL.addChildNode(earthNodeL)
        sartunGruopNodeL.addChildNode(saturnNodeL)
        
        // 添加土星环
        let saturnLoopNodeL = SCNNode()
        saturnLoopNodeL.opacity = 0.4
        saturnLoopNodeL.geometry = SCNBox(width: 0.6, height: 0, length: 0.6, chamferRadius: 0)
        saturnLoopNodeL.geometry?.firstMaterial?.diffuse.contents = "SceneAssets.scnassets/Solor/saturn_loop.png"
        saturnLoopNodeL.geometry?.firstMaterial?.diffuse.mipFilter = .linear
        saturnLoopNodeL.rotation = SCNVector4(-0.5, -1, 0, Float.pi / 2)
        saturnLoopNodeL.geometry?.firstMaterial?.lightingModel = .constant
        sartunGruopNodeL.addChildNode(saturnLoopNodeL)
        
        // 设置行星位置
        mercuryNodeL.position = SCNVector3(0.4, 0, 0)
        venusNodeL.position = SCNVector3(0.6, 0, 0)
        earthGroupNodeL.position = SCNVector3(0.8, 0, 0)
        marsNodeL.position = SCNVector3(1.0, 0, 0)
        jupiterNodeL.position = SCNVector3(1.4, 0, 0)
        sartunGruopNodeL.position = SCNVector3(1.68, 0, 0)
        uranusNodeL.position = SCNVector3(1.95, 0, 0)
        neptuneNodeL.position = SCNVector3(2.14, 0, 0)
        plutoNodeL.position = SCNVector3(2.319, 0, 0)
        sunNodeL.position = SCNVector3(0, -0.1, -3)
        
        scnView.scene?.rootNode.addChildNode(sunNodeL)
        
        // 设置贴图
        mercuryNodeL.geometry?.firstMaterial?.diffuse.contents = "SceneAssets.scnassets/Solor/mercury.jpg"
        venusNodeL.geometry?.firstMaterial?.diffuse.contents = "SceneAssets.scnassets/Solor/venus.jpg"
        marsNodeL.geometry?.firstMaterial?.diffuse.contents = "SceneAssets.scnassets/Solor/mars.jpg"
        
        earthNodeL.geometry?.firstMaterial?.diffuse.contents = "SceneAssets.scnassets/Solor/earth-diffuse-mini.jpg"
        earthNodeL.geometry?.firstMaterial?.emission.contents = "SceneAssets.scnassets/Solor/earth-emissive-mini.jpg"
        earthNodeL.geometry?.firstMaterial?.specular.contents = "SceneAssets.scnassets/Solor/earth-specular-mini.jpg"
        
        moonNodeL.geometry?.firstMaterial?.diffuse.contents = "SceneAssets.scnassets/Solor/moon.jpg"
        jupiterNodeL.geometry?.firstMaterial?.diffuse.contents = "SceneAssets.scnassets/Solor/jupiter.jpg"
        saturnNodeL.geometry?.firstMaterial?.diffuse.contents = "SceneAssets.scnassets/Solor/saturn.jpg"
        uranusNodeL.geometry?.firstMaterial?.diffuse.contents = "SceneAssets.scnassets/Solor/uranus.jpg"
        neptuneNodeL.geometry?.firstMaterial?.diffuse.contents = "SceneAssets.scnassets/Solor/neptune.jpg"
        plutoNodeL.geometry?.firstMaterial?.diffuse.contents = "SceneAssets.scnassets/Solor/pluto.jpg"
        
        sunNodeL.geometry?.firstMaterial?.multiply.contents = "SceneAssets.scnassets/Solor/sun.jpg"
        sunNodeL.geometry?.firstMaterial?.diffuse.contents = "SceneAssets.scnassets/Solor/sun.jpg"
        sunNodeL.geometry?.firstMaterial?.multiply.intensity = 0.5
        sunNodeL.geometry?.firstMaterial?.lightingModel = .constant
        
        // 设置材质属性
        let nodes = [mercuryNodeL, venusNodeL, marsNodeL, earthNodeL, moonNodeL,
                    jupiterNodeL, saturnNodeL, uranusNodeL, neptuneNodeL, plutoNodeL, sunNodeL]
        
        for node in nodes {
            node?.geometry?.firstMaterial?.locksAmbientWithDiffuse = true
            node?.geometry?.firstMaterial?.shininess = 0.1
            node?.geometry?.firstMaterial?.specular.intensity = 0.5
        }
        
        moonNodeL.geometry?.firstMaterial?.specular.contents = UIColor.gray
        
        roationNodeL()
        addOtherNodeL()
        addLightL()
    }
        
    /// 使用根视图初始化节点
    /// - Parameter scnView: 场景视图
    @objc public func initNodeWithRootView(_ scnView: SCNView) {
        sunNode = SCNNode()
        mercuryNode = SCNNode()
        venusNode = SCNNode()
        earthNode = SCNNode()
        moonNode = SCNNode()
        marsNode = SCNNode()
        earthGroupNode = SCNNode()
        jupiterNode = SCNNode()
        saturnNode = SCNNode()
        sartunGruopNode = SCNNode()
        uranusNode = SCNNode()
        neptuneNode = SCNNode()
        plutoNode = SCNNode()
        
        // 设置几何体
        sunNode.geometry = SCNSphere(radius: 0.25)
        mercuryNode.geometry = SCNSphere(radius: 0.02)
        venusNode.geometry = SCNSphere(radius: 0.04)
        marsNode.geometry = SCNSphere(radius: 0.03)
        earthNode.geometry = SCNSphere(radius: 0.05)
        moonNode.geometry = SCNSphere(radius: 0.01)
        jupiterNode.geometry = SCNSphere(radius: 0.15)
        saturnNode.geometry = SCNSphere(radius: 0.12)
        uranusNode.geometry = SCNSphere(radius: 0.09)
        neptuneNode.geometry = SCNSphere(radius: 0.08)
        plutoNode.geometry = SCNSphere(radius: 0.04)
        
        moonNode.position = SCNVector3(0.1, 0, 0)
        earthGroupNode.addChildNode(earthNode)
        sartunGruopNode.addChildNode(saturnNode)
        
        // 添加土星环
        let saturnLoopNode = SCNNode()
        saturnLoopNode.opacity = 0.4
        saturnLoopNode.geometry = SCNBox(width: 0.6, height: 0, length: 0.6, chamferRadius: 0)
        saturnLoopNode.geometry?.firstMaterial?.diffuse.contents = "SceneAssets.scnassets/Solor/saturn_loop.png"
        saturnLoopNode.geometry?.firstMaterial?.diffuse.mipFilter = .linear
        saturnLoopNode.rotation = SCNVector4(-0.5, -1, 0, Float.pi / 2)
        saturnLoopNode.geometry?.firstMaterial?.lightingModel = .constant
        sartunGruopNode.addChildNode(saturnLoopNode)
        
        // 设置位置
        mercuryNode.position = SCNVector3(0.4, 0, 0)
        venusNode.position = SCNVector3(0.6, 0, 0)
        earthGroupNode.position = SCNVector3(0.8, 0, 0)
        marsNode.position = SCNVector3(1.0, 0, 0)
        jupiterNode.position = SCNVector3(1.4, 0, 0)
        sartunGruopNode.position = SCNVector3(1.68, 0, 0)
        uranusNode.position = SCNVector3(1.95, 0, 0)
        neptuneNode.position = SCNVector3(2.14, 0, 0)
        plutoNode.position = SCNVector3(2.319, 0, 0)
        sunNode.position = SCNVector3(0, -0.1, -3)
        
        scnView.scene?.rootNode.addChildNode(sunNode)
        
        // 设置贴图
        mercuryNode.geometry?.firstMaterial?.diffuse.contents = "SceneAssets.scnassets/Solor/mercury.jpg"
        venusNode.geometry?.firstMaterial?.diffuse.contents = "SceneAssets.scnassets/Solor/venus.jpg"
        marsNode.geometry?.firstMaterial?.diffuse.contents = "SceneAssets.scnassets/Solor/mars.jpg"
        
        earthNode.geometry?.firstMaterial?.diffuse.contents = "SceneAssets.scnassets/Solor/earth-diffuse-mini.jpg"
        earthNode.geometry?.firstMaterial?.emission.contents = "SceneAssets.scnassets/Solor/earth-emissive-mini.jpg"
        earthNode.geometry?.firstMaterial?.specular.contents = "SceneAssets.scnassets/Solor/earth-specular-mini.jpg"
        
        moonNode.geometry?.firstMaterial?.diffuse.contents = "SceneAssets.scnassets/Solor/moon.jpg"
        jupiterNode.geometry?.firstMaterial?.diffuse.contents = "SceneAssets.scnassets/Solor/jupiter.jpg"
        saturnNode.geometry?.firstMaterial?.diffuse.contents = "SceneAssets.scnassets/Solor/saturn.jpg"
        uranusNode.geometry?.firstMaterial?.diffuse.contents = "SceneAssets.scnassets/Solor/uranus.jpg"
        neptuneNode.geometry?.firstMaterial?.diffuse.contents = "SceneAssets.scnassets/Solor/neptune.jpg"
        plutoNode.geometry?.firstMaterial?.diffuse.contents = "SceneAssets.scnassets/Solor/pluto.jpg"
        
        sunNode.geometry?.firstMaterial?.multiply.contents = "SceneAssets.scnassets/Solor/sun.jpg"
        sunNode.geometry?.firstMaterial?.diffuse.contents = "SceneAssets.scnassets/Solor/sun.jpg"
        sunNode.geometry?.firstMaterial?.multiply.intensity = 0.5
        sunNode.geometry?.firstMaterial?.lightingModel = .constant
        
        // 设置材质属性
        let nodes = [mercuryNode, venusNode, marsNode, earthNode, moonNode,
                    jupiterNode, saturnNode, uranusNode, neptuneNode, plutoNode, sunNode]
        
        for node in nodes {
            node?.geometry?.firstMaterial?.locksAmbientWithDiffuse = true
            node?.geometry?.firstMaterial?.shininess = 0.1
            node?.geometry?.firstMaterial?.specular.intensity = 0.5
        }
        
        moonNode.geometry?.firstMaterial?.specular.contents = UIColor.gray
        
        roationNode()
        addOtherNode()
        addLight()
    }
    
    /// 初始化节点
    @objc public func initNode() {
        addedNode = true
        // 初始化左右视图节点
        if isCardBoard {
            initWithLeftNode(arLeftView)
        }
        initNodeWithRootView(arRightView)
    }
    
    // MARK: - 动画方法
    
    /// 旋转节点
    @objc public func roationNode() {
        // 地球自转
        earthNode.runAction(SCNAction.repeatForever(SCNAction.rotateBy(x: 0, y: 2, z: 0, duration: 1)))
        
        // 月球自转
        let animation = CABasicAnimation(keyPath: "rotation")
        animation.duration = 1.5
        animation.toValue = NSValue(scnVector4: SCNVector4(0, 1, 0, Float.pi * 2))
        animation.repeatCount = Float.infinity
        moonNode.addAnimation(animation, forKey: "moon rotation")
        
        // 其他行星自转
        let planets = [mercuryNode, venusNode, marsNode, jupiterNode, saturnNode, uranusNode, neptuneNode, plutoNode]
        for planet in planets {
            planet?.runAction(SCNAction.repeatForever(SCNAction.rotateBy(x: 0, y: 2, z: 0, duration: 1)))
        }
    }
    
    /// 左眼节点旋转
    @objc public func roationNodeL() {
        // 地球自转
        earthNodeL.runAction(SCNAction.repeatForever(SCNAction.rotateBy(x: 0, y: 2, z: 0, duration: 1)))
        
        // 月球自转
        let animation = CABasicAnimation(keyPath: "rotation")
        animation.duration = 1.5
        animation.toValue = NSValue(scnVector4: SCNVector4(0, 1, 0, Float.pi * 2))
        animation.repeatCount = Float.infinity
        moonNodeL.addAnimation(animation, forKey: "moon rotation")
        
        // 其他行星自转
        let planets = [mercuryNodeL, venusNodeL, marsNodeL, jupiterNodeL, saturnNodeL, uranusNodeL, neptuneNodeL, plutoNodeL]
        for planet in planets {
            planet?.runAction(SCNAction.repeatForever(SCNAction.rotateBy(x: 0, y: 2, z: 0, duration: 1)))
        }
    }
    
    /// 数学旋转计算
    @objc public func mathRoation() {
        // 相关数学知识点：任意点a(x,y)，绕一个坐标点b(rx0,ry0)逆时针旋转a角度后的新的坐标设为c(x0, y0)，有公式：
        // x0= (x - rx0)*cos(a) - (y - ry0)*sin(a) + rx0 ;
        // y0= (x - rx0)*sin(a) + (y - ry0)*cos(a) + ry0 ;
        
        let totalDuration: Float = 10.0 // 10s围绕地球转一圈
        let duration = totalDuration / 360 // 每隔duration秒去执行一次
        
        let customAction = SCNAction.customAction(duration: TimeInterval(duration)) { node, elapsedTime in
            if elapsedTime == TimeInterval(duration) {
                var position = node.position
                
                let rx0: Float = 0 // 原点为0
                let ry0: Float = 0
                
                let angle: Float = 1.0 / 180 * Float.pi
                let x = (position.x - rx0) * cos(angle) - (position.z - ry0) * sin(angle) + rx0
                let z = (position.x - rx0) * sin(angle) + (position.z - ry0) * cos(angle) + ry0
                
                node.position = SCNVector3(x, node.position.y, z)
            }
        }
        
        let repeatAction = SCNAction.repeatForever(customAction)
        earthGroupNode.runAction(repeatAction)
    }
        
    // MARK: - 光照和效果方法
    
    /// 添加光照
    @objc public func addLight() {
        // 我们将关闭场景中的所有灯光并添加一个新灯光
        // 以产生太阳照亮场景的效果
        let lightNode = SCNNode()
        lightNode.light = SCNLight()
        lightNode.light?.color = UIColor.black // 初始关闭
        lightNode.light?.type = .omni
        sunNode.addChildNode(lightNode)
        
        // 配置衰减距离，因为我们不想照亮地板
        lightNode.light?.attenuationEndDistance = 19
        lightNode.light?.attenuationStartDistance = 21
        
        // 动画
        SCNTransaction.begin()
        SCNTransaction.animationDuration = 1
        lightNode.light?.color = UIColor.white // 打开
        sunHaloNode.opacity = 0.5 // 使光晕更强
        SCNTransaction.commit()
    }
    
    /// 添加左眼光照
    @objc public func addLightL() {
        let lightNode = SCNNode()
        lightNode.light = SCNLight()
        lightNode.light?.color = UIColor.black
        lightNode.light?.type = .omni
        sunNodeL.addChildNode(lightNode)
        
        lightNode.light?.attenuationEndDistance = 19
        lightNode.light?.attenuationStartDistance = 21
        
        SCNTransaction.begin()
        SCNTransaction.animationDuration = 1
        lightNode.light?.color = UIColor.white
        sunHaloNodeL.opacity = 0.5
        SCNTransaction.commit()
    }
    
    /// 添加其他节点
    @objc public func addOtherNode() {
        // 添加云层节点
        let cloudsNode = SCNNode()
        cloudsNode.geometry = SCNSphere(radius: 0.06)
        earthNode.addChildNode(cloudsNode)
        
        cloudsNode.opacity = 0.5
        cloudsNode.geometry?.firstMaterial?.transparent.contents = "SceneAssets.scnassets/Solor/cloudsTransparency.png"
        cloudsNode.geometry?.firstMaterial?.transparencyMode = .rgbZero
        
        // 添加太阳光晕
        sunHaloNode = SCNNode()
        sunHaloNode.geometry = SCNPlane(width: 2.5, height: 2.5)
        sunHaloNode.rotation = SCNVector4(1, 0, 0, 0 * Float.pi / 180.0)
        sunHaloNode.geometry?.firstMaterial?.diffuse.contents = "SceneAssets.scnassets/Solor/sun-halo.png"
        sunHaloNode.geometry?.firstMaterial?.lightingModel = .constant
        sunHaloNode.geometry?.firstMaterial?.writesToDepthBuffer = false
        sunHaloNode.opacity = 0.2
        sunNode.addChildNode(sunHaloNode)
        
        // 添加轨道平面
        addOrbitalPlanes()
    }
        
    /// 添加左眼其他节点
    @objc public func addOtherNodeL() {
        let cloudsNode = SCNNode()
        cloudsNode.geometry = SCNSphere(radius: 0.06)
        earthNodeL.addChildNode(cloudsNode)
        
        cloudsNode.opacity = 0.5
        cloudsNode.geometry?.firstMaterial?.transparent.contents = "SceneAssets.scnassets/Solor/cloudsTransparency.png"
        cloudsNode.geometry?.firstMaterial?.transparencyMode = .rgbZero
        
        sunHaloNodeL = SCNNode()
        sunHaloNodeL.geometry = SCNPlane(width: 2.5, height: 2.5)
        sunHaloNodeL.rotation = SCNVector4(1, 0, 0, 0 * Float.pi / 180.0)
        sunHaloNodeL.geometry?.firstMaterial?.diffuse.contents = "SceneAssets.scnassets/Solor/sun-halo.png"
        sunHaloNodeL.geometry?.firstMaterial?.lightingModel = .constant
        sunHaloNodeL.geometry?.firstMaterial?.writesToDepthBuffer = false
        sunHaloNodeL.opacity = 0.2
        sunNodeL.addChildNode(sunHaloNodeL)
        
        addOrbitalPlanesL()
    }
    
    /// 添加轨道平面
    private func addOrbitalPlanes() {
        let orbits = [
            ("mercury", 0.86), ("venus", 1.29), ("earth", 1.72), ("mars", 2.14),
            ("jupiter", 2.95), ("saturn", 3.57), ("uranus", 4.19), ("neptune", 4.54), ("pluto", 4.98)
        ]
        
        for (_, width) in orbits {
            let orbitNode = SCNNode()
            orbitNode.opacity = 0.4
            orbitNode.geometry = SCNBox(width: CGFloat(width), height: 0, length: CGFloat(width), chamferRadius: 0)
            orbitNode.geometry?.firstMaterial?.diffuse.contents = "SceneAssets.scnassets/Solor/orbit.png"
            orbitNode.geometry?.firstMaterial?.diffuse.mipFilter = .linear
            orbitNode.rotation = SCNVector4(0, 1, 0, Float.pi / 2)
            orbitNode.geometry?.firstMaterial?.lightingModel = .constant
            sunNode.addChildNode(orbitNode)
        }
    }
    
    /// 添加左眼轨道平面
    private func addOrbitalPlanesL() {
        let orbits = [
            ("mercury", 0.86), ("venus", 1.29), ("earth", 1.72), ("mars", 2.14),
            ("jupiter", 2.95), ("saturn", 3.57), ("uranus", 4.19), ("neptune", 4.54), ("pluto", 4.98)
        ]
        
        for (_, width) in orbits {
            let orbitNode = SCNNode()
            orbitNode.opacity = 0.4
            orbitNode.geometry = SCNBox(width: CGFloat(width), height: 0, length: CGFloat(width), chamferRadius: 0)
            orbitNode.geometry?.firstMaterial?.diffuse.contents = "SceneAssets.scnassets/Solor/orbit.png"
            orbitNode.geometry?.firstMaterial?.diffuse.mipFilter = .linear
            orbitNode.rotation = SCNVector4(0, 1, 0, Float.pi / 2)
            orbitNode.geometry?.firstMaterial?.lightingModel = .constant
            sunNodeL.addChildNode(orbitNode)
        }
    }
        
    // MARK: - AR配置方法（iOS 11+）
    
    /// 获取AR会话配置
    /// - Returns: AR世界追踪配置
    @objc public func getArSessionConfiguration() -> ARWorldTrackingConfiguration {
        if let configuration = arSessionConfiguration {
            return configuration
        }
        
        let configuration = ARWorldTrackingConfiguration()
        configuration.planeDetection = [.horizontal, .vertical]
        configuration.isLightEstimationEnabled = true
        arSessionConfiguration = configuration
        return configuration
    }
    
    /// 获取AR会话
    /// - Returns: AR会话实例
    @objc public func getArSession() -> ARSession {
        if let session = arSession {
            return session
        }
        
        arSession = ARSession()
        return arSession
    }
    
    /// 获取左眼AR视图
    /// - Returns: 左眼AR场景视图
    @objc public func getArLeftView() -> ARSCNView {
        if let leftView = arLeftView {
            return leftView
        }
        arLeftView = ARSCNView(frame: CGRect(x: 0, y: 0,
                                           width: UIScreen.main.bounds.size.width,
                                           height: 0.5 * UIScreen.main.bounds.size.height))
        arLeftView.session = arSession
        arLeftView.automaticallyUpdatesLighting = true
        return arLeftView
    }
        
    /// 获取右眼AR视图
    /// - Returns: 右眼AR场景视图
    @objc public func getArRightView() -> ARSCNView {
        if let rightView = arRightView {
            return rightView
        }
        
        let height = isCardBoard ? 0.5 : 1.0
        arRightView = ARSCNView(frame: CGRect(x: 0, y: (isCardBoard ? 0.5 : 0) * UIScreen.main.bounds.size.height,
                                             width: UIScreen.main.bounds.size.width,
                                             height: CGFloat(height) * UIScreen.main.bounds.size.height))
        arRightView.session = arSession
        arRightView.automaticallyUpdatesLighting = true
        return arRightView
    }
    
    /// 获取AR场景视图
    /// - Returns: AR场景视图
    @objc public func getArSCNView() -> ARSCNView {
        if let scnView = arSCNView {
            return scnView
        }
        
        arSCNView = ARSCNView(frame: view.bounds)
        arSCNView.session = arSession
        arSCNView.automaticallyUpdatesLighting = true
        
        // 初始化节点
        initNodeWithRootView(arSCNView)
        
        return arSCNView
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// MARK: - ARSessionDelegate实现（iOS 11+）
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

@available(iOS 11.3, *)
extension BDSolorController: ARSessionDelegate {
    
    /// 会话帧更新回调
    /// - Parameters:
    ///   - session: AR会话
    ///   - frame: AR帧
    @objc public func session(_ session: ARSession, didUpdate frame: ARFrame) {
        // 监听手机的移动，实现近距离查看太阳系细节，为了凸显效果变化值*3
        let cameraTransform = frame.camera.transform
        let x = -3 * cameraTransform.columns.3.x
        let y = -0.1 - 3 * cameraTransform.columns.3.y
        let z = -2 - 3 * cameraTransform.columns.3.z
        
        sunNode.position = SCNVector3(x, y, z)
        sunNodeL.position = SCNVector3(x, y, z)
    }
    
    /// 会话失败时的回调
    @objc public func session(_ session: ARSession, didFailWithError error: Error) {
        print("AR会话失败: \(error.localizedDescription)")
    }
    
    /// 会话中断时的回调
    @objc public func sessionWasInterrupted(_ session: ARSession) {
        print("AR会话被中断")
    }
    
    /// 会话中断结束时的回调
    @objc public func sessionInterruptionEnded(_ session: ARSession) {
        print("AR会话中断结束")
        // 尝试恢复会话
        self.resetARSession()
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// MARK: - ARSCNViewDelegate实现（iOS 11+）
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

@available(iOS 11.3, *)
extension BDSolorController: ARSCNViewDelegate {
    
    /// 渲染器添加节点回调
    /// - Parameters:
    ///   - renderer: 场景渲染器
    ///   - node: 场景节点
    ///   - anchor: AR锚点
    @objc public func renderer(_ renderer: SCNSceneRenderer, didAdd node: SCNNode, for anchor: ARAnchor) {
        print("找到了新的平面")
        // 处理平面检测等场景添加逻辑
        if anchor is ARPlaneAnchor {
            // 可以在这里添加平面可视化
        }
    }
    
    /// 节点更新时的回调
    @objc public func renderer(_ renderer: SCNSceneRenderer, didUpdate node: SCNNode, for anchor: ARAnchor) {
        // 处理平面更新等逻辑
    }
    
    /// 节点移除时的回调
    @objc public func renderer(_ renderer: SCNSceneRenderer, didRemove node: SCNNode, for anchor: ARAnchor) {
        // 处理平面移除等逻辑
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// MARK: - Objective-C 兼容性扩展
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

/// 为 Objective-C 代码提供兼容性支持
@available(iOS 11.3, *)
@objc public extension BDSolorController {
    
    /// Objective-C 兼容的初始化方法
    /// - Parameter isCardBoard: 卡板模式初始状态
    /// - Returns: 新创建的 BDSolorController 实例
    @objc class func objc_controllerWithCardBoard(_ isCardBoard: Bool) -> BDSolorController {
        return BDSolorController(isCardBoard: isCardBoard)
    }
    
    /// Objective-C 兼容的卡板模式状态获取方法
    @objc func objc_isCardBoard() -> Bool {
        return isCardBoard
    }
    
    /// Objective-C 兼容的卡板模式状态设置方法
    @objc func objc_setCardBoard(_ cardBoard: Bool) {
        isCardBoard = cardBoard
    }
}

#endif
