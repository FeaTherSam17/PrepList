//
//  CategoryCardView.swift
//  PrepList
//
//  Created by Sam on 23/12/26.
//
import SwiftUI

struct CategoryCardView: View {
    let category: ItemCategory
    let items: [ChecklistItem]
    let completedCount: Int
    let onToggle: (ChecklistItem) -> Void
    let onEdit: (ChecklistItem) -> Void
    let onDelete: (ChecklistItem) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(category.rawValue)
                    .font(AppTheme.heading(size: 26))
                    .foregroundStyle(AppTheme.primaryNavy)
                Spacer()
                Text("\(completedCount)/\(items.count)")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryText)
            }
            .padding(.horizontal, 4)

            VStack(spacing: 0) {
                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                    itemRow(for: item)

                    if index < items.count - 1 {
                        Rectangle()
                            .fill(AppTheme.divider)
                            .frame(height: 1)
                            .padding(.horizontal, 14)
                    }
                }
            }
            .cardStyle(padding: 0)
        }
    }

    private func itemRow(for item: ChecklistItem) -> some View {
        HStack(spacing: 14) {
            Button {
                onToggle(item)
            } label: {
                ZStack {
                    Circle()
                        .fill(item.isCompleted ? AppTheme.sageGreen : AppTheme.uncheckedFill)
                        .frame(width: 28, height: 28)
                        .overlay(
                            Circle()
                                .stroke(item.isCompleted ? Color.clear : AppTheme.uncheckedBorder, lineWidth: 1.2)
                        )

                    if item.isCompleted {
                        Image(systemName: "checkmark")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.white)
                    }
                }
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .font(.body)
                    .foregroundStyle(item.isCompleted ? AppTheme.completedText : .primary)
                    .strikethrough(item.isCompleted, color: AppTheme.completedText)

                if let note = item.note {
                    Text(note)
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 14) {
                Button {
                    onEdit(item)
                } label: {
                    Image(systemName: "pencil")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                        .padding(4)
                }
                .buttonStyle(.plain)

                Button {
                    onDelete(item)
                } label: {
                    Image(systemName: "trash")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                        .padding(4)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}
