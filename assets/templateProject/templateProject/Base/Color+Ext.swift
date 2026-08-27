//
//  Color+Ext.swift
//  OOG506
//
//  Created by chai chai on 2026/8/21.
//
import SwiftUI
import Components

extension Color {
    init(hex: String) {
        self.init(uiColor: UIColor(hex))
    }
}
