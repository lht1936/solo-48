import Foundation
import AppKit

class AppMonitorService: ObservableObject {
    static let shared = AppMonitorService()
    
    @Published var currentApp: NSRunningApplication?
    @Published var todayTotalDuration: TimeInterval = 0
    @Published var appDurations: [String: TimeInterval] = [:]
    
    private var currentAppStartTime: Date?
    private var currentAppBundleId: String?
    private var timer: Timer?
    private let storage = DataStorageService.shared
    
    private init() {
        startMonitoring()
        loadTodayData()
    }
    
    func startMonitoring() {
        NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            self?.handleAppChange(notification)
        }
        
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.updateDuration()
        }
        
        if let currentApp = NSWorkspace.shared.frontmostApplication {
            currentAppBundleId = currentApp.bundleIdentifier
            currentAppStartTime = Date()
            self.currentApp = currentApp
        }
    }
    
    private func handleAppChange(_ notification: Notification) {
        if let previousAppBundleId = currentAppBundleId,
           let startTime = currentAppStartTime,
           let previousApp = currentApp {
            let endTime = Date()
            let category = getCategory(for: previousAppBundleId)
            let record = AppUsageRecord(
                bundleIdentifier: previousAppBundleId,
                appName: previousApp.localizedName ?? previousAppBundleId,
                startTime: startTime,
                endTime: endTime,
                category: category
            )
            storage.saveUsageRecord(record)
        }
        
        if let newApp = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication {
            currentApp = newApp
            currentAppBundleId = newApp.bundleIdentifier
            currentAppStartTime = Date()
        }
        
        loadTodayData()
    }
    
    private func updateDuration() {
        guard let bundleId = currentAppBundleId,
              let startTime = currentAppStartTime else { return }
        
        let currentDuration = Date().timeIntervalSince(startTime)
        
        var updatedDurations = appDurations
        updatedDurations[bundleId] = (updatedDurations[bundleId] ?? 0) + 1
        appDurations = updatedDurations
        
        todayTotalDuration += 1
        
        checkDailyLimit()
    }
    
    private func loadTodayData() {
        let today = Date()
        let records = storage.loadUsageRecords(for: today)
        
        var durations: [String: TimeInterval] = [:]
        for record in records {
            durations[record.bundleIdentifier, default: 0] += record.duration
        }
        appDurations = durations
        todayTotalDuration = durations.values.reduce(0, +)
    }
    
    private func getCategory(for bundleId: String) -> AppCategory {
        let mapping = storage.loadCategoryMapping()
        return mapping.mappings[bundleId] ?? .other
    }
    
    func getAppName(for bundleId: String) -> String {
        let today = Date()
        let records = storage.loadUsageRecords(for: today)
        return records.first { $0.bundleIdentifier == bundleId }?.appName ?? bundleId
    }
    
    private func checkDailyLimit() {
        let settings = storage.loadSettings()
        guard settings.reminderEnabled else { return }
        
        let limitInSeconds = TimeInterval(settings.dailyLimitMinutes * 60)
        if todayTotalDuration >= limitInSeconds && todayTotalDuration < limitInSeconds + 60 {
            sendReminder()
        }
    }
    
    private func sendReminder() {
        let notification = NSUserNotification()
        notification.title = "使用时长提醒"
        notification.informativeText = "今日屏幕使用时间已达到上限，请注意休息！"
        notification.soundName = NSUserNotificationDefaultSoundName
        NSUserNotificationCenter.default.deliver(notification)
    }
    
    func stopMonitoring() {
        timer?.invalidate()
        timer = nil
    }
    
    deinit {
        stopMonitoring()
    }
}
