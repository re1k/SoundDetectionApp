import SwiftUI

enum AppDesign {
    
    // MARK: - Font Sizes
    
    enum FontSize {
        static let small: CGFloat = 15
        static let regular: CGFloat = 18
        static let medium: CGFloat = 20
        static let title: CGFloat = 26
    }
    
    // MARK: - Fonts
    
    enum Fonts {
        static let regular = Font.system(size: FontSize.regular)
        static let medium = Font.system(
            size: FontSize.medium,
            weight: .medium
        )
        static let bold = Font.system(
            size: FontSize.title,
            weight: .bold
        )
    }
    
    // MARK: - Corner Radius
    
    

    enum AppDesign {
        
        // MARK: - Font Sizes
        
        enum FontSize {
            static let small: CGFloat = 15
            static let regular: CGFloat = 18
            static let medium: CGFloat = 20
            static let title: CGFloat = 26
        }
        
        // MARK: - Fonts
        
        enum Fonts {
            static let regular = Font.system(size: FontSize.regular)
            static let medium = Font.system(
                size: FontSize.medium,
                weight: .medium
            )
            static let bold = Font.system(
                size: FontSize.title,
                weight: .bold
            )
        }
        
        // MARK: - Corner Radius
        
        enum Radius {
            static let small: CGFloat = 15
            static let medium: CGFloat = 22
            static let large: CGFloat = 25
            static let capsule: CGFloat = 100
        }
        
        // MARK: - Spacing
        
        enum Spacing {
            static let small: CGFloat = 10
            static let medium: CGFloat = 15
            static let large: CGFloat = 20
            static let section: CGFloat = 22
        }
    }
    enum Radius {
        static let small: CGFloat = 15
        static let medium: CGFloat = 22
        static let large: CGFloat = 25
        static let capsule: CGFloat = 100
    }
    
    // MARK: - Spacing
    
    enum Spacing {
        static let small: CGFloat = 10
        static let medium: CGFloat = 15
        static let large: CGFloat = 20
        static let section: CGFloat = 22
    }
}
