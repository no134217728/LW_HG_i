//
//  WeatherModel.swift
//  LW_HG_i
//
//  Created by 黃紋吸蜜 on 2026/5/31.
//

import Foundation

// MARK: - WeatherResponse
struct WeatherResponse: Codable {
    let success: String
    let records: Records
}

// MARK: - Records
struct Records: Codable {
    let datasetDescription: String
    let location: [Location]
}

// MARK: - Location
struct Location: Codable {
    let locationName: String
    let weatherElement: [WeatherElement]
}

// MARK: - WeatherElement
struct WeatherElement: Codable {
    let elementName: String
    let time: [WeatherTime]
}

// MARK: - WeatherTime
struct WeatherTime: Codable {
    let startTime: String
    let endTime: String
    let parameter: Parameter
}

// MARK: - Parameter
struct Parameter: Codable {
    let parameterName: String
    let parameterValue: String?
    let parameterUnit: String?
}
