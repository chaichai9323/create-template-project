//
//  BasePaywall.swift
//  OOG141
//
//  Created by chai chai on 2026/8/7.
//
import SwiftUI
import Components
import IAPManager

protocol BasePaywall: View {
    init(products: [PaywallKits.ProductModel])
    var products: [PaywallKits.ProductModel] { get set }
    var onPurchaseAction: ((PaywallKits.ProductModel) -> Void)? {get set}
    var onCloseAction: VoidClosure?{get set}
    var onRestoreAction: VoidClosure?{get set}
    var onClickAction: ((PaywallKits.BasePaywallView.ClickAction) -> Void)?{get set}
}

struct EmptyPaywall: BasePaywall {
    
    init(products: [PaywallKits.ProductModel]) {
        self.products = products
    }

    var products: [PaywallKits.ProductModel]

    var onPurchaseAction: ((PaywallKits.ProductModel) -> Void)?

    var onCloseAction: VoidClosure?

    var onRestoreAction: VoidClosure?

    var onClickAction: ((PaywallKits.BasePaywallView.ClickAction) -> Void)?

    var body: some View {
        Text("Empty")
    }
}
