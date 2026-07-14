import UIKit
import Foundation
import Onboarding
import Components
import OOGFontKit

@MainActor
class GeneralOBViewModel {
    
    static let shared = GeneralOBViewModel()
    
    var mainVC: OBMainViewController {
        return OBMainViewController(dataSource: self)
    }
    
    private var allObPages: [OBPage] {
        let arr = GeneralOBPage.allCases
        return arr.map { $0.obPage }
    }
    
}

extension GeneralOBViewModel: OnboardingPagesDataSource {
    
    var pageSections: [Onboarding.OBPageSection] {
        [allObPages]
    }

    func titlePageSections() -> [Onboarding.OBTitleSection] {
        [
            OBTitleSection(
                title: "Goal",
                pages: allObPages
            )
        ]
    }

    func pageViewController(type pageType: Onboarding.OBPage) -> (any Onboarding.OBViewControllerProtocol)? {
        
        guard let page = GeneralOBPage.create(
            pageType.name
        ) else {
            return nil
        }
        return page.vc
    }

    var prevIgnorePages: Set<Onboarding.OBPage> {
        let res = GeneralOBPage.prevIgnores
        return Set(res)
    }

    var themeConfiguration: Onboarding.OBThemeConfiguration {
        .init(
            progressTintColor: .red,
            progressTrackColor: .init("#EDEFF5"),
            progressBarMaxWidth: cx390(200),
            progressBarHeight: cx390(4),
            progressBarCornerRadius: cx390(2),
            backButtonImage: .init(named: "GeneralOB/icon_back"),
            backButtonLeadingMargin: cx390(6),
            sectionTitleColor: .init("#323233"),
            sectionTitleFont: .poppins(.semiBold, fontSize: cx390(14))
        )
    }
}
