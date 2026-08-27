import UIKit
import SwiftUI

protocol DefaultPaywallView: PaywallKits.BasePaywallView {
    associatedtype PaywallType: BasePaywall
}

extension DefaultPaywallView {
    func loadPaywallUI() {
        var v = PaywallType(products: products)
        v.onPurchaseAction = { [weak self] p in
            self?.paywallAction(purchase: p)
        }
        v.onCloseAction = { [weak self] in
            self?.paywallBtnActionClose()
        }
        v.onRestoreAction = { [weak self] in
            self?.paywallActionRestore()
        }
        v.onClickAction = { [weak self] t in
            self?.paywallAction(click: t)
        }
        let vc = UIHostingController(rootView: v)
        addSubview(vc.view)
        vc.view.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
    }
}

typealias DefaultPaywall = PaywallKits.BasePaywallView & DefaultPaywallView

// MARK: - Paywall 声明
class OBPaywallView: DefaultPaywall {
    
    typealias PaywallType = OBPaywall
    
    override func setupUI() {
        super.setupUI()
        loadPaywallUI()
    }
}

class STPaywallView: DefaultPaywall {
    
    typealias PaywallType = StandardPaywall
    
    override func setupUI() {
        super.setupUI()
        loadPaywallUI()
    }
}
