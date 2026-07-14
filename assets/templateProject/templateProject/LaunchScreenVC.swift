//
//  LaunchScreenVC.swift
//  OOG130
//
//  Created by chai chai on 2025/12/5.
//  Copyright © 2025 LAIEN. All rights reserved.
//
import UIKit
import StatsigHelper
import FIREvents
import SnapKit


class LaunchScreenVC: UIViewController {
    
#if DEBUG
    deinit {
        print("LaunchScreenVC dealloc")
    }
#endif
    
    typealias VoidClosure = () -> Void
    
    private var callback: VoidClosure?
    
    init(block: VoidClosure?) {
        self.callback = block
        super.init(nibName: nil, bundle: nil)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        if let vc = UIStoryboard(
            name: "LaunchScreen",
            bundle: nil
        ).instantiateInitialViewController() {
            view.addSubview(vc.view)
            vc.view.snp.makeConstraints { make in
                make.edges.equalToSuperview()
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            StatsigOOG.waitForStart {
                self.dismissAction()
            }
        }

    }
    
    func dismissAction() {
        callback?()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
