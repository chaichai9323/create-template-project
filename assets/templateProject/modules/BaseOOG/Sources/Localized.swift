import Foundation

extension Notification.Name {
    public static let languageDidChangedNoti = Notification.Name("Localized.LanguageDidChanged")
}

public class Localized {
    
    // 语言种类(顺序最好与文件目录枚举对应)
    public enum Languages: String, CaseIterable {
        case ENGLISH = "English"
        case SPANISH = "Español"
        case FRANCH = "Français"
        case PORTUGUESE = "Português"
//        case ARABIC = "العربية"
        case GERMAN = "Deutsch"
        case INDONESIAN = "Bahasa Indonesia"
        case DUTCH = "Nederlands"
        case SWEDISH = "Svenska"
        case CHINESE = "中文"
        case ITALIAN = "Italiano"
        case DANISH = "Dansk"
        case Russian   = "PyссKИй"
        case Polish    = "Polski"
        case Japanese  = "やまと"
        case Turkish   = "Türkçe"
        case Korean    = "한국어"
        case Thai      = "ภาษาไทย"
        case Hindi     = "हिन्दी"
        case Croatian  = "Hrvatski"
        case Czech     = "Čeština"
        case Romanian  = "Română"
        case Hungarian = "Magyar"
        
        public var bundle: String {
            switch self {
            case .ENGLISH   : "en"
            case .SPANISH   : "es"
            case .FRANCH    : "fr"
            case .PORTUGUESE: "pt"
//          case .ARABIC    : "ar"
            case .GERMAN    : "de"
            case .INDONESIAN: "id"
            case .DUTCH     : "nl"
            case .SWEDISH   : "sv"
            case .CHINESE   : "zh"
            case .ITALIAN   : "it"
            case .DANISH    : "da"
            case .Russian   : "ru"
            case .Polish    : "pl"
            case .Japanese  : "ja"
            case .Turkish   : "tr"
            case .Korean    : "ko"
            case .Thai      : "th"
            case .Hindi     : "hi"
            case .Croatian  : "hr"
            case .Czech     : "cs"
            case .Romanian  : "ro"
            case .Hungarian : "hu"
            }
        }
     
        static var allBundles: [String] {
            return allCases.map { $0.bundle }
        }
    }
    
    private static let LAN_KEY = "current_lanuage"
    
    public static var currentLanguage: String {
        let res = Languages.allCases.first {
            $0.bundle == current
        } ?? .ENGLISH
        return res.rawValue
    }
    
    private static var systemLanguage: String {
        guard let lans = UserDefaults.standard.object(
            forKey: "AppleLanguages"
        ) as? [String],
              let lan = lans.first,
              let bundle = Languages.allBundles.first(
                where: { lan.hasPrefix($0) }
              ) else {
            return Languages.ENGLISH.bundle
        }
        return bundle
    }
    
    public static func setupLanguage() {
        let user = UserDefaults.standard
        if user.string(forKey: LAN_KEY) == nil {
            current = systemLanguage
        }
    }
    
    public static var current: String {
        get {
            guard let key = UserDefaults.standard.string(
                forKey: LAN_KEY
            ), Languages.allBundles.contains(key) else {
                return Languages.ENGLISH.bundle
            }
            return key
        }
        set {
            guard Languages.allBundles.contains(
                newValue
            ) else {
                return
            }
            UserDefaults.standard.set(
                newValue,
                forKey: LAN_KEY
            )
            UserDefaults.standard.synchronize()
        }
    }
    
    public static var isArabic: Bool {
        if current == "ar" {
            return true
        }
        return false
    }
    
    public static var isDE: Bool {
        if current == Languages.GERMAN.bundle {
            return true
        }
        return false
    }
    
    public static var isCN: Bool {
        if current == Languages.CHINESE.bundle {
            return true
        }
        return false
    }
    
    public static var isEN: Bool {
        if current == Languages.ENGLISH.bundle {
            return true
        }
        return false
    }
    
    public static func bundle() -> Bundle {
        guard let path = Bundle.main.path(
            forResource: current ,
            ofType: "lproj"
        ), let bundle = Bundle(
            path: path
        ) else {
            return .main
        }
        return bundle
    }

    /*
    public class func updateRTL() {
        UIView.appearance().semanticContentAttribute = Localized.isArabic ? .forceRightToLeft : .forceLeftToRight
        UITabBar.appearance().semanticContentAttribute = Localized.isArabic ? .forceRightToLeft : .forceLeftToRight
        UISearchBar.appearance().semanticContentAttribute = Localized.isArabic ? .forceRightToLeft : .forceLeftToRight
        UINavigationBar.appearance().semanticContentAttribute = Localized.isArabic ? .forceRightToLeft : .forceLeftToRight
        
        //UISearchBar.appearance().searchTextPositionAdjustment = .zero
        
        UILabel.appearance().semanticContentAttribute = Localized.isArabic ? .forceRightToLeft : .forceLeftToRight
        UIButton.appearance().semanticContentAttribute = Localized.isArabic ? .forceRightToLeft : .forceLeftToRight
        UIImageView.appearance().semanticContentAttribute = Localized.isArabic ? .forceRightToLeft : .forceLeftToRight
        
        UILabel.appearance().textAlignment = Localized.isArabic ? .right : .left
        
        UITableView.appearance().semanticContentAttribute = Localized.isArabic ? .forceRightToLeft : .forceLeftToRight
        UIScrollView.appearance().semanticContentAttribute = Localized.isArabic ? .forceRightToLeft : .forceLeftToRight
        UICollectionView.appearance().semanticContentAttribute = Localized.isArabic ? .forceRightToLeft : .forceLeftToRight
        
        UITableViewCell.appearance().semanticContentAttribute = Localized.isArabic ? .forceRightToLeft : .forceLeftToRight
        UICollectionViewCell.appearance().semanticContentAttribute = Localized.isArabic ? .forceRightToLeft : .forceLeftToRight
        
        UISlider.appearance().semanticContentAttribute = Localized.isArabic ? .forceRightToLeft : .forceLeftToRight
        UIProgressView.appearance().semanticContentAttribute = Localized.isArabic ? .forceRightToLeft : .forceLeftToRight
        UISegmentedControl.appearance().semanticContentAttribute = Localized.isArabic ? .forceRightToLeft : .forceLeftToRight
        
        UITextView.appearance().semanticContentAttribute = Localized.isArabic ? .forceRightToLeft : .forceLeftToRight
        UITextField.appearance().semanticContentAttribute = Localized.isArabic ? .forceRightToLeft : .forceLeftToRight
    }
    */
    public static var languageEnv: String {
        return String(current.prefix(2))
    }
}

