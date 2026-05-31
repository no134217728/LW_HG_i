//
//  WeatherViewModel.swift
//  LW_HG_i
//
//  Created by 黃紋吸蜜 on 2026/5/31.
//

import Foundation
internal import Combine

enum ViewState {
    case initial
    case loading
    case success(Location)
    case error(String)
}

@MainActor
class WeatherViewModel: ObservableObject {
    @Published var searchText: String = ""
    @Published var state: ViewState = .initial
    
    private let token = "CWA-848EC86C-EBA4-419F-9CB6-360064988624"
    
    func fetchWeather() async {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !query.isEmpty else {
            state = .error("請輸入有效的城市名稱")
            return
        }
        
        state = .loading
        
        guard let encodedLocation = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "https://opendata.cwa.gov.tw/api/v1/rest/datastore/F-C0032-001?Authorization=\(token)&locationName=\(encodedLocation)") else {
            state = .error("URL 組合錯誤")
            return
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse, 200...299 ~= httpResponse.statusCode else {
                state = .error("伺服器回應錯誤")
                return
            }
            
            let decoder = JSONDecoder()
            let weatherResponse = try decoder.decode(WeatherResponse.self, from: data)
            
            if let firstLocation = weatherResponse.records.location.first {
                state = .success(firstLocation)
            } else {
                state = .error("找不到該城市的天氣資料，請檢查輸入是否正確。")
            }
            
        } catch {
            state = .error("資料獲取失敗或格式不正確：\(error.localizedDescription)")
        }
    }
}
