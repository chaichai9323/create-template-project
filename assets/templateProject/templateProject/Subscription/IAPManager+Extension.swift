//
//  IAPManager+Extension.swift
//  OOG104
//
//  Created by maning on 2023/2/15.
//  Copyright © 2023 maning. All rights reserved.
//

import Foundation
import IAPManager
import OOGMacroKits

//PublicError的userInfo相关key，取自revenue cat中ErrorDetails定义
extension NSError.UserInfoKey {

    static let attributeErrors: NSError.UserInfoKey = "attribute_errors"
    static let attributeErrorsResponse: NSError.UserInfoKey = "attributes_error_response"
    static let statusCode: NSError.UserInfoKey = "rc_response_status_code"

    static let readableErrorCode: NSError.UserInfoKey = "readable_error_code"
    static let backendErrorCode: NSError.UserInfoKey = "rc_backend_error_code"
    static let extraContext: NSError.UserInfoKey = "extra_context"
    static let file: NSError.UserInfoKey = "source_file"
    static let function: NSError.UserInfoKey = "source_function"

}

extension IAPManager {
    var isExpired: Bool {
        get {
            return !self.isActive
        }
    }

    static func purchasePopInfo(isBuySucess: Bool, isActive: Bool, error: NSError?) -> (title: String, message: String) {
        let errorCodeKey: NSError.UserInfoKey = .readableErrorCode
        let errorCodeName = error?.userInfo[errorCodeKey as String] as? String

        let title = isActive ? "" : (errorCodeName ?? #Localized("No Subscription Found"))
        var message = error?.localizedDescription ?? #Localized("You have not previously subscribed using this Apple ID.")
        if isBuySucess {
            message = isActive ? #Localized("Subscription successfully restored.") : message
        }

        return (title, message)
    }
}
