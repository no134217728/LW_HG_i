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
            .padding(.bottom, 15)
            
            Divider()
            
            // 底部：顯示區塊 (四種狀態切換)
            // 註：將原本放在 switch 外層的 Spacer() 移入各個 case 內部，
            // 這樣在 .success 狀態時，ScrollView 才能完美伸展佔滿畫面。
            switch viewModel.state {
            case .initial:
                Spacer()
                Text("請在上方輸入城市名稱以查詢天氣\n(例如：宜蘭縣)")
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                Spacer()
                
            case .loading:
                Spacer()
                ProgressView("努力載入中...")
                Spacer()
                
            case .success(let location):
                // 成功狀態：因資料較多，使用自訂的 ScrollView 呈現所有區塊
                weatherDataView(location: location)
                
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
    
    // 核心優化：將所有資料依照五大類分為五個區塊，並顯示所有時段
    @ViewBuilder
    private func weatherDataView(location: Location) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                // 城市名稱標題
                Text(location.locationName)
                    .font(.title)
                    .bold()
                    .padding(.horizontal, 4)
                
                // 第一層 ForEach：走訪 5 大天氣要素種類 (elementName)
                ForEach(location.weatherElement, id: \.elementName) { element in
                    VStack(alignment: .leading, spacing: 10) {
                        
                        // 依照要求：直接在畫面上將該大類的字串（如 Wx, PoP...）呈現作為區塊標頭
                        Text(element.elementName)
                            .font(.subheadline)
                            .bold()
                            .foregroundColor(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Color.blue)
                            .cornerRadius(6)
                        
                        // 第二層 ForEach：完整呈現該大類別底下的所有時間段預報資料
                        VStack(spacing: 12) {
                            ForEach(element.time, id: \.startTime) { timeData in
                                HStack(alignment: .center) {
                                    // 顯示時間範圍
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("始：\(timeData.startTime)")
                                        Text("終：\(timeData.endTime)")
                                    }
                                    .font(.system(size: 11, weight: .regular, design: .monospaced))
                                    .foregroundColor(.secondary)
                                    
                                    Spacer()
                                    
                                    // 顯示預報內容與單位（若該欄位有單位則一併呈現）
                                    let unit = timeData.parameter.parameterUnit ?? ""
                                    Text("\(timeData.parameter.parameterName) \(unit)")
                                        .font(.body)
                                        .bold()
                                }
                                
                                // 時段之間加入微弱的分隔線（最後一筆不加）
                                if timeData.startTime != element.time.last?.startTime {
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
