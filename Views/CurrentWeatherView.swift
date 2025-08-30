
import SwiftUI

struct CurrentWeatherView: View {
    @EnvironmentObject var location: Location
    
    // State variables to hold the fetched weather data
    @State private var date: String? = nil
    @State private var time: String? = nil
    @State private var weatherDescription: String? = nil
    @State private var feelsLike: String? = nil
    @State private var highTemp: String? = nil
    @State private var lowTemp: String? = nil
    @State private var windspeed: String? = nil
    @State private var humidity: String? = nil
    @State private var pressure: String? = nil
    @State private var so2: String? = nil
    @State private var no2: String? = nil
    @State private var voc: String? = nil
    @State private var pm: String? = nil
    @State private var icon: String? = nil
    
    // Fetch weather data function
    private func fetchWeatherData() async {
        let apiKey = "29d3ef6a3170328ff260ae1001c8ec72"
        let urlString = "https://api.openweathermap.org/data/3.0/onecall?lat=\(location.currentLocation.latitude)&lon=\(location.currentLocation.longitude)&appid=\(apiKey)"
        print("Request URL: \(urlString)")
        
        guard let url = URL(string: urlString) else {
            print("Invalid URL: \(urlString)")
            return
        }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            guard let jsonObject = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] else {
                print("Failed to parse JSON or data is nil.")
                return
            }
            
            if let currentWeather = jsonObject["current"] as? [String: Any] {
                if let weatherArray = currentWeather["weather"] as? [[String: Any]] {
                    self.weatherDescription = weatherArray.first?["description"] as? String
                    self.icon = weatherArray.first?["icon"] as? String
                }
                if let feelsLikeKelvin = currentWeather["feels_like"] as? Double {
                    let feelsLikeCelsius = feelsLikeKelvin - 273.15
                    self.feelsLike = String(format: "%.1f", feelsLikeCelsius) + "°C"
                } else {
                    self.feelsLike = "N/A"
                }
                self.highTemp = "\(currentWeather["temp_max"] as? Double ?? 0)°C"
                self.lowTemp = "\(currentWeather["temp_min"] as? Double ?? 0)°C"
                self.windspeed = "\(currentWeather["wind_speed"] as? Double ?? 0) m/s"
                self.humidity = "\(currentWeather["humidity"] as? Int ?? 0)%"
                self.pressure = "\(currentWeather["pressure"] as? Int ?? 0) hPa"
                
                let dateFormatter = DateFormatter()
                dateFormatter.dateStyle = .long
                dateFormatter.timeStyle = .medium
                self.date = dateFormatter.string(from: Date())
                self.time = dateFormatter.string(from: Date())
            }
            
        } catch {
            print("Error fetching weather data: \(error)")
        }
    }
    
    private func fetchAirData() async {
        print("function called")
        let apiKey = "29d3ef6a3170328ff260ae1001c8ec72"
        let urlString = "https://api.openweathermap.org/data/2.5/air_pollution?lat=\(location.currentLocation.latitude)&lon=\(location.currentLocation.longitude)&appid=\(apiKey)"
        print("Request URL: \(urlString)")
        
        guard let url = URL(string: urlString) else {
            print("Invalid URL: \(urlString)")
            return
        }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            guard let jsonObject = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] else {
                print("Failed to parse JSON or data is nil.")
                return
            }
            
            if let list = jsonObject["list"] as? [[String: Any]], let firstItem = list.first, let components = firstItem["components"] as? [String: Any] {
                self.so2 = "\(components["so2"] as? Double ?? 0.0)"
                self.no2 = "\(components["no2"] as? Double ?? 0.0)"
                self.voc = "\(components["voc"] as? Double ?? 0.0)"
                self.pm = "\(components["pm2_5"] as? Double ?? 0.0)"
            }
            
        } catch {
            print("Error fetching air data: \(error)")
        }
    }
    
    var body: some View {
        ZStack {
            Image("sky")
                .resizable()
                .scaledToFill()
                .edgesIgnoringSafeArea(.all)
            
            ScrollView {
                VStack(spacing: 16) {
                    Text("\(location.currentLocation.name)")
                        .font(.title)
                        .bold()
                    
                    if let date = date, let time = time {
                        Text("\(date) ")
                            .font(.title2)
                    }
                    
                    Spacer().frame(height: 10)
                    
                    if let feelsLike = feelsLike, let weatherDescription = weatherDescription {
                        HStack {
                            AsyncImage(url: URL(string: "https://openweathermap.org/img/wn/"+String(icon ?? "")+"@2x.png")) { phase in
                                switch phase {
                                case .empty:
                                    ProgressView() // Show a loading spinner while the image is loading
                                case .success(let image):
                                    image
                                case .failure:
                                    Image(systemName: "thermometer.sun.fill") // Placeholder icon in case of failure
                                @unknown default:
                                    EmptyView()
                                }
                            }
                            .frame(width: 50, height: 50)
                            Spacer()
                            VStack {
                                Text("\(weatherDescription)").bold()
                                Text("Feels Like: \(feelsLike)")
                            }
                        }.padding(.horizontal, 50)
                    }
                    
                    if let highTemp = highTemp, let lowTemp = lowTemp {
                        HStack {
                            Image(systemName: "thermometer.sun.fill").font(.system(size: 35))
                            Spacer()
                            Text("H: \(highTemp)           L: \(lowTemp)")
                        }.padding(.horizontal, 50)
                    }
                    
                    if let windspeed = windspeed {
                        HStack {
                            Image(systemName: "wind")
                                .font(.system(size: 35))
                            Spacer()
                            Text("Wind Speed: \(windspeed)")
                        }.padding(.horizontal, 50)
                    }
                    
                    if let humidity = humidity {
                        HStack {
                            Image(systemName: "humidity")
                                .font(.system(size: 35))
                            Spacer()
                            Text("Humidity: \(humidity)")
                        }.padding(.horizontal, 50)
                    }
                    
                    if let pressure = pressure {
                        HStack {
                            Image(systemName: "gauge")
                                .font(.system(size: 35))
                            Spacer()
                            Text("Pressure: \(pressure)")
                        }.padding(.horizontal, 50)
                    }
                    
                    Text("Current Air Quality in \(location.currentLocation.name)")
                        .padding(.horizontal, 50)
                        .cornerRadius(5)
                        .bold()
                        .frame(width: 360, height: 30).background(Color.gray.opacity(0.5))
                        .cornerRadius(5)
                    
                    HStack {
                        if let so2 = so2 {
                            VStack {
                                Image("so2")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 75, height: 75)
                                Text("\(so2)").bold()
                            }
                        }
                        
                        if let no2 = no2 {
                            VStack {
                                Image("no")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 75, height: 75)
                                Text("\(no2)").bold()
                            }
                            
                        }
                        
                        if let voc = voc {
                            VStack {
                                Image("voc")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 75, height: 75)
                                Text("\(voc)").bold()
                            }
                            
                        }
                        
                        if let pm = pm {
                            VStack {
                                Image("pm")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 75, height: 75)
                                Text("\(pm)").bold()
                            }
                        }
                    }.frame(width: 360, height: 130)
                        .background(Color.blue.opacity(0.3))
                        .cornerRadius(5)
                }
                .padding()
            }
            .onAppear {
                Task {
                    await fetchWeatherData()
                    await fetchAirData()
                }
            }
            .onChange(of: location.currentLocation) { _ in
                Task {
                    await fetchWeatherData()
                    await fetchAirData()
                }
            }.padding(.top, 120)
        }
    }
}

#Preview {
    CurrentWeatherView()
        .environmentObject(Location())
}
