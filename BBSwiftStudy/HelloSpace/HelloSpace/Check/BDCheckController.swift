//
//  BDCheckController.swift
//  HelloSpace
//
//  Created by Heyrix@GMail.com on 2016-06-07.
//  Copyright © 2016 HiX Studio. All rights reserved.
//

import UIKit
import SharedKit
//#import "BDCheckController.h"
//#import "BDCheckManager+Sample.h"
//#import <SharedKit/BDSharedKit.h>
//#import <SharedKit/SharedKit-Swift.h>

class BDCheckController: BDSharedControllerBase2, UITableViewDelegate, UITableViewDataSource { // BBBannerDelegate
   
    // @property (nonatomic, strong) UITableView *tableView;
    private var tableView: UITableView {
        let ret = UITableView.init(frame: self.view.bounds, style: .grouped);
        ret.delegate = self;
        ret.dataSource = self;
        return ret;
    }
    private var datSource: [BDSharedRunnerCode: String] = [:];

    // #pragma mark - Life Cycle
    override func viewDidLoad() {
        super.viewDidLoad();
        self.title = "技能全景";
        self.isNavPushSupported = false;
        self.initAll();
    }
    
    open override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated);
        self.navigationController?.setNavigationBarHidden(false, animated: animated);
    }

    private func initAll() -> Void {
        self.view.addSubview(self.tableView);
        
        // [self layoutShimmerButton];
        // [self runSpreadCode];
        // [self initBannerSample];
        self.initBannerSample();
        // [BDCheckSampleManager doSomeNetworkWorkWithProgress];
        BDCheckSampleManager.doSomeNetworkWorkWithProgress();
    }

    // #pragma mark - UITableViewDelegate

    // - (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        // NSNumber *idxObject = (NSNumber *)[[BDSharedRunner fetchSortedKeyArray] objectAtIndex:indexPath.row];
        let idxObject = BDSharedRunner.fetchSortedKeyArray().safeObject(at: indexPath.row) ?? .none;
         switch (idxObject) {
             case .service1:
                 BDCheckSampleManager.checkSharedSpaceCode();
                 break;
             case .service2:
                 // [BDCheckSampleManager checkContextSerializeObject];
                 break;
             case .service3:
                 // [BDCheckSampleManager checkStorageUpdateContentOperation];
                 break;
             case .service4:
                 // [BDCheckSampleManager checkStorageSearchContentOperation];
                 break;
             case .service5:
                 // [BDCheckSampleManager checkStorageDropOperation];
                 break;
             case .netContext:
                 BDCheckSampleManager.checkNetContext();
                 break;
             case .appStore:
                 BDCheckSampleManager.checkGotoAppleStore();
                 break;
             case .qrScanning, .qrGenerate:
                 let hubController = BDQrCodeHubController.init();
                 self.navigationController?.pushViewController(hubController, animated: true);
                 break;
             default:
                 BDSharedRunner.showController(idxObject, onBasedController: self);
                 break;
         }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            tableView.deselectRow(at: indexPath, animated: true);
        }
    }

    // #pragma mark - UITableViewDataSource
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return BDSharedRunner.fetchModuleDictionary().keys.count;
    }

    // - (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let kCellCode = "UITableViewCell_On_Check_Controller";
        let cell = tableView.dequeueReusableCell(withIdentifier: kCellCode) ?? UITableViewCell.init(style: .default, reuseIdentifier: kCellCode);
        let dict = BDSharedRunner.fetchModuleDictionary();
        let keyArray = BDSharedRunner.fetchSortedKeyArray();
        let key = keyArray.safeObject(at: indexPath.row) ?? .none;
        if let data = dict[key] {
            cell.textLabel?.text = data.description;
        }
        return cell;
    }

    // //#pragma mark - Spread Button Area
    // //
    // // - (void)runSpreadCode
    // //{
    // //    // Layout spread button
    // //    UIImage *backgroundImage1 = [self fetchAssestImage:@"clock.png"];
    // //    UIImage *highlightImage1 = [self fetchAssestImage:@"clock_highlight.png"];
    // //    HTSpreadSlaveButton *slaveButton1 = [[HTSpreadSlaveButton alloc] initWithBackgroundImage:backgroundImage1 highlightImage:highlightImage1
    // //                                                                                clickedBlock:^(int index, UIButton *sender) {
    // //                                                                                    //HTLOG(@"Spread Button 1");
    // //                                                                                    [self runProgressCode];
    // //                                                                                }];
    // //
    // //    HTSpreadSlaveButton *slaveButton2 = [[HTSpreadSlaveButton alloc] initWithBackgroundImage:backgroundImage1 highlightImage:highlightImage1
    // //                                                                                clickedBlock:^(int index, UIButton *sender) {
    // //                                                                                    //HTLOG(@"Spread Button 2");
    // //                                                                                    [self runDailyStreamCode];
    // //                                                                                }];
    // //    HTSpreadSlaveButton *slaveButton3 = [[HTSpreadSlaveButton alloc] initWithBackgroundImage:backgroundImage1 highlightImage:highlightImage1
    // //                                                                                clickedBlock:^(int index, UIButton *sender) {
    // //                                                                                    //HTLOG(@"Spread Button 3");
    // //                                                                                    [self runAuthCode];
    // //                                                                                }];
    // //    HTSpreadSlaveButton *slaveButton4 = [[HTSpreadSlaveButton alloc] initWithBackgroundImage:backgroundImage1 highlightImage:highlightImage1
    // //                                                                                clickedBlock:^(int index, UIButton *sender) {
    // //                                                                                    //HTLOG(@"Spread Button 4");
    // //                                                                                    [self runDailyStoryCode];
    // //                                                                                }];
    // //
    // //    HTSpreadSlaveButton *slaveButton5 = [[HTSpreadSlaveButton alloc] initWithBackgroundImage:backgroundImage1 highlightImage:highlightImage1
    // //                                                                                clickedBlock:^(int index, UIButton *sender) {
    // //                                                                                    //HTLOG(@"Spread Button 5");
    // //                                                                                    [self runDailyDiagnoseCode];
    // //                                                                                }];
    // //
    // //    UIImage *powerImage1 = [self fetchAssestImage:@"clock.png"];
    // //    UIImage *masterHighlightImage1 = [self fetchAssestImage:@"clock.png"];
    // //    CGPoint masterPoint = CGPointMake(180, [UIScreen mainScreen].bounds.size.height - 150);
    // //    HTSpreadButton *spreadButton = [[HTSpreadButton alloc] initWithBackgroundImage:powerImage1 highlightImage:masterHighlightImage1 position:masterPoint];
    // //    spreadButton.spreadSlaveButtons = @[slaveButton1, slaveButton2, slaveButton3, slaveButton4, slaveButton5];
    // //    spreadButton.showMode = HTSpreadModeSickleSpread;
    // //    spreadButton.radius = 100;
    // //    spreadButton.positionMode = HTSpreadPositionModeFixed;
    // //    spreadButton.onButtonWillSpreadBlock = ^(HTSpreadButton *spreadButton) {
    // //        //HTLOG(@"will 1");
    // //    };
    // //    spreadButton.onButtonDidSpreadBlock = ^(HTSpreadButton *spreadButton) {
    // //        //HTLOG(@"will 2");
    // //    };
    // //    spreadButton.onButtonWillCloseBlock = ^(HTSpreadButton *spreadButton) {
    // //        //HTLOG(@"will 3");
    // //    };
    // //    spreadButton.onButtonDidCloseBlock = ^(HTSpreadButton *spreadButton) {
    // //        //HTLOG(@"will 4");
    // //    };
    // //
    // //    [self.view addSubview:spreadButton];
    // //}

    // #pragma mark - Shimmering View

    // #pragma mark - Image Assests
    // - (UIImage *)fetchAssestImage:(NSString *)aImageName
    func fetchAssestImage(aImageName: String) -> UIImage? {
        // image name pattern is @"image.png" or @"image.jpg".
        let title = (aImageName.contains("png")) ? aImageName : (aImageName + ".png");
        var ret: UIImage? = nil;
        if let data = BDSharedUtils.fetchAssetData(BDSharedConstant.kBDSharedBundleTitle, title) {
            ret = UIImage(data: data);
        }
        return ret;
    }

    // #pragma mark - Layout
    private func layoutShimmerButton() {
        var shimmerRect = self.view.bounds;
        shimmerRect.origin.y = 100.0;
        shimmerRect.size.height = 30.0;
        let shimmeringView = ShimmeringView(frame: shimmerRect);
        let text = "Shimmer"; //NSLocalizedString("Shimmer", nil);
        let loadingLabel = BDSharedControlUtils.initLabel(rect: shimmerRect, text: text, txtColor: .clear, font: UIFont.systemFont(ofSize: 0));
        loadingLabel.textAlignment = NSTextAlignment.center;
        shimmeringView.contentView = loadingLabel;
        // Start shimmering.
        shimmeringView.isShimmering = true;
        self.view.addSubview(shimmeringView);
    }

    // #pragma mark - Progress Hud
    private func runProgressCode() {
        BDSharedRunner.showController(.progress, onBasedController: self);
    }

    // #pragma mark - Play
    // #pragma mark - Account Area
    // - (void)runAuthCode
    private func runAuthCode() {
        BDSharedRunner.showController(.auth, onBasedController: self);
    }

    // #pragma mark - Run DailyStream (live / TV)
    // - (void)runDailyStreamCode
    private func runDailyStreamCode() {
        BDSharedRunner.showController( .show, onBasedController: self);
    }

    // #pragma mark - Run DailyStory

    // - (void)runDailyStoryCode
    private func runDailyStoryCode() {
        BDSharedRunner.showController( .story, onBasedController: self);
    }

    // #pragma mark - Run DailyDiagnose
    // - (void)runDailyDiagnoseCode
    private func runDailyDiagnoseCode() {
        BDDevModeManager2.showDiagnosticsModuleAtContainer(self);
    }

    // - (void)initBannerSample
    private func initBannerSample() {
        let size = CGSize(width: 350, height: 200);
        let rect = CGRect(x: 20, y: 100, width: size.width, height: size.height);
        let banner = BBBannerView(frame: rect, isCyclic: true, scrollDirection: UICollectionView.ScrollDirection.vertical);
        // banner does not implement BBBannerDelegate, so delegate cannot be set
        banner.frame = rect;
        banner.showIndicator = true;
        banner.isUserDragEnabled = false;
        banner.isUserInteractionEnabled = false;
        banner.startRollingLoop(3.0, scrollPosition: .top)
        self.view.addSubview(banner);
    }

    // MARK: BDBannerDelegate
    internal func bannerView(_ banner: BBBannerView, didSelectItemAt index: Int) {
    }
    
    func bannerView(numberOfViewsIn banner: BBBannerView) -> Int {
        return 3
    }
    
    func bannerView(_ banner: BBBannerView, viewAt index: Int) -> UIView {
        let v0 = UIView.init();
        v0.backgroundColor = .red;
        let v1 = UIView.init();
        v1.backgroundColor = .yellow;
        let v2 = UIView.init();
        v2.backgroundColor = .blue;
        let views = [v0, v1, v2];
        return views[index]
    }
}
