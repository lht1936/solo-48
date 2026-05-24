import Foundation

class DataStorageService {
    static let shared = DataStorageService()
    
    private let fileManager = FileManager.default
    private var documentsDirectory: URL {
        fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    
    private var usageDataDirectory: URL {
        let dir = documentsDirectory.appendingPathComponent("AppTimeTracker", isDirectory: true)
        if !fileManager.fileExists(atPath: dir.path) {
            try? fileManager.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }
    
    private func usageFile(for date: Date) -> URL {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let dateString = formatter.string(from: date)
        return usageDataDirectory.appendingPathComponent("usage_\(dateString).json")
    }
    
    private var categoryMappingFile: URL {
        usageDataDirectory.appendingPathComponent("category_mapping.json")
    }
    
    private var settingsFile: URL {
        usageDataDirectory.appendingPathComponent("settings.json")
    }
    
    func saveUsageRecord(_ record: AppUsageRecord) {
        let fileURL = usageFile(for: record.startTime)
        var records = loadUsageRecords(for: record.startTime)
        records.append(record)
        saveRecords(records, to: fileURL)
    }
    
    func loadUsageRecords(for date: Date) -> [AppUsageRecord] {
        let fileURL = usageFile(for: date)
        guard let data = try? Data(contentsOf: fileURL) else {
            return []
        }
        let decoder = JSONDecoder()
        return (try? decoder.decode([AppUsageRecord].self, from: data)) ?? []
    }
    
    func loadUsageRecords(from startDate: Date, to endDate: Date) -> [AppUsageRecord] {
        var allRecords: [AppUsageRecord] = []
        var currentDate = startDate
        
        while currentDate <= endDate {
            let records = loadUsageRecords(for: currentDate)
            allRecords.append(contentsOf: records)
            currentDate = Calendar.current.date(byAdding: .day, value: 1, to: currentDate)!
        }
        
        return allRecords
    }
    
    private func saveRecords(_ records: [AppUsageRecord], to fileURL: URL) {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        if let data = try? encoder.encode(records) {
            try? data.write(to: fileURL)
        }
    }
    
    func saveCategoryMapping(_ mapping: AppCategoryMapping) {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        if let data = try? encoder.encode(mapping) {
            try? data.write(to: categoryMappingFile)
        }
    }
    
    func loadCategoryMapping() -> AppCategoryMapping {
        guard let data = try? Data(contentsOf: categoryMappingFile) else {
            return AppCategoryMapping(mappings: [:])
        }
        let decoder = JSONDecoder()
        return (try? decoder.decode(AppCategoryMapping.self, from: data)) ?? AppCategoryMapping(mappings: [:])
    }
    
    func saveSettings(_ settings: AppSettings) {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        if let data = try? encoder.encode(settings) {
            try? data.write(to: settingsFile)
        }
    }
    
    func loadSettings() -> AppSettings {
        guard let data = try? Data(contentsOf: settingsFile) else {
            return AppSettings()
        }
        let decoder = JSONDecoder()
        return (try? decoder.decode(AppSettings.self, from: data)) ?? AppSettings()
    }
}

struct AppSettings: Codable {
    var dailyLimitMinutes: Int = 480
    var reminderEnabled: Bool = true
    var launchAtLogin: Bool = false
}
