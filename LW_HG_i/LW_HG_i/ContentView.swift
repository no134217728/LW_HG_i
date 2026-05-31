//
//  ContentView.swift
//  LW_HG_i
//
//  Created by 黃紋吸蜜 on 2026/5/31.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = WeatherViewModel()
    
    var body: some View {
        VStack(spacing: 0) {
            // 頂部：搜尋與測試區塊
            VStack(spacing: 10) {
                HStack {
                    TextField("請輸入城市名稱", text: $viewModel.searchText)
                        .textFieldStyle(.roundedBorder)
                        .submitLabel(.search)
                        .onSubmit {
                            Task { await viewModel.fetchWeather() }
                        }
                    
                    Button("確認") {
                        Task { await viewModel.fetchWeather() }
                    }
                    .buttonStyle(.borderedProminent)
                }
                
                // ----------------- 【開發者快捷/測試工具列】 -----------------
                HStack(spacing: 10) {
                    Spacer()
                    
                    // 新增：一鍵查詢成功情境的快捷按鈕
                    Button(action: {
                        viewModel.searchText = "臺北市"
                        Task { await viewModel.fetchWeather() }
                    }) {
                        Label("一鍵查臺北", systemImage: "mappin.and.ellipse")
                            .font(.footnote)
                    }
                    .buttonStyle(.bordered)
                    .tint(.green)
                    
                    // 原有的模擬錯誤按鈕
                    Button(action: {
                        viewModel.searchText = "測試錯誤格式"
                        Task { await viewModel.fetchWeather() }
                    }) {
                        Label("模擬格式錯誤", systemImage: "bug.fill")
                            .font(.footnote)
                    }
                    .buttonStyle(.bordered)
                    .tint(.orange)
                }
                // --------------------------------------------------------
            }
            .padding([.horizontal, .top])
            .padding(.bottom, 15)
            
            Divider()
            
            // 底部：顯示區塊 (四種狀態切換)
            switch viewModel.state {
            case .initial:
                Spacer()
                Text("請在上方輸入城市名稱以查詢天氣\n(例如：宜蘭縣)")
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                Spacer()
                
            case .loading:
                Spacer()
                ProgressView("載入中...")
                Spacer()
                
            case .success(let locationName, let categories): weatherDataView(locationName: locationName, categories: categories)
                
            case .error(let errorMessage):
                Spacer()
                VStack(spacing: 15) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.largeTitle)
                        .foregroundColor(.red)
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                Spacer()
            }
        }
    }
    
    // 核心優化：View 現在變得極度「笨」，只負責把 ViewModel 準備好的 UI Model 畫出來
    @ViewBuilder
    private func weatherDataView(locationName: String, categories: [WeatherCategoryUIModel]) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                // 城市名稱標題
                Text(locationName)
                    .font(.title)
                    .bold()
                    .padding(.horizontal, 4)
                
                // 第一層直接使用準備好的 Category Model
                ForEach(categories) { category in
                    VStack(alignment: .leading, spacing: 10) {
                        
                        Text(category.title)
                            .font(.subheadline)
                            .bold()
                            .foregroundColor(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Color.blue)
                            .cornerRadius(6)
                        
                        VStack(spacing: 12) {
                            // 第二層直接使用準備好的 Forecast Model
                            ForEach(category.forecasts) { forecast in
                                HStack(alignment: .center) {
                                    Text(forecast.timeRangeText)
                                        .font(.system(size: 11, weight: .regular, design: .monospaced))
                                        .foregroundColor(.secondary)
                                    
                                    Spacer()
                                    
                                    Text(forecast.valueText)
                                        .font(.body)
                                        .bold()
                                }
                                
                                // 直接吃 VM 給的布林值判斷是否顯示 Divider，View 不做邏輯運算
                                if !forecast.isLast {
                                    Divider()
                                }
                            }
                        }
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(12)
                    }
                    .padding(.horizontal, 4)
                }
            }
            .padding()
        }
    }
}

#Preview {
    ContentView()
}

