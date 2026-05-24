import SwiftUI

struct CategoryEditorView: View {
    @StateObject private var viewModel = MainViewModel()
    @State private var newAppId: String = ""
    @State private var newAppCategory: AppCategory = .other
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("应用分类管理")
                .font(.title)
                .fontWeight(.bold)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("添加应用分类")
                    .font(.headline)
                
                HStack {
                    TextField("应用 Bundle ID", text: $newAppId)
                        .textFieldStyle(.roundedBorder)
                    
                    Picker("分类", selection: $newAppCategory) {
                        ForEach(AppCategory.allCases, id: \.self) { category in
                            Text(category.rawValue).tag(category)
                        }
                    }
                    .pickerStyle(.menu)
                    .frame(width: 100)
                    
                    Button("添加") {
                        addCategory()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding(.bottom, 8)
            
            List {
                ForEach(viewModel.getAllAppIds(), id: \.self) { bundleId in
                    HStack {
                        Text(bundleId)
                            .lineLimit(1)
                            .truncationMode(.middle)
                        
                        Spacer()
                        
                        Picker("", selection: Binding(
                            get: { viewModel.getCategory(for: bundleId) },
                            set: { viewModel.updateCategory(for: bundleId, category: $0) }
                        )) {
                            ForEach(AppCategory.allCases, id: \.self) { category in
                                Text(category.rawValue).tag(category)
                            }
                        }
                        .pickerStyle(.menu)
                        .frame(width: 100)
                    }
                }
            }
            .listStyle(.bordered)
            
            HStack {
                Spacer()
                Button("关闭") {
                    dismiss()
                }
                .buttonStyle(.bordered)
            }
        }
        .padding()
        .frame(width: 500, height: 400)
    }
    
    private func addCategory() {
        guard !newAppId.isEmpty else { return }
        viewModel.updateCategory(for: newAppId, category: newAppCategory)
        newAppId = ""
    }
}
