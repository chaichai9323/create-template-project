import Foundation
import IAPManager
import StatsigHelper
import Statsig

enum QACheck {
    
    static let APP_NAME = "templateProject"
    
    static let APP_ID = "templateProjectId"
    
    static let TERM_OF_USE_URL = "https://www.workoutinc.net/terms-of-use"
    static let PRIVACY_URL = "https://www.workoutinc.net/privacy-policy"
}

// MARK: - 服务器地址
extension QACheck {
    //MARK: - CMS Host
    static let cmsHost: String = {
    #if AppStoreEnv
        "https://mango.7mfitness.com"
    #else
    #if DEBUG
        "https://mango-pre.7mfitness.com"
//        "https://core-app-test.7mfitness.com"
    //    "https://core-app-dev.7mfitness.com"
    #else
        "https://mango.7mfitness.com"
    #endif
    #endif
    }()
}

extension QACheck {
    // MARK: - 兜底产品配置
    enum DefaultProduct: String, CaseIterable {
        case supporter_monthly
        case supporter_yearly
        case supporter_yearly_1
        case supporter_yearly_2
        case supporter_yearly_1_notrial
        
        var productId: String {
            return "com.oneothergame.templateProject." + rawValue
        }
        
        var unit: IAPUnit {
            switch self {
            case .supporter_monthly: .month
            case .supporter_yearly: .year
            case .supporter_yearly_1: .year
            case .supporter_yearly_2: .year
            case .supporter_yearly_1_notrial:
                    .year
            }
        }
        
        var price: Double {
            switch self {
            case .supporter_monthly: 19.99
            case .supporter_yearly: 39.99
            case .supporter_yearly_1: 29.99
            case .supporter_yearly_2: 19.99
            case .supporter_yearly_1_notrial:
                29.99
            }
        }
        
        var priceString: String {
            "$\(price)"
        }
        
        var trialDays: Int {
            switch self {
            case .supporter_yearly: 7
            default: 0
            }
        }
    }
    
    // MARK: - RC
    enum RC {
        enum Placement: String, CaseIterable {
            case standard
            case onboarding
            case banner
            case `default`
            case retain
            
            static var all: [String] {
                allCases.map { $0.rawValue }
            }
            
            var products: [QACheck.DefaultProduct] {
                switch self {
                case .standard: [
                    .supporter_yearly_1_notrial,
                    .supporter_monthly
                ]
                case .onboarding: [
                    .supporter_yearly,
                    .supporter_monthly
                ]
                case .banner: [
                    .supporter_yearly_1_notrial,
                    .supporter_monthly
                ]
                case .default:
                    QACheck.DefaultProduct.allCases
                case .retain: [
                    .supporter_yearly_2,
                    .supporter_yearly
                ]
                }
            }
        }
        
#if DEBUG
        static let key = "templateProject"
#else
        static let key = "templateProject"
#endif
        
       
        
        
        static let identify = "premium_access"
    }
    
    //MARK: - SuperWall
    enum Superwall {
        static let key: String = {
#if AppStoreEnv
           "templateProject"
#else
            "templateProject"
#endif
        }()
        
        enum Trigger: String {
            case onboarding = "onboarding.paywall"
            case standard = "standard.paywall"
            case banner = "banner.paywall"
            case launch = "app.launch.frontend"
        }
    }
}

// MARK: - Statsig
struct StatsigOOG: OOGStatsigConfigProtocol {
    static let apiKey = "templateProject"
    
    static let env: StatsigEnvironment.EnvironmentTier = {
#if AppStoreEnv
        .Production
#else
#if DEBUG
        .Development
#else
        .Staging
#endif
#endif
    }()
    
    
    enum Experiment: String, OOGStatsigExperiment {
        case obflow = "obflow"
        
        enum Key: String {
            case NEW = "NEW"
        }
        
        static let obflowDefaultValue = true
    }
}

// MARK: - Mixpanel
extension QACheck {
    enum Mixpanel {
        static let token: String =  {
#if AppStoreEnv // 线上环境
            "templateProject"
#else
            "templateProject"
#endif
        }()
    }
}

// MARK: - AppsFlyer
extension QACheck {
    
    static let appsFlyerDevKey: String = {
#if AppStoreEnv
      "templateProject"
#else
        "templateProject"
#endif
    }()
    
}

// MARK: - Slack
extension QACheck {
    enum Slack {
        static let inAppFeedback: String =  {
#if AppStoreEnv
            "template-project"
#else
            "template-project"
#endif
        }()
        
        static let workoutReview: String = {
#if AppStoreEnv
            "template-project"
#else
            "template-project"
#endif
        }()
    }
}
