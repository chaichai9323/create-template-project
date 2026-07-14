//
//  Rotation.swift
//  Rotation
//
//  Created by chai chai on 2024/12/3.
//

import UIKit

public class Rotation {
    private static var _allow: Bool = false
    private static var barrie: Bool = false
    
    public static var allow: Bool {
        get {
            return _allow
        }
        set {
            if barrie {
                return
            }
            _allow = newValue
        }
    }
    
    public static func beginBarrie(allow: Bool) {
        barrie = true
        _allow = allow
    }
    
    public static func endBarrie() {
        barrie = false
    }
}
