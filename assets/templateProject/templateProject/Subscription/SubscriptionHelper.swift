//
//  SubscriptionHelper.swift
//  OOG130
//
//  Created by chai chai on 2025/12/4.
//  Copyright © 2025 LAIEN. All rights reserved.
//
import UIKit
import Foundation
import IAPManager
import OOGMacroKits
import BaseOOG
import Combine

extension QACheck.RC.Placement {
    var paywallProducts: [PaywallKitsDefaultProduct] {
        products.map {
            PaywallKitsDefaultProduct(
                price: $0.price,
                unit: $0.unit,
                symbol: "$",
                productID: $0.productId,
                trailDays: $0.trialDays
            )
        }
    }
}
// MARK: - 本地paywall 样式
extension PaywallKits.Desigin {
    static let ob_paywall: PaywallKits.Desigin = .init(
        paywallID: "OB-Paywall",
        viewType: OBPaywallView.self
    )
    
    static let st_paywall: PaywallKits.Desigin = .init(
        paywallID: "ST-Paywall",
        viewType: STPaywallView.self
    )
}

enum PayallFrom: String {
    case onboarding
    case banner
    case standard
    case appLaunch
    
    private var placement: QACheck.RC.Placement {
        switch self {
        case .onboarding: .onboarding
        case .banner: .banner
        default: .standard
        }
    }
    
    private var trigger: QACheck.Superwall.Trigger {
        switch self {
        case .onboarding: .onboarding
        case .banner: .banner
        case .appLaunch: .launch
        default: .standard
        }
    }
    
    var nativeProducts: [PaywallKitsProductModel] {
        let arr = IAPManager.shared.getProducts(
            placementID: place
        ).map {
            PaywallKitsProduct($0)
        }
        guard arr.count > 0 else {
            return placement.paywallProducts
        }
        return arr
    }
    
    var nativeDesign: PaywallKits.Desigin {
        switch self {
        case .onboarding: .ob_paywall
        default: .st_paywall
        }
    }
    
    var place: String {
        placement.rawValue
    }
    
    var swTrigger: String {
        trigger.rawValue
    }
    
    var paywallSource: IAPManager.PaywallSource {
        switch self {
        case .onboarding: .onboarding
        case .banner: .banner
        case .appLaunch: .other(name: "launch")
        default: .other(name: rawValue)
        }
    }
    
    var paywallType: IAPManager.PaywallType {
        switch self {
        case .onboarding: .onboarding
        default: .standard
        }
    }
    
    var ignoreSWCache: Bool {
        switch self {
        case .appLaunch: true
        default: false
        }
    }
}

class SubscriptionHelper: ObservableObject {
    static let shared = SubscriptionHelper()
    
    @Published
    private(set) var isActive: Bool
    
    @objc
    private func subscriptionStateChanged() {
        isActive = IAPManager.shared.isActive
    }
    
    private init() {
        isActive = IAPManager.shared.isActive
        
        IAPManager.notificationCenter.addObserver(
            needUpdatePurchaseState: self,
            selector: #selector(subscriptionStateChanged)
        )
    }
}

func showNativePaywall(
    _ rooter: UIViewController?,
    from: PayallFrom,
    completion: ((IAPPurchaseResult) -> Void)? = nil,
    dismissHandle: ((String?)->())? = nil,
    showHandle: (() -> Void)? = nil
) {
    guard let vc = rooter else {
        return
    }
    PaywallKits.present(
        vc,
        products: from.nativeProducts,
        design: from.nativeDesign,
        paywallSource: from.paywallSource,
        paywallType: from.paywallType,
        completion: showHandle
    )
    .buy { result in
        completion?(result)
        if !result.isActive,
           let e = result.error {
            let errorInfo = IAPManager.purchasePopInfo(
                isBuySucess: result.isBuySucess,
                isActive: false,
                error: e
            )
            DispatchQueue.main.async {
                if let vc = UIWindow.main?.topViewController() {
                    showSystemStylePopup(showInController: vc, title: errorInfo.title, message: errorInfo.message, alterStytle: .alert, btnTitles: #Localized("OK")) { (clickIndex: Int) in
                        //
                    }
                }
            }
        }
    }
    .click { act in
        let url: String =
        switch act {
        case .privacy: QACheck.PRIVACY_URL
        case .terms: QACheck.TERM_OF_USE_URL
        }
        guard let u = URL(string: url) else {
            return
        }
        DispatchQueue.main.async {
            UIApplication.shared.open(u)
        }
    }
    .didDismiss { b in
        dismissHandle?("\(b)")
    }
    .restore { result in
        completion?(result)
        if result.userCancel && !result.isActive { return
        }
        
        let errorInfo = IAPManager.purchasePopInfo(isBuySucess: result.isBuySucess, isActive: result.isActive, error: result.error)
        DispatchQueue.main.async {
            if let vc = UIWindow.main?.topViewController() {
                showSystemStylePopup(showInController: vc, title: errorInfo.title, message: errorInfo.message, alterStytle: .alert, btnTitles: #Localized("OK")) { (clickIndex: Int) in
                    //
                }
            }
        }
    }
    
}

func showPaywall(
    _ rooter: UIViewController,
    from: PayallFrom,
    params: [String: Any]? = nil,
    completion: ((IAPPurchaseResult) -> Void)? = nil,
    dismissHandle: ((String?)->())? = nil,
    showHandle: (() -> Void)? = nil
) {
    let properties: [String: Any] = [:]
    IAPManager.shared.popUpRegular(
        viewController: rooter,
        triger: from.swTrigger,
        paywallSource: from.paywallSource,
        ignoralCache: from.ignoreSWCache,
        paywallType: from.paywallType,
        adaptedJSString: nil,
        userProperty: properties
    ) { [weak rooter] err in
        if !from.ignoreSWCache {
            showNativePaywall(
                rooter,
                from: from,
                completion: completion,
                dismissHandle: dismissHandle,
                showHandle: showHandle
            )
        }
    } skipHandle: { reason in
        
    } customHandle: { eventsName in
        
    } buyHandle: { result in
        completion?(result)
    } restoreHandle: { result in
        completion?(result)
    } showHandle: { paywall in
        showHandle?()
    } dismissHandle: { s in
        
    } didDismissHandle: { s in
        dismissHandle?(s)
    }
}

func showSystemStylePopup(showInController: UIViewController, title: String, message: String, alterStytle: UIAlertController.Style, _ showRect: CGRect = CGRect.zero, _ preferredAction: Bool = false, _ preferredIndex: Int = 0,
                          btnTitles:String?..., completion: @escaping (_ clickIndex: Int) -> Void) {
    let alert = UIAlertController(title: title, message: message, preferredStyle: alterStytle)
    var btnStyle: UIAlertAction.Style = .default
    
    for (index, btnTitle) in btnTitles.enumerated() {
        
        if alterStytle == .actionSheet {
            if index == preferredIndex {
                btnStyle = .destructive
            }else if index == btnTitles.count - 1 {
                btnStyle = .cancel
            }
        }
        
        let action = UIAlertAction(title: btnTitle, style: btnStyle, handler: { (alertAction: UIAlertAction) in
            completion(index)
        })
        alert.addAction(action)
        if preferredAction, index == preferredIndex {
            alert.preferredAction = action
        }
    }
    
    if let popoverController = alert.popoverPresentationController {
        //popoverController.barButtonItem = sender
        popoverController.sourceView = showInController.view
        popoverController.sourceRect = showRect//CGRect(x: 0, y: 15, width: 0, height: 0)
        popoverController.permittedArrowDirections = .up
    }
    
    showInController.present(alert, animated: true, completion: nil)
    
}
