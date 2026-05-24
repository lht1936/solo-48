import Foundation

class DataAggregationService {
    static let shared = DataAggregationService()
    
    private let storage = DataStorageService.shared
    
    enum AggregationPeriod {
        case day
        case week
        case month
    }
    
    func getDailySummary(for date: Date) -> DailyUsageSummary {
        let records = storage.loadUsageRecords(for: date)
        return summarizeRecords(records, for: date)
    }
    
    func getWeeklySummary(for date: Date) -> [DailyUsageSummary] {
        let calendar = Calendar.current
        let weekRange = calendar.dateInterval(of: .weekOfYear, for: date)!
        
        var summaries: [DailyUsageSummary] = []
        var currentDate = weekRange.start
        
        while currentDate < weekRange.end {
            let summary = getDailySummary(for: currentDate)
            summaries.append(summary)
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate)!
        }
        
        return summaries
    }
    
    func getMonthlySummary(for date: Date) -> [DailyUsageSummary] {
        let calendar = Calendar.current
        let monthRange = calendar.dateInterval(of: .month, for: date)!
        
        var summaries: [DailyUsageSummary] = []
        var currentDate = monthRange.start
        
        while currentDate < monthRange.end {
            let summary = getDailySummary(for: currentDate)
            summaries.append(summary)
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate)!
        }
        
        return summaries
    }
    
    private func summarizeRecords(_ records: [AppUsageRecord], for date: Date) -> DailyUsageSummary {
        var appUsages: [String: TimeInterval] = [:]
        var categoryDurations: [AppCategory: TimeInterval] = [:]
        
        for record in records {
            appUsages[record.appName, default: 0] += record.duration
            categoryDurations[record.category, default: 0] += record.duration
        }
        
        let totalDuration = appUsages.values.reduce(0, +)
        
        return DailyUsageSummary(
            date: date,
            appUsages: appUsages,
            totalDuration: totalDuration,
            categoryDurations: categoryDurations
        )
    }
    
    func getTopApps(for date: Date, limit: Int = 5) -> [(name: String, duration: TimeInterval)] {
        let summary = getDailySummary(for: date)
        return summary.appUsages
            .sorted { $0.value > $1.value }
            .prefix(limit)
            .map { (name: $0.key, duration: $0.value) }
    }
    
    func getCategoryBreakdown(for period: AggregationPeriod, date: Date) -> [AppCategory: TimeInterval] {
        let summaries: [DailyUsageSummary]
        
        switch period {
        case .day:
            summaries = [getDailySummary(for: date)]
        case .week:
            summaries = getWeeklySummary(for: date)
        case .month:
            summaries = getMonthlySummary(for: date)
        }
        
        var categoryTotals: [AppCategory: TimeInterval] = [:]
        
        for summary in summaries {
            for (category, duration) in summary.categoryDurations {
                categoryTotals[category, default: 0] += duration
            }
        }
        
        return categoryTotals
    }
}

extension TimeInterval {
    func formattedHourMinute() -> String {
        let hours = Int(self) / 3600
        let minutes = (Int(self) % 3600) / 60
        if hours > 0 {
            return "\(hours)小时\(minutes)分钟"
        } else {
            return "\(minutes)分钟"
        }
    }
    
    func formattedShort() -> String {
        let hours = Int(self) / 3600
        let minutes = (Int(self) % 3600) / 60
        if hours > 0 {
            return String(format: "%d:%02d", hours, minutes)
        } else {
            return "\(minutes)分"
        }
    }
}
