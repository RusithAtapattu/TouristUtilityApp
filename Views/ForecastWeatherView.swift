//
//  ForecastWeatherView.swift
//  TouristUtilityApp
//
//  Created by Rusith Atapattu on 2024-12-30.
//

import SwiftUI
import Charts

struct ForecastWeatherView: View {
    
    @EnvironmentObject var location: Location
    
    // Hourly temporature
    struct HourlyData: Identifiable, Codable {
        var id = UUID()
        var dateTime: String = ""
        var temperature: String = ""
        var description: String = ""
        var icon: String = ""
    }
    
    // Hourly humidity
    struct HourlyHumidityData: Identifiable, Codable {
        var id = UUID()
        var dateTime: String = ""
        var humidity: String = ""
    }
    
    // Hourly pressure
    struct HourlyPresureData: Identifiable, Codable {
        var id = UUID()
        var dateTime: String = ""
        var pressure: String = ""
    }
    
    // Hourly wind speed
    struct HourlyWindSpeedData: Identifiable, Codable {
        var id = UUID()
        var dateTime: String = ""
        var wind_speed: String = ""
    }
    
    struct DailyData: Identifiable, Codable {
        var id = UUID()
        var dateTime: String = ""
        var description: String = ""
        var day: String = ""
        var night: String = ""
        var icon: String = ""
    }
    
    // State variables to store fetched hourly weather data for next 24 hours
    @State private var hourlyTemperatures: [HourlyData] = []
    @State private var hourlyHumidities: [HourlyHumidityData] = []
    @State private var hourlyPressures: [HourlyPresureData] = []
    @State private var hourlyWindSpeed: [HourlyWindSpeedData] = []
    
    // State variable to store daily temperature for next 7 days
    @State private var dailyTemperatures: [DailyData] = []
    
    // Fetch the weather data for hourly and daily forecasts
    private func fetchWeatherData() async {
        let urlString =  "https://api.openweathermap.org/data/3.0/onecall?lat=\(location.currentLocation.latitude)&lon=\(location.currentLocation.longitude)&appid=29d3ef6a3170328ff260ae1001c8ec72"
        guard let url = URL(string: urlString) else {
            print("Invalid URL: \(urlString)")
            return
        }
        
        do {
            // Fetch the data using URLSession with async/await
            let (data, _) = try await URLSession.shared.data(from: url)
            
            // Parse the JSON response
            guard let jsonObject = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] else {
                print("Failed to parse JSON.")
                return
            }
            
            if let hourly = jsonObject["hourly"] as? [[String: Any]] {
                
                var hourlyDataList: [HourlyData] = []
                var hourlyHumiditiesList: [HourlyHumidityData] = []
                var hourlyPressuresList: [HourlyPresureData] = []
                var hourlyWindSpeedList: [HourlyWindSpeedData] = []
                
                for data in hourly {
                    // Add hourly temporature data component to hourlyDataList
                    var hourlyData = HourlyData()
                    
                    if let dt = data["dt"] as? Double {
                        let date = Date(timeIntervalSince1970: dt)
                        let formatter = DateFormatter()
                        formatter.dateFormat = "hh:mm a"
                        hourlyData.dateTime = formatter.string(from: date)
                    }
                    
                    if let temp = data["temp"] as? Double {
                        let temp = temp - 273.15
                        hourlyData.temperature = String(format: "%.0f", temp)
                    }
                    
                    if let weatherArray = data["weather"] as? [[String: Any]],
                       let firstWeather = weatherArray.first,
                       let description = firstWeather["description"] as? String,
                       let icon = firstWeather["icon"] as? String {
                        
                        hourlyData.description = description
                        hourlyData.icon = icon
                    }
                    
                    hourlyDataList.append(hourlyData)
                    
                    // add hourly humidity data component to hourlyHumidities list
                    var hourlyHumidityData = HourlyHumidityData()
                    
                    if let humidity = data["humidity"] as? Double {
                        hourlyHumidityData.humidity = String(humidity)
                    }
                    
                    if let dt = data["dt"] as? Double {
                        let date = Date(timeIntervalSince1970: dt)
                        let formatter = DateFormatter()
                        formatter.dateFormat = "hh:mm a"
                        hourlyHumidityData.dateTime = formatter.string(from: date)
                    }
                    
                    hourlyHumiditiesList.append(hourlyHumidityData)
                    
                    // add hourlyPressureData components to hourlyPressuresList
                    var hourlyPressureData = HourlyPresureData()
                    
                    if let pressure = data["pressure"] as? Double {
                        hourlyPressureData.pressure = String(pressure)
                    }
                    
                    if let dt = data["dt"] as? Double {
                        let date = Date(timeIntervalSince1970: dt)
                        let formatter = DateFormatter()
                        formatter.dateFormat = "hh:mm a"
                        hourlyPressureData.dateTime = formatter.string(from: date)
                    }
                    
                    hourlyPressuresList.append(hourlyPressureData)
                    
                    // add hourly wind speed data to list
                    var hourlyWindSpeedData = HourlyWindSpeedData()
                    
                    if let wind_speed = data["wind_speed"] as? Double {
                        hourlyWindSpeedData.wind_speed = String(wind_speed)
                    }
                    
                    if let dt = data["dt"] as? Double {
                        let date = Date(timeIntervalSince1970: dt)
                        let formatter = DateFormatter()
                        formatter.dateFormat = "hh:mm a"
                        hourlyWindSpeedData.dateTime = formatter.string(from: date)
                    }
                    
                    hourlyWindSpeedList.append(hourlyWindSpeedData)
                    
                }
                
                self.hourlyTemperatures = hourlyDataList
                self.hourlyHumidities = hourlyHumiditiesList
                self.hourlyPressures = hourlyPressuresList
                self.hourlyWindSpeed = hourlyWindSpeedList
                
            } else {
                print("Hourly data not found in response.")
            }
            
            // Daily weather data (for the next 7 days)
            if let daily = jsonObject["daily"] as? [[String: Any]] {
                print("Daily data found: \(daily)")
                
                var dailyDataList: [DailyData] = []
                
                for data in daily {
                    var dailyData = DailyData()
                    
                    if let dt = data["dt"] as? Double {
                        let date = Date(timeIntervalSince1970: dt)
                        let formatter = DateFormatter()
                        formatter.dateFormat = "EEEE" // Day name
                        dailyData.dateTime = formatter.string(from: date)
                    }
                    
                    if let temp = data["temp"] as? [String: Any] {
                        if let dayTemp = temp["day"] as? Double {
                            dailyData.day = String(format: "%.0f", dayTemp - 273.15) // convert kelvin to cencius
                        }
                        if let nightTemp = temp["night"] as? Double {
                            dailyData.night = String(format: "%.0f", nightTemp - 273.15)
                        }
                    }
                    
                    if let weatherArray = data["weather"] as? [[String: Any]],
                       let firstWeather = weatherArray.first,
                       let description = firstWeather["description"] as? String,
                       let icon = firstWeather["icon"] as? String {
                        
                        dailyData.description = description
                        dailyData.icon = icon
                    }
                    
                    dailyDataList.append(dailyData)
                }
                
                self.dailyTemperatures = dailyDataList
                
            } else {
                print("Daily data not found in response.")
            }
            
        } catch {
            print("Error fetching weather data: \(error)")
        }
    }
    
    var body: some View {
        ZStack {
            Image("sky")
                .resizable()
                .scaledToFill()
                .edgesIgnoringSafeArea(.all)
            
            VStack {
                Text("Hourly Forecast Weather for \(location.currentLocation.name)").bold()
                // Upper part: Horizontally scrollable hourly temperature
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(hourlyTemperatures) { temp in
                            VStack {
                                Text("\(temp.temperature)°C")
                                    .font(.title2)
                                    .bold()
                                Text(temp.dateTime)
                                    .font(.caption)
                                AsyncImage(url: URL(string: "https://openweathermap.org/img/wn/"+String(temp.icon)+"@2x.png")) { phase in
                                    switch phase {
                                    case .empty:
                                        ProgressView()
                                    case .success(let image):
                                        image
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 40, height: 40)
                                    case .failure:
                                        Image(systemName: "thermometer.sun.fill")
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 50, height: 50)
                                    @unknown default:
                                        EmptyView()
                                    }
                                }
                                Text(temp.description)
                                    .font(.caption2)
                                    .foregroundColor(.black)
                            }
                            .padding()
                            .frame(width: 140, height: 150)
                            .background(Color.blue.opacity(0.2))
                            .cornerRadius(8)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.black.opacity(0.6), lineWidth: 1)
                            )
                        }
                    }
                    .padding()
                }
                
                // Lower part: Vertically scrollable daily temperatures
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 10) {
                        ForEach(dailyTemperatures) { temp in
                            HStack {
                                AsyncImage(url: URL(string: "https://openweathermap.org/img/wn/"+String(temp.icon)+"@2x.png")) { phase in
                                    switch phase {
                                    case .empty:
                                        ProgressView()
                                    case .success(let image):
                                        image
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 40, height: 40)
                                    case .failure:
                                        Image(systemName: "thermometer.sun.fill")
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 50, height: 50)
                                    @unknown default:
                                        EmptyView()
                                    }
                                }
                                
                                Spacer().frame(width: 20)
                                
                                VStack(alignment: .leading) {
                                    Text(temp.dateTime)
                                        .font(.title3)
                                        .bold()
                                    Text(temp.description)
                                        .font(.caption)
                                        .foregroundColor(.black)
                                }
                                Spacer()
                                VStack {
                                    Text("Day: \(temp.day)°C")
                                    Text("Night: \(temp.night)°C")
                                }
                                .font(.body)
                            }
                            .padding()
                            .background(Color.blue.opacity(0.2))
                            .cornerRadius(8)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.black.opacity(0.6), lineWidth: 1)
                            )
                        }
                        
                        VStack{
                            // Temperature chart for next 24 hours.
                            VStack{
                                Text("Temperature Variation in \(location.currentLocation.name)")
                                Chart {
                                    ForEach(hourlyTemperatures.prefix(24)) { temp in
                                        let time = temp.dateTime
                                        let temperature = Double(temp.temperature) ?? 0.0
                                        LineMark(
                                            x: .value("Time", time),
                                            y: .value("Temperature", temperature)
                                        )
                                    }
                                }
                                .chartXAxis(.hidden)
                            }.padding()
                                .background(Color.blue.opacity(0.2))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Color.black.opacity(0.6), lineWidth: 1)
                                )
                            
                            // Humidity chart for next 24 hours.
                            VStack{
                                Text("Humidity Variation in \(location.currentLocation.name)")
                                Chart {
                                    ForEach(hourlyHumidities.prefix(24)) { temp in
                                        let time = temp.dateTime
                                        let humidity = Double(temp.humidity) ?? 0.0
                                        LineMark(
                                            x: .value("Time", time),
                                            y: .value("Humidity", humidity)
                                        )
                                    }
                                }
                                .chartXAxis(.hidden)
                            }.padding()
                                .background(Color.blue.opacity(0.2))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Color.black.opacity(0.6), lineWidth: 1)
                                )
                            
                            // Pressure chart for next 24 hours.
                            VStack {
                                Text("Pressure Variation in \(location.currentLocation.name)")
                                Chart {
                                    ForEach(hourlyPressures.prefix(24)) { temp in
                                        let time = temp.dateTime
                                        let pressure = Double(temp.pressure) ?? 0.0
                                        LineMark(
                                            x: .value("Time", time),
                                            y: .value("Pressure", pressure)
                                        )
                                    }
                                }
                                .chartXAxis(.hidden)
                                
                            }
                            .padding()
                            .background(Color.blue.opacity(0.2))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.black.opacity(0.6), lineWidth: 1)
                            )
                            
                            // Wind Speed chart for next 24 hours.
                            VStack {
                                Text("Wind Speed Variation in \(location.currentLocation.name)")
                                Chart {
                                    ForEach(hourlyWindSpeed.prefix(24)) { temp in
                                        let time = temp.dateTime
                                        let wind_speed = Double(temp.wind_speed) ?? 0.0
                                        LineMark(
                                            x: .value("Time", time),
                                            y: .value("Pressure", wind_speed)
                                        )
                                    }
                                }
                                .chartXAxis(.hidden)
                                
                            }
                            .padding()
                            .background(Color.blue.opacity(0.2))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.black.opacity(0.6), lineWidth: 1)
                            )
                        }
                        
                    }
                    .padding()
                }
            }
            .onAppear {
                // Fetch the weather data when the view appears
                Task {
                    await fetchWeatherData()
                }
            }
            .padding(.top, 120)
            .padding(.horizontal, 10)
            .padding(.bottom, 120)
            .onChange(of: location.currentLocation) { _ in
                Task {
                    await fetchWeatherData()
                }
            }
            
        }
    }
}

#Preview {
    ForecastWeatherView()
        .environmentObject(Location())
}
