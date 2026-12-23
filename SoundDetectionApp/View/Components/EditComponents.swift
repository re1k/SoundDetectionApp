// Target: iPhone only
import SwiftUI

// MARK: - Paged Options Row

/// A horizontally paged row of options with page dots.
struct PagedOptions<Content: View>: View {

    let count: Int
    let perPage: Int
    @ViewBuilder let content: (Int) -> Content

    @State private var page: Int? = 0

    private var pageCount: Int {
        (count + perPage - 1) / perPage
    }

    var body: some View {
        VStack(spacing: 6) {
            ScrollView(.horizontal) {
                HStack(spacing: 0) {
                    ForEach(0..<pageCount, id: \.self) { pageIndex in
                        HStack(spacing: 0) {
                            ForEach(0..<perPage, id: \.self) { slot in
                                let index = pageIndex * perPage + slot

                                Group {
                                    if index < count {
                                        content(index)
                                    } else {
                                        Color.clear.frame(width: 36, height: 36)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                            }
                        }
                        .containerRelativeFrame(.horizontal)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)
            .scrollPosition(id: $page)
            .scrollIndicators(.hidden)
            .frame(height: 40)

            HStack(spacing: 7) {
                ForEach(0..<pageCount, id: \.self) { index in
                    Circle()
                        .fill(index == (page ?? 0) ? AppColors.teal : AppColors.lightTeal)
                        .frame(width: 5, height: 5)
                }
            }
            .accessibilityHidden(true)
        }
    }
}

// MARK: - Waveform Icon
struct WaveformIcon: View {

    let heights: [CGFloat]

    var body: some View {
        HStack(spacing: 2) {
            ForEach(heights.indices, id: \.self) { index in
                Capsule()
                    .frame(width: 2, height: heights[index])
            }
        }
    }
}
