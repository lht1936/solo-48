import SwiftUI

struct MainView: View {
    @StateObject private var viewModel = MainViewModel()
    @State private var showSettings = false
    @State private var showCategoryEditor = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            headerView
            
            HStack(spacing: 16) {
                periodSelectorView
                
                Spacer()
                
                Button(action: { showCategoryEditor = true }) {
                    Image(systemName: "tag")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
                .help("管理应用分类")
                
                Button(action: { showSettings = true }) {
                    Image(systemName: "gear")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
                .help("设置")
            }
            
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    todaySummaryCard
                    chartView
                    topAppsList
                    categoryBreakdownView
                }
                .padding(.vertical, 8)
            }
        }
        .padding()
        .frame(width: 600, height: 700)
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .sheet(isPresented: $showCategoryEditor) {
            CategoryEditorView()
        }
    }
    
    private var headerView: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("应用使用追踪")
                .font(.title)
                .fontWeight(.bold)
            
            HStack {
                Text("当前应用: ")
                    .foregroundColor(.secondary)
                Text(viewModel.currentAppName)
                    .fontWeight(.medium)
            }
            .font(.subheadline)
        }
    }
    
    private var periodSelectorView: some View {
        HStack(spacing: 8) {
            Button(action: { viewModel.previousPeriod() }) {
                Image(systemName: "chevron.left")
            }
            .buttonStyle(.plain)
            
            Picker("", selection: $viewModel.selectedPeriod) {
                Text("日").tag(DataAggregationService.AggregationPeriod.day)
                Text("周").tag(DataAggregationService.AggregationPeriod.week)
                Text("月").tag(DataAggregationService.AggregationPeriod.month)
            }
            .pickerStyle(.segmented)
            .frame(width: 150)
            
            Button(action: { viewModel.nextPeriod() }) {
                Image(systemName: "chevron.right")
            }
            .buttonStyle(.plain)
            
            Text(viewModel.periodTitle())
                .font(.subheadline)
                .foregroundColor(.secondary)
                .padding(.leading, 8)
        }
    }
    
    private var todaySummaryCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("今日概览")
                .font(.headline)
            
            HStack(spacing: 24) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("总使用时长")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text(viewModel.todayTotalDuration.formattedHourMinute())
                        .font(.title)
                        .fontWeight(.bold)
                }
                
                Divider()
                    .frame(height: 50)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("使用应用数")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text("\(viewModel.dailySummary.appUsages.count)")
                        .font(.title)
                        .fontWeight(.bold)
                }
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
    
    private var chartView: some View {
        VStack(alignment: .leading, spacing: 8) {
            if viewModel.selectedPeriod == .day {
                StackedBarChartView(summaries: Array(repeating: viewModel.dailySummary, count: 1))
            } else if viewModel.selectedPeriod == .week {
                StackedBarChartView(summaries: viewModel.weeklySummaries)
            } else {
                StackedBarChartView(summaries: viewModel.monthlySummaries)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
    
    private var topAppsList: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("最常使用应用")
                .font(.headline)
            
            if viewModel.topApps.isEmpty {
                Text("暂无数据")
                    .foregroundColor(.secondary)
                    .padding()
            } else {
                VStack(spacing: 8) {
                    ForEach(viewModel.topApps, id: \.name) { app in
                        HStack {
                            Text(app.name)
                                .lineLimit(1)
                            
                            Spacer()
                            
                            Text(app.duration.formattedHourMinute())
                                .foregroundColor(.secondary)
                        }
                        .padding(.horizontal, 4)
                    }
                }
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
    
    private var categoryBreakdownView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("分类统计")
                .font(.headline)
            
            let breakdown = viewModel.categoryBreakdown
            if breakdown.isEmpty {
                Text("暂无数据")
                    .foregroundColor(.secondary)
                    .padding()
            } else {
                VStack(spacing: 8) {
                    ForEach(AppCategory.allCases, id: \.self) { category in
                        if let duration = breakdown[category], duration > 0 {
                            HStack {
                                Circle()
                                    .fill(categoryColor(category))
                                    .frame(width: 10, height: 10)
                                
                                Text(category.rawValue)
                                
                                Spacer()
                                
                                Text(duration.formattedHourMinute())
                                    .foregroundColor(.secondary)
                            }
                            .padding(.horizontal, 4)
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
    
    private func categoryColor(_ category: AppCategory) -> Color {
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
