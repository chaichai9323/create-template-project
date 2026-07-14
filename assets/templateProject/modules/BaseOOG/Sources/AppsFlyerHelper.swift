//
//  AppsFlyerHelper.swift
//  yoga
//
//  Created by YiYuan on 2025/5/13.
//  Copyright © 2025 maning. All rights reserved.
//

import UIKit
import AppsFlyerLib
import AppTrackingTransparency
import Mixpanel
import IAPManager
import FIREvents
import RevenueCat

public extension Notification.Name {
    static let openAppByInvitationLink = Notification.Name("jumpFromInvitationLink")
}

//let invitationMediaSource = "User_invite"
//let invitationTestMediaSource = "User_invite_test"
//
//func isValidInvitationMediaSource(_ source: String) -> Bool {
//    return source == invitationMediaSource || source == invitationTestMediaSource
//}
//
//struct InvitationLink {
//    let mediaSource: String
//    let inviteCode: String
//
//    init?(dictionary: [String: Any]) {
//        guard let mediaSource = dictionary["media_source"] as? String,
//              isValidInvitationMediaSource(mediaSource),
//              let inviteCode = dictionary["af_sub1"] as? String else {
//            return nil
//        }
//        self.mediaSource = mediaSource
//        self.inviteCode = inviteCode
//    }
//}

public class AppsFlyerHelper: NSObject {
    
    public static let shared = AppsFlyerHelper()
    
    private static var devKey: String = ""
    private static var appID: String = ""
    
    public static func config(
        devKey: String,
        appID: String
    ) {
        self.devKey = devKey
        self.appID = appID
        
        shared.setupAppsFlyer()
    }
    
    override init() {
        super.init()
        
        assert(!Self.appID.isEmpty, "没有调用config初始化")
        
        AppsFlyerLib.shared().initialize(
            devKey: Self.devKey,
            appId: Self.appID
        )
        
        let appsflyerId = AppsFlyerLib.shared().getAppsFlyerUID()
        print("[AFSDK] AppsFlyer UID:", appsflyerId)
        
        #if DEBUG
        AppsFlyerLib.shared().isDebug = true
        #endif
        AppsFlyerLib.shared().waitForATTUserAuthorization(timeoutInterval: 60)
        AppsFlyerLib.shared().deepLinkDelegate = self
        AppsFlyerLib.shared().delegate = self
        
        AppsFlyerLib.shared().start()

        // 同步AppsflyerId给RevenueCat，一定要确保在IAP初始化后调用此方法
        IAPManager.shared.setAttribution(.appsFlyerID, value: appsflyerId)
        // 手动同步一次，原因见 https://www.revenuecat.com/docs/customers/customer-attributes
        Purchases.shared.syncAttributesAndOfferingsIfNeeded { _, _ in }

        
        NotificationCenter.default.addObserver(self, selector: #selector(didBecomeActive), name: UIApplication.didBecomeActiveNotification, object: nil)
    }
    
    public func setupAppsFlyer() {
        
        // 同步AppsflyerId给Mixpanel
        let appsflyerId = AppsFlyerLib.shared().getAppsFlyerUID()
        FIREvents.setUserProperty(name: "AppsflyerId", value: appsflyerId, platforms: [.mixPanel])
        
        AppsFlyerLib.shared().start { result, error in
            if let error {
                print("[AFSDK] Error starting AppsFlyer: \(error.localizedDescription)")
            } else {
                
                let appsflyerId = AppsFlyerLib.shared().getAppsFlyerUID()
                // 同步AppsflyerId给RevenueCat，一定要确保在IAP初始化后调用此方法
                IAPManager.shared.setAttribution(.appsFlyerID, value: appsflyerId)
                // 手动同步一次，原因见 https://www.revenuecat.com/docs/customers/customer-attributes
                Purchases.shared.syncAttributesAndOfferingsIfNeeded { _, _ in }
                print("[AFSDK] AppsFlyer started successfully with result: \(String(describing: result))")
            }
        }
    }
    
    func updateAppsFlyerIdToAdapty() {
//        Task {
//            do {
//                let appsflyerId = AppsFlyerLib.shared().getAppsFlyerUID()
//                try await Adapty.setIntegrationIdentifier(key: "appsflyer_id", value: appsflyerId)
//                print("[Analysis Require] Set AppsFlyer ADID to Adapty ✅: \(appsflyerId), for:", IAPManager.shared.iapSubID ?? "null")
//            } catch {
//                print("[Analysis Require] Set AppsFlyer ADID to Adapty ❌: \(error.localizedDescription)")
//            }
//        }
    }
    
    @objc func didBecomeActive() {

        setupAppsFlyer()
        
        // Only for ATT
        ATTrackingManager.requestTrackingAuthorization { (status) in
            switch status {
            case .denied:
                print("AuthorizationStatus is denied")
            case .notDetermined:
                print("AuthorizationStatus is notDetermined")
            case .restricted:
                print("AuthorizationStatus is restricted")
            case .authorized:
                print("AuthorizationStatus is authorized")
            @unknown default:
                fatalError("Invalid authorization status")
            }
        }
    }
}

extension AppsFlyerHelper: AppsFlyerDeepLinkDelegate, AppsFlyerLibDelegate {
    
    
    public func didResolveDeepLink(_ result: DeepLinkResult) {
        
        switch result.status {
        case .notFound:
            print("[AFSDK] Deep link not found")
        case .failure:
            print("[AFSDK] Error \(result.error?.localizedDescription ?? "unknown")")
        case .found:
            print("[AFSDK] Deep link found")
        }

        guard let deepLinkObj = result.deepLink else {
            print("[AFSDK] Could not extract deep link object")
            return
        }
        
        if let mediaSource = deepLinkObj.clickEvent["media_source"] as? String {
//            if let obj = InvitationLink(dictionary: deepLinkObj.clickEvent) {
//
//            }
        }

        if deepLinkObj.isDeferred {
            print("[AFSDK] This is a deferred deep link")
        } else {
            print("[AFSDK] This is a direct deep link")
        }
    }
    
    public func onConversionDataSuccess(_ conversionInfo: [AnyHashable: Any]) {
        print("[AFSDK] Conversion data: \(conversionInfo as NSDictionary)")
        
        UserDefaults.conversionDataFromAppsFlyer = conversionInfo
        let appsflyerId = AppsFlyerLib.shared().getAppsFlyerUID()
        // 同步AppsflyerId给RevenueCat，一定要确保在IAP初始化后调用此方法
        IAPManager.shared.setAttribution(.appsFlyerID, value: appsflyerId)
        // 手动同步一次，原因见 https://www.revenuecat.com/docs/customers/customer-attributes
        Purchases.shared.syncAttributesAndOfferingsIfNeeded { _, _ in }
        sendConversionDataToMixpanel(conversionInfo)
//        try await AdaptyIAP.updateInvideCode("GI1NL0")
        
        if let info = conversionInfo as? [String: Any?] {
            IAPManager.shared.setSuperwallUserAttributes(info)
        }
        
        if let mediaSource = conversionInfo["media_source"] as? String {
            
        }
    }
    
    func sendConversionDataToMixpanel(_ info: [AnyHashable: Any]) {
        var properties = [String: MixpanelType]()
        for (key, value) in info {
            guard let key = key as? String, let value = value as? MixpanelType else { continue }
            properties[key] = value
        }
        Mixpanel.mainInstance().people.set(properties: properties)
    }
    
    public func onConversionDataFail(_ error: any Error) {
        print("[AFSDK] Conversion data error: \(error.localizedDescription)")
    }
}

extension UserDefaults {
    static var conversionDataFromAppsFlyer: [AnyHashable: Any]? {
        get {
            guard let jsonData = UserDefaults.standard.data(forKey: "mediaSourceFromAppsFlyer"),
                  let json = try? JSONSerialization.jsonObject(with: jsonData, options: []) as? [AnyHashable: Any] else {
                return nil
            }
            return json
        }
        set {
            guard let dic = newValue else {
                return
            }
            let jsonData = try? JSONSerialization.data(withJSONObject: dic)
            UserDefaults.standard.set(jsonData, forKey: "mediaSourceFromAppsFlyer")
        }
    }
}
