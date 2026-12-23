//
//  BDHotController.h
//  HelloSpace
//
//  Created by Heyrix@GMail.com on 2016-01-28.
//  Copyright © 2016 HiX Studio. All rights reserved.
//

import UIKit
import SharedKit

@objc
class BDHotController: BDSharedControllerBase2
{
    //MARK: -- Life Cycle
    override func viewDidLoad() {
        super.viewDidLoad()

        self.title = BBWorkTitleKey.hot.show();
        self.view.backgroundColor = UIColor.white;
        self.initAll();
    }
    
    private func initAll() -> Void {
        let xOffset: CGFloat = 8.0, totalSize:CGSize = self.view.bounds.size;
        let buttonWidth: CGFloat = (totalSize.width - xOffset * 2), buttonHeight: CGFloat = 60.0;
        let buttonSize = CGSize.init(width: buttonWidth, height: buttonHeight);
        var yOffset: CGFloat = 100.0;
        
        let solorRect = CGRect.init(origin: CGPoint.init(x: xOffset, y: yOffset), size: buttonSize);
        let solorButton = UIButton.initButton(onTarget: self, withAction: #selector(onSolorButtonClicked));
        solorButton.backgroundColor = .blue;
        solorButton.frame = solorRect;
        solorButton.setTitle("Solar AR", for: .normal);
        solorButton.titleLabel?.textColor = .darkText;
        self.view.addSubview(solorButton);
        yOffset += solarButtonOffsetStep();
        
        let solorVrRect = CGRect.init(origin: CGPoint.init(x: xOffset, y: yOffset), size: buttonSize);
        let solorVrButton = UIButton.initButton(onTarget: self, withAction: #selector(onSolarVrButtonClicked));
        solorVrButton.backgroundColor = .blue;
        solorVrButton.frame = solorVrRect;
        solorVrButton.setTitle("Solar VR", for: .normal);
        solorVrButton.titleLabel?.textColor = .darkText;
        self.view.addSubview(solorVrButton);
        yOffset += solarButtonOffsetStep();
    }
    
    private func solarButtonOffsetStep() -> CGFloat {
        return 60.0 + 10.0;
    }
    
    @objc private func onSolorButtonClicked(_ sender: UIButton) -> Void {
        BDSharedRunner.showController(.solarAugmentedRealityMode, onBasedController: self);
    }
    
    @objc private func onSolarVrButtonClicked(_ sender: UIButton) -> Void {
        BDSharedRunner.showController(.solarVirtualRealityMode, onBasedController: self);
    }
}
