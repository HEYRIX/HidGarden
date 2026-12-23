//
//  BBShowController.swift
//  HelloSpace
//
//  Created by Heyrix@GMail.com on 2016-06-11.
//  Copyright © 2016 HiX Studio. All rights reserved.
//

import UIKit
import SharedKit

class BBShowController: BDSharedControllerBase2, UITableViewDelegate, UITableViewDataSource
{
    private var tableView: UITableView {
        let tableRect = self.view.bounds;
        let ret = UITableView(frame: tableRect, style: UITableView.Style.plain);
        ret.delegate = self;
        ret.dataSource = self;
        return ret;
    }
    private var dataSource: Array<[String: String]> = [];

    // #pragma mark - Life Cycle
    override func viewDidLoad() {
        super.viewDidLoad();
        // Do any additional setup after loading the view.
        self.view.addSubview(self.tableView);
        self.dataSource = self.fetchDataSource();
    }

    // #pragma mark - Data Source
    // - (NSArray<NSDictionary<NSString *, NSString *> *> *)fetchDataSource {
    //     NSArray *retVal = @[ @{@"title":@"Channel2",@"link":@"http://fms.cntv.lxdns.com/live/flv/channel2.flv"},
    //                         @{@"title":@"HSKTV",   @"link":@"http://live.hkstv.hk.lxdns.com/live/hks/playlist.m3u8", },
    //                         @{@"title":@"香港卫视", @"link":@"rtmp://live.hkstv.hk.lxdns.com/live/hks"},
    //                         @{@"title":@"CCTV5",   @"link":@"rtmp://202.117.80.19:1935/live/live1"},
    //                         @{@"title":@"CCTV1",   @"link":@"rtmp://202.117.80.19:1935/live/live2"},
    //                         @{@"title":@"NPUTV",   @"link":@"rtmp://202.117.80.19:1935/live/live3"},
    //                         @{@"title":@"CCTV13",  @"link":@"rtmp://202.117.80.19:1935/live/live4"},
    //                         @{@"title":@"亚太第一卫视", @"link":@"rtmp://v1.one-tv.com:1935/live/mpegts.stream"},
    //                         @{@"title":@"凤凰中文", @"link":@"http://zv.3gv.ifeng.com/zhongwen.m3u8"},
    //                         @{@"title":@"家庭影院", @"link":@"rtsp://173.224.209.43/day"},
    //                         @{@"title":@"CCTV13",  @"link":@"rtmp://202.117.80.19:1935/live/live4"},
    //                         @{@"title":@"CCTV13",  @"link":@"rtmp://202.117.80.19:1935/live/live4"}, ];
    //     return retVal;
    // }
    private func fetchDataSource() -> Array<[String: String]> {
        let retVal = [  [ "title": "Channel2",  "link": "http://fms.cntv.lxdns.com/live/flv/channel2.flv"],
                        [ "title": "HSKTV",     "link": "http://live.hkstv.hk.lxdns.com/live/hks/playlist.m3u8", ],
                        [ "title": "香港卫视",   "link": "rtmp://live.hkstv.hk.lxdns.com/live/hks"],
                        [ "title": "CCTV5",     "link": "rtmp://202.117.80.19:1935/live/live1"],
                        [ "title": "CCTV1",     "link": "rtmp://202.117.80.19:1935/live/live2"],
                        [ "title": "NPUTV",     "link": "rtmp://202.117.80.19:1935/live/live3"],];
        return retVal;
    }

    private func fetchDataInfoAtIndex(_ anIndex: Int, forKey aKey: String) -> String? {
        var retVal: String? = nil;
        if (anIndex < self.dataSource.count) {
            let dict = self.dataSource[anIndex];
            retVal = dict[aKey];
        }
        return retVal;
    }

    // #pragma mark - UITableViewDelegate
    internal func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60.0;
    }
    
    internal func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        /*
        if (nil == _playController) {
            BDPlayController *playController = [[BDPlayController alloc] init];
            _playController = playController;
        }
        _playController.playName = [self fetchDataInfoAtIndex:indexPath.row forKey:@"title"];
        NSString *urlString = [self fetchDataInfoAtIndex:indexPath.row forKey:@"link"];
        _playController.playURL = [NSURL URLWithString:urlString];
        //[self.navigationController pushViewController:playController animated:YES];
         internallf.view addSubview:_playController.view];
        [_playController playStream];
        */
        //[self.tableView tableView:tableView didDeselectRowAtIndexPath:indexPath];
    }

    //#pragma mark - UITableViewDataSource
    internal func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.dataSource.count;
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let kCell = "Table_Cell_Check_Play_Item";
        let cell = tableView.dequeueReusableCell(withIdentifier: kCell) ?? UITableViewCell.init(style: .default, reuseIdentifier: kCell);
        cell.textLabel?.text = self.fetchDataInfoAtIndex(indexPath.row, forKey: "title");
        return cell;
    }
}
