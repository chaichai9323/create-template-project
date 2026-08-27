import UIKit
import IAPManager
import Components
import OOGMacroKits

public protocol PaywallKitsProductModel {
    var yearPrice: String { get }
    var weekPrice: String { get }
    var monthPrice: String { get }
    var monthPriceValue: Double { get }
    var dayPrice: String { get }
    var totalPrice: String { get }
    var product_productID: String { get }
    var monthNumber: Double { get }
    var periodUnit: IAPUnit { get }
    var unitString: String { get }
    var trialDays: Int { get }
    var wrapperedProduct: IAPProduct? { get }
    var yearPriceValue: Double { get }
}

extension PaywallKits.ProductModel {
    
    func purchaseButtonLocalizedTitle() -> String {
        if trialDays <= 0 {
            return #Localized("Continue")
        } else {
            return String(format: #Localized("Start %d-day Free Trial"), trialDays)
        }
    }
}

public struct PaywallKitsProduct: PaywallKitsProductModel {
    
    public var trialDays: Int {
        return data.freeTrailDays
    }
    
    public var periodUnit: IAPUnit {
        return data.unit
    }
    
    public var unitString: String {
        return switch data.unit {
        case .year: "Per year"
        case .month:
            if data.numberOfUnits == 3 {
                "Per 3 months"
            } else {
                "Per month"
            }
        case .day: "Per day"
        case .week: "Per week"
        case .quarter: "Per 3 months"
        case .unknown: "Per year"
        }
    }
    
    public var monthNumber: Double {
        let value: Double = switch data.unit {
        case .year: 12
        case .month: 1
        case .day: 1.0 / 30.0
        case .week: 1.0 / 4.0
        case .quarter: 3
        case .unknown: 1
        }
        return Double(data.numberOfUnits) * value
    }

    public var wrapperedProduct: IAPProduct? {
        return data
    }
    
    public var yearPrice: String {
        let value: Float
        switch data.unit {
            case .year: value = 1.0
            case .month: value = 1.0 / 12.0
            case .day: value = 1.0 / 365.0
            case .week: value = 1.0 * 53.0
            case .quarter: value = 1.0 / 4.0
            case .unknown: value = 1.0
        }
        let p = Float(data.numberOfUnits) * value
        return data.getAveragePrice(divide: p)
    }
    public var monthPrice: String {
        let value: Float
        switch data.unit {
            case .year: value = 12.0
            case .month: value = 1.0
            case .day: value = 1.0 / 30.0
            case .week: value = 1.0 / 4.0
            case .quarter: value =  3.0
            case .unknown: value = 1.0
        }
        let p = Float(data.numberOfUnits) * value
        return data.getAveragePrice(divide: p)
    }
    
    public var monthPriceValue: Double {
        let value: Double
        switch data.unit {
            case .year: value = 12.0
            case .month: value = 1.0
            case .day: value = 1.0 / 30.0
            case .week: value = 1.0 / 4.0
            case .quarter: value =  3.0
            case .unknown: value = 1.0
        }
        let p = Double(data.numberOfUnits) * value
        return data.doublePriceValue / p
    }
    
    public var weekPrice: String {
        let value: Float
        switch data.unit {
            case .year: value = 1.0 * 53.0
            case .month: value = 1.0 * 4.0
            case .day: value = 1.0 / 7.0
            case .week: value = 1.0
            case .quarter: value = 1.0 * 13.0
            case .unknown: value = 1.0
        }
        let p = Float(data.numberOfUnits) * value
        return data.getAveragePrice(divide: p)
    }
    
    public var dayPrice: String {
        let value: Float
        switch data.unit {
            case .year: value = 365.0
            case .month: value = 30.0
            case .day: value = 1.0
            case .week: value = 7.0
            case .quarter: value = 90.0
            case .unknown: value = 1.0
        }
        let p = Float(data.numberOfUnits) * value
        return data.getAveragePrice(divide: p)
    }
    
    public var totalPrice: String {
        return data.priceLocal ?? data.getAveragePrice(divide: 1.0)
    }
    
    public var product_productID: String {
        return data.productId
    }
    
    public var yearPriceValue: Double {
        monthPriceValue * 12
    }
    
    private let data: IAPProduct
    
    public init(_ p: IAPProduct) {
        self.data = p
    }
}

public struct PaywallKitsDefaultProduct: PaywallKitsProductModel {
    
    public var periodUnit: IAPUnit {
        return unit
    }
    
    public var trialDays: Int {
        return trailDays
    }
    
    public var unitString: String {
        return switch unit {
        case .year: "Per year"
        case .month: "Per month"
        case .day: "Per day"
        case .week: "Per week"
        case .quarter: "Per 3 months"
        case .unknown: "Per year"
        }
    }
    
    public var monthNumber: Double {
        return switch unit {
        case .year: 12
        case .month: 1
        case .day: 1.0 / 30.0
        case .week: 1.0 / 4.0
        case .quarter: 3
        case .unknown: 1
        }
    }

    public var wrapperedProduct: IAPProduct? {
        return nil
    }
    
    public var product_productID: String {
        return productID
    }
    
    public var yearPrice: String {
        let value: Double
        switch unit {
            case .year: value = price
            case .month: value = price * 12.0
            case .day: value = price * 365.0
            case .week: value = price * 53.0
            case .quarter: value = price * 4.0
            case .unknown: value = price
        }
        return String(format: "%@%.2f", symbol, value)
    }
    
    public var monthPrice: String {
        let value: Double
        switch unit {
            case .year: value = price / 12.0
            case .month: value = price
            case .day: value = price * 30.0
            case .week: value = price * 4.0
            case .quarter: value = price / 3.0
            case .unknown: value = price
        }
        return String(format: "%@%.2f", symbol, value)
    }
    
    public var monthPriceValue: Double {
        let value: Double
        switch unit {
            case .year: value = price / 12.0
            case .month: value = price
            case .day: value = price * 30.0
            case .week: value = price * 4.0
            case .quarter: value = price / 3.0
            case .unknown: value = price
        }
        return value
    }
    
    public var weekPrice: String {
        let value: Double
        switch unit {
            case .year: value = price / 53.0
            case .month: value = price / 4.0
            case .day: value = price * 7.0
            case .week: value = price
            case .quarter: value = price / 13.0
            case .unknown: value = price
        }
        return String(format: "%@%.2f", symbol, value)
    }
    
    public var dayPrice: String {
        let value: Double
        switch unit {
            case .year: value = price / 365.0
            case .month: value = price / 30.0
            case .day: value = price
            case .week: value = price / 7.0
            case .quarter: value = price / 90.0
            case .unknown: value = price
        }
        return String(format: "%@%.2f", symbol, value)
    }
    
    public var yearPriceValue: Double {
        let value: Double
        switch unit {
            case .year: value = price
            case .month: value = price * 12.0
            case .day: value = price * 365.0
            case .week: value = price * 53.0
            case .quarter: value = price * 4.0
            case .unknown: value = price
        }
        return value
    }
    
    public var totalPrice: String {
        return "\(symbol)\(price)"
    }
    
    
    let price: Double
    let unit: IAPUnit
    let symbol: String
    let productID: String
    let trailDays: Int
    
    public init(
        price: Double,
        unit: IAPUnit,
        symbol: String,
        productID: String,
        trailDays: Int = 0
    ) {
        self.price = price
        self.unit = unit
        self.symbol = symbol
        self.productID = productID
        self.trailDays = trailDays
    }
}

public struct PaywallKits {
    
    public struct ProductModel {
        private let data: PaywallKitsProductModel
        
        public var productID: String { return data.product_productID }
        
        var product: IAPProduct? { return data.wrapperedProduct }
        
        var trialDays: Int {
            return data.trialDays
        }
        
        var monthCount: Int {
            return Int(data.monthNumber)
        }
        
        var periodUnit: IAPUnit {
            return data.periodUnit
        }
        
        var unitString: String {
            return data.unitString
        }
        
        var yearPrice: String {
            return data.yearPrice
        }
        var weekPrice: String {
            return data.weekPrice
        }
        
        var monthPrice: String {
            return data.monthPrice
        }
        
        var monthPriceValue: Double {
            return data.monthPriceValue
        }
        
        var dayPrice: String {
            return data.dayPrice
        }
        
        var totalPrice: String {
            return data.totalPrice
        }
        
        var yearPriceValue: Double {
            data.yearPriceValue
        }
        
        init(_ p: PaywallKitsProductModel) {
            self.data = p
        }
        
    }
    
    open class BasePaywallView: UIView {
        
        public enum CloseReason {
            case manual
            case auto
        }
        
        public enum ClickAction {
            case terms
            case privacy
        }
#if DEBUG
        deinit {
            print(String(describing: type(of: self)), "dealloc")
        }
#endif
        
        public let products: [ProductModel]
        
        open func setupUI() {
            
        }
        
        open var productIds: [String] {
            return products.map { $0.productID }
        }
        
        required public init(products: [ProductModel]) {
            self.products = products
            super.init(frame: fullScreenBounds())
            backgroundColor = .white
            setupUI()
        }
        
        @objc public func paywallBtnActionClose() {
            paywallAction(closePaywall: .manual)
        }
        
        public final func paywallAction(closePaywall reason: CloseReason) {
            paywallVC?.closePaywall(manual: reason == .manual)
        }
        
        public final func replacePaywall(paywall: BasePaywallView) {
            paywallVC?.replacePaywall(paywall)
        }
        
        public final func paywallAction(custom action: String) {
            paywallVC?.customAction(name: action)
        }
        
        public final func paywallAction(changePlan product: ProductModel) {
            paywallVC?.changePlan(to: product)
        }
        
        public final func paywallAction(purchase product: ProductModel) {
            paywallVC?.purchase(product: product)
        }
        
        @objc public final func paywallActionRestore() {
            paywallVC?.restore()
        }
        
        public final func paywallAction(click: ClickAction) {
            switch click {
                case .terms: paywallVC?.clickTerms()
                case .privacy: paywallVC?.clickPrivacy()
            }
        }
        
        func paywallDidAppear(_ animated: Bool) {
            
        }
        
        func paywallPurchaseEnd() {
            
        }
        
        required public init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }
        
        var paywallVC: BaseViewController? {
            guard let res = self.viewController as? BaseViewController else {
                return nil
            }
            return res
        }
    }
    
    public class Interface {
        fileprivate var _buy: IAPPurchaseBlock?
        fileprivate var _restore: IAPPurchaseBlock?
        fileprivate var _dissmiss: ((Bool) -> Void)?
        fileprivate var _custom: ((String?) -> Void)?
        fileprivate var _click: ((BasePaywallView.ClickAction) -> Void)?
        fileprivate var _dissmissDidFinished: ((Bool) -> Void)?
        
        @discardableResult
        public func buy(_ block: IAPPurchaseBlock?) -> Self {
            _buy = block
            return self
        }
        
        @discardableResult
        public func restore(_ block: IAPPurchaseBlock?) -> Self {
            _restore = block
            return self
        }
        
        @discardableResult
        public func dismiss(_ block: ((Bool) -> Void)?) -> Self {
            _dissmiss = block
            return self
        }
        
        @discardableResult
        public func custom(_ block: ((_ param: String?) -> Void)?) -> Self {
            _custom = block
            return self
        }
        
        @discardableResult
        public func click(_ block: ((BasePaywallView.ClickAction) -> Void)?) -> Self {
            _click = block
            return self
        }
        
        @discardableResult
        public func didDismiss(_ block: ((Bool) -> Void)?) -> Self {
            _dissmissDidFinished = block
            return self
        }
    }
    
    class BaseViewController: UIViewController, UIAdaptivePresentationControllerDelegate {
        
        private var paywall: BasePaywallView
        
        let paywallSource: IAPManager.PaywallSource
        let paywallType: IAPManager.PaywallType
        let paywallId: String
        
        fileprivate var delegate = Interface()
        
        init(
            _ paywall: BasePaywallView,
            source: IAPManager.PaywallSource,
            type: IAPManager.PaywallType,
            paywallId: String
        ) {
            self.paywall = paywall
            self.paywallSource = source
            self.paywallType = type
            self.paywallId = paywallId
            super.init(nibName: nil, bundle: nil)
        }
        
        func replacePaywall(_ v: BasePaywallView) {
            IAPManager.shared.sendPaywallTrigerEvent(
                designId: self.paywallId,
                productIDs: self.productIDs,
                paywallSource: self.paywallSource,
                paywallType: self.paywallType,
                eventsType: .paywall_closed
            )
            
            self.paywall.removeFromSuperview()
            self.paywall = v
            view.addSubview(v)
            v.snp.makeConstraints { make in
                make.edges.equalToSuperview()
            }
            IAPManager.shared.sendPaywallTrigerEvent(
                designId: self.paywallId,
                productIDs: self.productIDs,
                paywallSource: self.paywallSource,
                paywallType: self.paywallType,
                eventsType: .paywall_viewed
            )
        }
        
        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }
        
        private var productIDs: [String] {
            return paywall.productIds
        }
        
        override func viewDidLoad() {
            super.viewDidLoad()
            
            view.addSubview(paywall)
            paywall.snp.makeConstraints { make in
                make.edges.equalToSuperview()
            }
            
            IAPManager.shared.sendPaywallTrigerEvent(
                designId: self.paywallId,
                productIDs: self.productIDs,
                paywallSource: self.paywallSource,
                paywallType: self.paywallType,
                eventsType: .paywall_viewed
            )
            
            if modalPresentationStyle != .fullScreen {
                presentationController?.delegate = self
            }
        }
        
        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            
            paywall.paywallDidAppear(animated)
        }
        
        func presentationControllerDidDismiss(
            _ presentationController: UIPresentationController
        ) {
            IAPManager.shared.sendPaywallTrigerEvent(
                designId: self.paywallId,
                productIDs: self.productIDs,
                paywallSource: self.paywallSource,
                paywallType: self.paywallType,
                eventsType: .paywall_closed
            )
            delegate._dissmiss?(true)
            delegate._dissmiss = nil
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                self.delegate._dissmissDidFinished?(true)
                self.delegate._dissmissDidFinished = nil
            }
        }
        
        func closePaywall(manual: Bool) {
            if manual {
                IAPManager.shared.sendPaywallTrigerEvent(
                    designId: self.paywallId,
                    productIDs: self.productIDs,
                    paywallSource: self.paywallSource,
                    paywallType: self.paywallType,
                    eventsType: .paywall_closed
                )
            }
            
            delegate._dissmiss?(manual)
            delegate._dissmiss = nil
            dismiss(animated: true) {
                self.delegate._dissmissDidFinished?(manual)
                self.delegate._dissmissDidFinished = nil
            }
        }
        
        func customAction(name: String) {
            delegate._custom?(name)
        }
        
        func purchase(product: ProductModel) {
            guard let p = product.product else {
                let loadingView = Self.showLoading()
                IAPManager.shared.purchase(
                    designId: self.paywallId,
                    paywallSource: self.paywallSource,
                    paywallType: self.paywallType,
                    productID: product.productID
                ) { [weak self] result in
                    Self.hideLoading(loadingView)
                    self?.delegate._buy?(result)
                    self?.paywall.paywallPurchaseEnd()
                    if result.isActive {
                        self?.closePaywall(manual: false)
                    }
                }
                return
            }
            let loadingView = Self.showLoading()
            IAPManager.shared.purchase(
                designId: self.paywallId,
                paywallSource: self.paywallSource,
                paywallType: self.paywallType,
                product: p
            ) { [weak self] result in
                Self.hideLoading(loadingView)
                self?.delegate._buy?(result)
                self?.paywall.paywallPurchaseEnd()
                if result.isActive {
                    self?.closePaywall(manual: false)
                }
            }
        }
        
        func restore() {
            let loadingView = Self.showLoading()
            IAPManager.shared.restore { [weak self] result in
                Self.hideLoading(loadingView)
                self?.delegate._restore?(result)
                if result.isActive {
                    self?.closePaywall(manual: false)
                }
            }
        }

        private static func showLoading() -> UIActivityIndicatorView {
            let loadingView = UIActivityIndicatorView(style: .large)
            if let window = UIWindow.main {
                loadingView.translatesAutoresizingMaskIntoConstraints = false
                window.addSubview(loadingView)
                NSLayoutConstraint.activate([
                    loadingView.centerXAnchor.constraint(equalTo: window.centerXAnchor),
                    loadingView.centerYAnchor.constraint(equalTo: window.centerYAnchor)
                ])
                loadingView.startAnimating()
            }
            return loadingView
        }

        private static func hideLoading(_ loadingView: UIActivityIndicatorView) {
            DispatchQueue.main.async {
                loadingView.stopAnimating()
                loadingView.removeFromSuperview()
            }
        }
        
        func changePlan(to product: ProductModel) {
            delegate._custom?("change=\(product.productID)")
        }
        
        func clickTerms() {
            delegate._click?(.terms)
        }
        
        func clickPrivacy() {
            delegate._click?(.privacy)
        }
    }
    
}

extension PaywallKits {
    
    public struct Desigin {
        public let paywallID: String
        let viewType: BasePaywallView.Type
        let modal: Bool
        let animation: Bool
        let overFull: Bool
        
        public init(
            paywallID: String,
            viewType: BasePaywallView.Type,
            modal: Bool = false,
            animation: Bool = true,
            overFull: Bool = false
        ) {
            self.paywallID = paywallID
            self.viewType = viewType
            self.modal = modal
            self.animation = animation
            self.overFull = overFull
        }
    }
    
    static var paywallLocalizedBundle: Bundle = .main
    
    static var isArabic: Bool {
        let s = (paywallLocalizedBundle.bundlePath as NSString).lastPathComponent
        let b = (s as NSString).deletingPathExtension
        if b.lowercased() == "ar" {
            return true
        }
        return false
    }
    
    public static var stringsBundle: Bundle {
        set { paywallLocalizedBundle = newValue }
        get { paywallLocalizedBundle }
    }
    
    private static weak var currentPaywall: BaseViewController?
    
    public static var isShowingPaywall: Bool {
        return currentPaywall != nil
    }
    
    @discardableResult
    public static func present(
        _ rooter: UIViewController,
        products: [PaywallKitsProductModel],
        design: Desigin,
        paywallSource: IAPManager.PaywallSource,
        paywallType: IAPManager.PaywallType,
        completion: (() -> Void)? = nil
    ) -> Interface {
        guard currentPaywall == nil else {
            return .init()
        }
        let peoductList = products.map{ ProductModel($0) }
        let view = design.viewType.init(products: peoductList)
        let vc = BaseViewController(
            view,
            source: paywallSource,
            type: paywallType,
            paywallId: design.paywallID
        )
        if !isPad(), design.modal {
            vc.modalPresentationStyle = .automatic
        } else {
            if design.overFull {
                vc.modalPresentationStyle = .overFullScreen
            } else {
                vc.modalPresentationStyle = .fullScreen
            }
        }
        rooter.present(
            vc,
            animated: design.animation,
            completion: completion
        )
        currentPaywall = vc
        return vc.delegate
    }
}
