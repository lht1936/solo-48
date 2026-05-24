import SwiftUI

struct MenuBarView: View {
    @ObservedObject private var monitor = AppMonitorService.shared
    @State private var showingMainWindow = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("今日使用时长")
                    .font(.headline)
                Text(monitor.todayTotalDuration.formattedHourMinute())
                    .font(.title)
                    .fontWeight(.bold)
            }
            
            Divider()
            
            VStack(alignment: .leading, spacing: 4) {
                Text("当前应用")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Text(monitor.currentApp?.localizedName ?? "无")
                    .fontWeight(.medium)
            }
            
            Divider()
            
            Button("打开统计面板") {
                openMainWindow()
            }
            .buttonStyle(.borderedProminent)
            .frame(maxWidth: .infinity)
            
            Button("退出应用") {
                NSApplication.shared.terminate(nil)
            }
            .buttonStyle(.bordered)
            .frame(maxWidth: .infinity)
        }
        .padding()
        .frame(width: 250)
    }
    
    private func openMainWindow() {
        if let appDelegate = NSApp.delegate as? AppDelegate {
            appDelegate.showMainWindow()
        }
    }
}
