import Foundation

enum AppCategory: String, Codable, CaseIterable {
    case work = "工作"
    case entertainment = "娱乐"
    case other = "其他"
}

struct AppUsageRecord: Identifiable, Codable {
    let id: UUID
    let bundleIdentifier: String
    let appName: String
    let startTime: Date
    let endTime: Date
    let duration: TimeInterval
    var category: AppCategory
    
    init(bundleIdentifier: String, appName: String, startTime: Date, endTime: Date, category: AppCategory = .other) {
        self.id = UUID()
        self.bundleIdentifier = bundleIdentifier
        self.appName = appName
        self.startTime = startTime
        self.endTime = endTime
        self.duration = endTime.timeIntervalSince(startTime)
        self.category = category
    }
}

struct DailyUsageSummary: Identifiable {
    let id = UUID()
    let date: Date
    let appUsages: [String: TimeInterval]
    let totalDuration: TimeInterval
    let categoryDurations: [AppCategory: TimeInterval]
}

struct AppCategoryMapping: Codable {
    var mappings: [String: AppCategory]
}
