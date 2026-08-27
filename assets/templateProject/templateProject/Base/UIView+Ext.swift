//
//  UIView+Ext.swift
//  OOG506
//
//  Created by chai chai on 2026/8/26.
//
import UIKit

extension UIView {
    func addSubviews(_ arr: [UIView]) {
        arr.forEach{ addSubview($0) }
    }
}
