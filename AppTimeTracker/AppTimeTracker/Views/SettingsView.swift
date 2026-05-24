import SwiftUI

struct SettingsView: View {
    @State private var dailyLimitMinutes: Int
    @State private var reminderEnabled: Bool
    @State private var launchAtLogin: Bool
    
    private let storage = DataStorageService.shared
    @Environment(\.dismiss) private var dismiss
    
    init() {
        let settings = DataStorageService.shared.loadSettings()
        _dailyLimitMinutes = State(initialValue: settings.dailyLimitMinutes)
        _reminderEnabled = State(initialValue: settings.reminderEnabled)
        _launchAtLogin = State(initialValue: settings.launchAtLogin)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("设置")
                .font(.title)
                .fontWeight(.bold)
            
            Form {
                Section("健康使用提醒") {
                    Toggle("启用使用时长提醒", isOn: $reminderEnabled)
                    
                    HStack {
                        Text("每日使用上限:")
                        Stepper(value: $dailyLimitMinutes, in: 30...720, step: 30) {
                            Text("\(dailyLimitMinutes / 60)小时\(dailyLimitMinutes % 60)分钟")
                        }
                    }
                }
                
                Section("通用") {
                    Toggle("开机自动启动", isOn: $launchAtLogin)
                }
            }
            .formStyle(.grouped)
            
            HStack {
                Spacer()
                Button("保存") {
                    saveSettings()
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .frame(width: 400, height: 350)
    }
    
    private func saveSettings() {
        let settings = AppSettings(
            dailyLimitMinutes: dailyLimitMinutes,
            reminderEnabled: reminderEnabled,
            launchAtLogin: launchAtLogin
        )
        storage.saveSettings(settings)
    }
}
