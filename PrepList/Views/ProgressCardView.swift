//
//  ProgressCardView.swift
//  PrepList
//
//  Created by Sam on 23/12/26.
//

import SwiftUI

struct ProgressCardView: View {
    let completed: Int
    let total: Int
    let progress: Double

    private var percentage: Int {
        Int((progress * 100).rounded())
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("\(completed) de \(total) listos")
                    .font(AppTheme.heading(size: 19))
                    .foregroundStyle(AppTheme.primaryNavy)
                Spacer()
                Text("\(percentage)%")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.primaryNavy)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(AppTheme.progressTrack)

                    Capsule()
                        .fill(AppTheme.sageGreen)
                        .frame(width: geo.size.width * progress)
                        .animation(.easeInOut(duration: 0.25), value: progress)
                }
            }
            .frame(height: 10)
        }
        .cardStyle(padding: 16)
    }
}
