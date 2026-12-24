//
//  AppTheme.swift
//  PrepList
//
//  Created by Sam on 23/12/26.
//

import Foundation
import SwiftUI

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)

        let r = Double((value >> 16) & 0xFF) / 255.0
        let g = Double((value >> 8) & 0xFF) / 255.0
        let b = Double(value & 0xFF) / 255.0

        self.init(red: r, green: g, blue: b)
    }
}

enum AppTheme {
    static let background = Color(hex: "FCF7EF")
    static let cardBackground = Color.white
    static let inputBackground = Color(hex: "FAF5EE")
    static let border = Color(hex: "E9E0D3")
    static let divider = Color(hex: "F1E9DD")

    static let primaryNavy = Color(hex: "1B3352")
    static let buttonNavy = Color(hex: "294061")
    static let sageGreen = Color(hex: "7B997C")
    static let uncheckedFill = Color(hex: "F3ECE1")
    static let uncheckedBorder = Color(hex: "DDD3C4")
    static let progressTrack = Color(hex: "F0E7DA")
    static let completedText = Color(hex: "9A8880")
    static let secondaryText = Color(hex: "6E6A65")

    static func heading(size: CGFloat) -> Font {
        .custom("Noteworthy-Bold", size: size)
    }
    
 
}

extension View {
    func styledInputField() -> some View {
        self
            .font(.subheadline)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(AppTheme.inputBackground)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(AppTheme.border, lineWidth: 1)
            )
    }
    
    func cardStyle(padding: CGFloat = 18) -> some View {
            self
                .padding(padding)
                .background(AppTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(AppTheme.border, lineWidth: 1)
                )
        }
    
}


