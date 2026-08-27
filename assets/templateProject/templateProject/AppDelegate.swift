import UIKit
import FirebaseCore
import OOGReview
import Mixpanel
import IAPManager
import AppsFlyerLib
import FirebaseMessaging
@_exported import Components
@_exported import BaseOOG
@_exported import SnapKit
import RevenueCat
import MPEvent
import FIREvents
import Statsig
import MPEvent
import StatsigHelper

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    private(set) static var shared: AppDelegate?
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        Self.shared = self
        FirebaseApp.configure()
        initLocalized()
        initIAP()
        initMixpanel()
        initStatsig()
        initAppsFlyer()
        initOOGReview()
        initManager()
        saveVersion()
        
        application.registerForRemoteNotifications()
    
        return true
    }

    // MARK: UISceneSession Lifecycle

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        // Called when the user discards a scene session.
        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
    }


    // MARK: - Notification
    func application(_: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any]) {

    }

    func application(_: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        Messaging.messaging().appDidReceiveMessage(userInfo)

        completionHandler(.newData)
    }

    func application(_: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        Messaging.messaging().apnsToken = deviceToken
    }
}

// MARK: 初始化配置
private extension AppDelegate {
    
    func appVersion() -> String? {
        let res = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
        return res
    }
    
    func initLocalized() {
        Localized.setupLanguage()
    }
    
    func initMixpanel() {
        var isDebug = false
#if DEBUG
//        isDebug = true
#endif
        MPEvent.shared.config(
            token: QACheck.Mixpanel.token,
            isDebug: isDebug,
            subscribeActive: IAPManager.shared.isActive
        ) {
            let mp = Mixpanel.mainInstance()
            IAPManager.shared.setAttribution(
                .mixpanelDistinctID,
                value: mp.distinctId
            )
            Purchases.shared.syncAttributesAndOfferingsIfNeeded { _, _ in }
            
        }
    }
    
    func initIAP() {
        IAPManager.config(
            sdk: .rc,
            platforms: [.firebase, .mixPanel, .statsig],
            param: { iapConfig in
                iapConfig.iapPlacements = QACheck.RC.Placement.all
                iapConfig.iapPublicKey = QACheck.RC.key
                iapConfig.iapIdentify = QACheck.RC.identify
                iapConfig.iapPaywallPublicKey = QACheck.Superwall.key
                iapConfig.iapPaywallDataCollectionEnable = true
            },
            completion: { err in
                AppsFlyerHelper.shared.setupAppsFlyer()
                
            }
        )
        
        IAPManager.shared.enablePassivePaywall { result in
            
        } restoreHandler: { result in
            
        } isSubscribedHandler: {
            return IAPManager.shared.isActive
        }
        
        
        IAPManager.notificationCenter.addObserver(
            needUpdatePurchaseState: self,
            selector: #selector(updateSubscriptionStatus)
        )
    }
    
    // MARK: - Statsig
    /// 初始化 Statsig
    /// 切记放在 Mixpanel 初始化之后调用
    private func initStatsig() {
        StatsigOOG.start(
            customConfig: configStatsigProperty
        ) { sTableID in
            if let tableid = sTableID {
                Mixpanel.mainInstance().people.set(
                    property: "statsig_stable_id",
                    to: tableid
                )
            }
        }
    }
    
    func configStatsigProperty(
        config: inout OOGStatsigCustomConfig
    ) {
        let mp = Mixpanel.mainInstance()
        config.sub_ID = IAPManager.shared.iapSubID
        config.mxDistinctId = mp.distinctId
        config.isSubscriber = IAPManager.shared.isActive
        config.total_completed_workouts = 0
        config.total_liked_workouts = 0
        print("[MP] Distinct ID:", mp.distinctId)
        
        let usr = mp.currentSuperProperties()
        
        config.first_seen = (usr["first_seen"] as? String) ?? Date().yearMonthDayString
        let versionArr = userGetArr(key: "LastVersion")?.compactMap({"\($0)"})
        config.first_version = versionArr?.first ?? appVersion()
        config.dict = usr
    }
    
    func initAppsFlyer() {
        AppsFlyerHelper.config(
            devKey: QACheck.appsFlyerDevKey,
            appID: QACheck.APP_ID
        )
    }
    
    @objc private func updateSubscriptionStatus() {
//        FIREvents.sendProperty(
//            user: .is_subscriber,
//            value: IAPManager.shared.isActive ? "true" : "false"
//        )
    }
    
    func initOOGReview() {
        OOGReview.shared.config = .init(
            appChannelUrl: QACheck.Slack.inAppFeedback,
            workoutChannelUrl: QACheck.Slack.workoutReview,
            extraChannelUrl: QACheck.Slack.workoutReview,
            extraChannelUrl1: QACheck.Slack.workoutReview,
            distinctId: Mixpanel.mainInstance().distinctId
        )
    }
    
    func initManager() {
        
    }
    
    func saveVersion() {
        var versionArr = userGetArr(key: "LastVersion")?.compactMap({"\($0)"}) ?? []
        let currentVersion = appVersion() ?? ""
        if !versionArr.contains(currentVersion) && !currentVersion.isEmpty {
            versionArr.append(currentVersion)
            userSaveArr(key: "LastVersion", value: versionArr)
        }
    }
}
