import Foundation
import SwiftUI
import AppKit

class MainViewModel: ObservableObject {
    @Published var selectedPeriod: DataAggregationService.AggregationPeriod = .day
    @Published var selectedDate: Date = Date()
    @Published var showSettings = false
    @Published var showCategoryEditor = false
    
    private let monitor = AppMonitorService.shared
    private let aggregation = DataAggregationService.shared
    private let storage = DataStorageService.shared
    
    var todayTotalDuration: TimeInterval {
        monitor.todayTotalDuration
    }
    
    var currentAppName: String {
        monitor.currentApp?.localizedName ?? "无"
    }
    
    var topApps: [(name: String, duration: TimeInterval)] {
        aggregation.getTopApps(for: selectedDate)
    }
    
    var dailySummary: DailyUsageSummary {
        aggregation.getDailySummary(for: selectedDate)
    }
    
    var weeklySummaries: [DailyUsageSummary] {
        aggregation.getWeeklySummary(for: selectedDate)
    }
    
    var monthlySummaries: [DailyUsageSummary] {
        aggregation.getMonthlySummary(for: selectedDate)
    }
    
    var categoryBreakdown: [AppCategory: TimeInterval] {
        aggregation.getCategoryBreakdown(for: selectedPeriod, date: selectedDate)
    }
    
    func previousPeriod() {
        let calendar = Calendar.current
        switch selectedPeriod {
        case .day:
            selectedDate = calendar.date(byAdding: .day, value: -1, to: selectedDate) ?? selectedDate
        case .week:
            selectedDate = calendar.date(byAdding: .weekOfYear, value: -1, to: selectedDate) ?? selectedDate
        case .month:
            selectedDate = calendar.date(byAdding: .month, value: -1, to: selectedDate) ?? selectedDate
        }
    }
    
    func nextPeriod() {
        let calendar = Calendar.current
        switch selectedPeriod {
        case .day:
            selectedDate = calendar.date(byAdding: .day, value: 1, to: selectedDate) ?? selectedDate
        case .week:
            selectedDate = calendar.date(byAdding: .weekOfYear, value: 1, to: selectedDate) ?? selectedDate
        case .month:
            selectedDate = calendar.date(byAdding: .month, value: 1, to: selectedDate) ?? selectedDate
        }
    }
    
    func periodTitle() -> String {
        let formatter = DateFormatter()
        switch selectedPeriod {
        case .day:
            formatter.dateFormat = "yyyy年MM月dd日"
            return formatter.string(from: selectedDate)
        case .week:
            formatter.dateFormat = "yyyy年第ww周"
            return formatter.string(from: selectedDate)
        case .month:
            formatter.dateFormat = "yyyy年MM月"
            return formatter.string(from: selectedDate)
        }
    }
    
    func updateCategory(for bundleId: String, category: AppCategory) {
        var mapping = storage.loadCategoryMapping()
        mapping.mappings[bundleId] = category
        storage.saveCategoryMapping(mapping)
    }
    
    func getCategory(for bundleId: String) -> AppCategory {
        let mapping = storage.loadCategoryMapping()
        return mapping.mappings[bundleId] ?? .other
    }
    
    func getAllAppIds() -> [String] {
        let mapping = storage.loadCategoryMapping()
        return Array(mapping.mappings.keys.sorted())
    }
}
