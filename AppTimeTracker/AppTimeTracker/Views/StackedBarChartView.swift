import SwiftUI

struct StackedBarChartView: View {
    let summaries: [DailyUsageSummary]
    let maxHeight: CGFloat = 200
    
    private var maxDuration: TimeInterval {
        summaries.map { $0.totalDuration }.max() ?? 1
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("使用时长趋势")
                .font(.headline)
                .padding(.bottom, 4)
            
            HStack(alignment: .bottom, spacing: 8) {
                ForEach(summaries) { summary in
                    VStack(spacing: 4) {
                        StackedBar(summary: summary, maxDuration: maxDuration, maxHeight: maxHeight)
                        
                        Text(dayAbbreviation(for: summary.date))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            HStack(spacing: 16) {
                ForEach(AppCategory.allCases, id: \.self) { category in
                    HStack(spacing: 4) {
                        Circle()
                            .fill(color(for: category))
                            .frame(width: 8, height: 8)
                        Text(category.rawValue)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(.top, 8)
        }
    }
    
    private func dayAbbreviation(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "E"
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: date)
    }
    
    private func color(for category: AppCategory) -> Color {
        switch category {
        case .work:
            return .blue
        case .entertainment:
            return .orange
        case .other:
            return .gray
        }
    }
}

struct StackedBar: View {
    let summary: DailyUsageSummary
    let maxDuration: TimeInterval
    let maxHeight: CGFloat
    
    var body: some View {
        VStack(spacing: 0) {
            let sortedCategories = [AppCategory.entertainment, .work, .other]
            ForEach(sortedCategories, id: \.self) { category in
                let duration = summary.categoryDurations[category] ?? 0
                let height = duration > 0 ? CGFloat(duration / maxDuration) * maxHeight : 0
                Rectangle()
                    .fill(color(for: category))
                    .frame(width: 20, height: max(height, 1))
            }
        }
        .frame(height: maxHeight, alignment: .bottom)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(4)
    }
    
    private func color(for category: AppCategory) -> Color {
        switch category {
        case .work:
            return .blue
        case .entertainment:
            return .orange
        case .other:
            return .gray
        }
    }
}
