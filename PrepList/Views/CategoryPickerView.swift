//
//  CategoryPickerView.swift
//  PrepList
//
//  Created by Sam on 23/12/26.
//
import SwiftUI

struct CategoryPickerField: View {
    @Binding var selection: ItemCategory

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Categoría")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AppTheme.primaryNavy)

            Menu {
                ForEach(ItemCategory.allCases) { option in
                    Button(option.rawValue) {
                        selection = option
                    }
                }
            } label: {
                HStack {
                    Text(selection.rawValue)
                        .foregroundStyle(.primary)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppTheme.secondaryText)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(AppTheme.inputBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(AppTheme.border, lineWidth: 1)
                )
            }
        }
    }
}
