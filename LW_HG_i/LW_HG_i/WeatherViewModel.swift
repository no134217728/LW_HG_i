//
//  WeatherViewModel.swift
//  LW_HG_i
//
//  Created by 黃紋吸蜜 on 2026/5/31.
//

import Foundation
internal import Combine

// 定義專屬給 View 使用的「展示模型 (UI Model)」
struct WeatherCategoryUIModel: Identifiable {
    let id = UUID()
    let title: String
    let forecasts: [ForecastUIModel]
}

struct ForecastUIModel: Identifiable {
    let id = UUID()
    let timeRangeText: String
    let valueText: String
    let isLast: Bool
}

enum ViewState {
    case initial
    case loading
    case success(locationName: String, categories: [WeatherCategoryUIModel])
    case error(String)
}

@MainActor
class WeatherViewModel: ObservableObject {
    @Published var searchText: String = ""
    @Published var state: ViewState = .initial
    
    private let token = "CWA-848EC86C-EBA4-419F-9CB6-360064988624"
    
    func fetchWeather() async {
        let query = searchText
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "台", with: "臺")
        
        guard !query.isEmpty else {
            state = .error("請輸入有效的城市名稱")
            return
        }
        
        state = .loading
        
        if query == "測試錯誤格式" {
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            await simulateInvalidFormatResponse()
            return
        }
        
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        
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
            
            // ----------------- 【優化：印出排版整齊的 Server 回應 (Pretty Print)】 -----------------
            if let jsonObject = try? JSONSerialization.jsonObject(with: data, options: []),
               let prettyData = try? JSONSerialization.data(withJSONObject: jsonObject, options: [.prettyPrinted]),
               let prettyString = String(data: prettyData, encoding: .utf8) {
                print("=== 🔽 Server Response 🔽 ===")
                print(prettyString)
                print("=== 🔼 Server Response 🔼 ===")
            } else if let rawString = String(data: data, encoding: .utf8) {
                // 如果解析 JSON 失敗，作為防呆機制，印出原始的字串
                print("=== 🔽 Server Response (Raw) 🔽 ===")
                print(rawString)
                print("=== 🔼 Server Response (Raw) 🔼 ===")
            }
            // ----------------------------------------------------------------------------------
            
            try await decodeAndSetState(from: data)
            
        } catch {
            state = .error("資料獲取失敗或格式不正確：\(error.localizedDescription)")
        }
    }
    
    private func decodeAndSetState(from data: Data) async throws {
            let decoder = JSONDecoder()
            let weatherResponse: WeatherResponse
            
            do {
                // 嘗試解析 JSON
                weatherResponse = try decoder.decode(WeatherResponse.self, from: data)
            } catch let error as DecodingError {
                // ----------------- 【新增：詳細印出 JSON 解析錯誤細節】 -----------------
                print("=== ❌ JSON Decoding Error ❌ ===")
                switch error {
                case .typeMismatch(let type, let context):
                    print("【型別不符】預期型別：\(type)")
                    print("【錯誤路徑】：\(context.codingPath.map { $0.stringValue }.joined(separator: " -> "))")
                    print("【除錯細節】：\(context.debugDescription)")
                case .valueNotFound(let type, let context):
                    print("【值未找到】預期型別：\(type)")
                    print("【錯誤路徑】：\(context.codingPath.map { $0.stringValue }.joined(separator: " -> "))")
                    print("【除錯細節】：\(context.debugDescription)")
                case .keyNotFound(let key, let context):
                    print("【缺少鍵值】缺少的 Key：\(key.stringValue)")
                    print("【錯誤路徑】：\(context.codingPath.map { $0.stringValue }.joined(separator: " -> "))")
                    print("【除錯細節】：\(context.debugDescription)")
                case .dataCorrupted(let context):
                    print("【資料損毀】")
                    print("【錯誤路徑】：\(context.codingPath.map { $0.stringValue }.joined(separator: " -> "))")
                    print("【除錯細節】：\(context.debugDescription)")
                @unknown default:
                    print("【未知錯誤】：\(error.localizedDescription)")
                }
                print("==================================")
                
                // 印完詳細日誌後，將錯誤重新拋出，讓外層去改變 UI 狀態為 .error
                throw error
                // -------------------------------------------------------------------
            }
            
            guard let firstLocation = weatherResponse.records.location.first else {
                state = .error("找不到該城市的天氣資料，請檢查輸入是否正確。")
                return
            }
            
            // 將資料轉換邏輯丟到背景執行緒 (Background Thread) 處理，不卡主執行緒
            let uiModels = await Task.detached {
                return firstLocation.weatherElement.map { element in
                    let forecasts = element.time.enumerated().map { index, timeData in
                        let unit = timeData.parameter.parameterUnit ?? ""
                        let valueText = "\(timeData.parameter.parameterName) \(unit)".trimmingCharacters(in: .whitespaces)
                        
                        return ForecastUIModel(
                            timeRangeText: "始：\(timeData.startTime)\n終：\(timeData.endTime)",
                            valueText: valueText,
                            isLast: index == element.time.count - 1
                        )
                    }
                    return WeatherCategoryUIModel(title: element.elementName, forecasts: forecasts)
                }
            }.value
            
            state = .success(locationName: firstLocation.locationName, categories: uiModels)
        }
    
    private func simulateInvalidFormatResponse() async {
        let invalidJsonString = """
        {
            "success": "true",
            "records": {
                "datasetDescription": "模擬格式錯誤的天氣預報",
                "location": [
                    {
                        "locationName": "格式錯誤測試縣",
                        "weatherElement": "這裡故意寫成字串，非原本預期的陣列，必會引發解析錯誤"
                    }
                ]
            }
        }
        """
        
        guard let data = invalidJsonString.data(using: .utf8) else {
            state = .error("Mock 資料轉換失敗")
            return
        }
        
        do {
            try await decodeAndSetState(from: data)
        } catch {
            state = .error("API 返回的數據格式不正確：\(error.localizedDescription)")
        }
    }
}
