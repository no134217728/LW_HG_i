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
        VStack(spacing: 20) {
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
                
                // ----------------- 【一鍵 Mock 測試按鈕】 -----------------
                HStack {
                    Spacer()
                    Button(action: {
                        viewModel.searchText = "測試錯誤格式"
                        Task { await viewModel.fetchWeather() }
                    }) {
                        Label("模擬格式錯誤 (開發測試)", systemImage: "bug.fill")
                            .font(.footnote)
                    }
                    .buttonStyle(.bordered)
                    .tint(.orange)
                }
                // --------------------------------------------------------
            }
            .padding([.horizontal, .top])
            
            Divider()
            
            // 底部：顯示區塊 (四種狀態切換)
            Spacer()
            
            switch viewModel.state {
            case .initial:
                Text("請在上方輸入城市名稱以查詢天氣\n(例如：宜蘭縣)")
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                
            case .loading:
                ProgressView("努力載入中...")
                
            case .success(let location):
                weatherDataView(location: location)
                
            case .error(let errorMessage):
                VStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.largeTitle)
                        .foregroundColor(.red)
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .padding()
                }
            }
            
            Spacer()
        }
    }
    
    // 獨立出成功狀態的畫面組件，保持代碼整潔
    @ViewBuilder
    private func weatherDataView(location: Location) -> some View {
        VStack(spacing: 15) {
            Text(location.locationName)
                .font(.title)
                .bold()
            
            // 簡單展示第一筆天氣現象(Wx)與最低/高溫(MinT, MaxT)作為範例
            if let wxElement = location.weatherElement.first(where: { $0.elementName == "Wx" }),
               let firstWxTime = wxElement.time.first {
                Text("天氣狀況：\(firstWxTime.parameter.parameterName)")
            }
            
            if let minTElement = location.weatherElement.first(where: { $0.elementName == "MinT" }),
               let maxTElement = location.weatherElement.first(where: { $0.elementName == "MaxT" }),
               let firstMin = minTElement.time.first,
               let firstMax = maxTElement.time.first {
                Text("溫度：\(firstMin.parameter.parameterName)°C ~ \(firstMax.parameter.parameterName)°C")
            }
        }
        .padding()
        .background(Color.blue.opacity(0.1))
        .cornerRadius(12)
    }
}

#Preview {
    ContentView()
}
