//
//  WeatherServices.swift
//  TouristUtilityApp
//
//  Created by Rusith Atapattu on 2024-12-30.
//

import Foundation
import SwiftUICore

class WeatherService {
    
    private let apiKey = Key
    private let session = URLSession(configuration: .default)
    @EnvironmentObject var location: Location
    
    func fetchWeatherData() async throws -> [String: Any]? {
        
        let lat = location.currentLocation.latitude
        let lon = location.currentLocation.longitude
        
        // Construct the URL with the coordinates and API key
        let urlString = "https://api.openweathermap.org/data/3.0/onecall?lat=\(lat)&lon=\(lon)&appid=\(apiKey)"
        
        // Ensure the URL is valid
        guard let url = URL(string: urlString) else {
            print("Invalid URL: \(urlString)")
            throw NSError(domain: "Invalid URL", code: 0, userInfo: nil)
        }
        
        do {
            // Fetch the data using URLSession with async/await
            let (data, _) = try await session.data(from: url)
            
            // Check for valid data
            guard let jsonObject = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] else {
                print("Failed to parse JSON or data is nil.")
                return nil
            }
            
            // Return the JSON object
            return jsonObject
            
        } catch {
            print("Error fetching data: \(error)")
            throw error
        }
    }
    
}
