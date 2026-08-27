//
//  BaseDeclaration.swift
//  OOG506
//
//  Created by chai chai on 2026/8/21.
//
import Foundation
import UIKit
import SwiftUI
import Components
import SnapKit
import FIREvents

typealias VoidClosure = () -> Void
typealias IntClosure = (Int) -> Void
typealias UIViewClosure = (UIView?) -> Void
typealias BoolClosure = (Bool) -> Void

func delay(
    _ delay: Double,
    closure: @escaping () -> Void
) {
    DispatchQueue.main.asyncAfter(
        deadline: DispatchTime.now() + delay,
        execute: closure
    )
}
