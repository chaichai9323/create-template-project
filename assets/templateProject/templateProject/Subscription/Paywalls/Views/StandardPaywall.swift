import SwiftUI
import OOGFontKit
import Components
import OOGMacroKits
import IAPManager
import BaseOOG

struct StandardPaywall: BasePaywall {
    init(products: [PaywallKits.ProductModel]) {
        self.products = products
        let defaultProduct = products.first(where: { $0.periodUnit == .year }) ?? products.first
        _selectedProductID = State(initialValue: defaultProduct?.productID ?? "")
    }

    var products: [PaywallKits.ProductModel]
    var onPurchaseAction: ((PaywallKits.ProductModel) -> Void)?
    var onCloseAction: VoidClosure?
    var onRestoreAction: VoidClosure?
    var onClickAction: ((PaywallKits.BasePaywallView.ClickAction) -> Void)?

    @State private var selectedProductID: String

    private var annualProduct: PaywallKits.ProductModel? {
        products.first(where: { $0.periodUnit == .year })
    }

    private var monthlyProduct: PaywallKits.ProductModel? {
        products.first(where: { $0.periodUnit == .month })
    }

    private var selectedProduct: PaywallKits.ProductModel? {
        products.first(where: { $0.productID == selectedProductID })
    }

    var body: some View {
        VStack {
            navigationBar
        }
    }

    private var navigationBar: some View {
        HStack {
            Button(action: { onCloseAction?() }) {
                Image("Paywall/close")
                Text("X")
                    .frame(width: cx390(32), height: cx390(32))
            }
            .frame(width: cx390(44), height: cx390(44))

            Spacer()

            Button("Restore", action: { onRestoreAction?() })
                .font(.system(size: cx390(14), weight: .medium))
                .foregroundStyle(Color(hex: "#434C5B"))
        }
        .frame(height: cx390(44))
        .padding(.horizontal, cx390(24))
    }
}
