//
//  ContentView.swift
//  TouristUtilityApp
//
//  Created by Rusith Atapattu on 2024-12-30.
//

import SwiftUI

struct ContentView: View {
    @State private var searchText: String = ""
    @EnvironmentObject var location: Location
    @State private var isLoading: Bool = true
    @State private var errorMessage: String?
    @State private var locationCoordinates: (latitude: Double, longitude: Double)?
    @State private var showAlert_location_exists = false
    @State private var showAlert_new_location_to_database = false
    @State private var showAlert_invalid_location = false
    
    // setting up the appearance of the tab bar
    private func setupTabBar() {
        let appearance = UITabBarAppearance()
        appearance.backgroundColor = UIColor.white
        appearance.stackedLayoutAppearance.normal.iconColor = .black
        appearance.stackedLayoutAppearance.selected.iconColor = .systemBlue
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
    init(){
        setupTabBar()
    }
    
    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Image("BG")
                    .resizable()
                    .scaledToFill()
                    .frame(height: 70)
                    .edgesIgnoringSafeArea(.top)
                
                HStack {
                    TextField("Enter a location...", text: $searchText)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .padding(.horizontal)
                    
                    // search button functionality
                    Button(action: {
                        if location.doesLocationExist(locationName: searchText) {
                            showAlert_location_exists = true
                        } else {
                            location.getCoordinates(for: searchText) { coordinate, error in
                                if error != nil {
                                    showAlert_invalid_location = true
                                } else if let coordinate = coordinate {
                                    locationCoordinates = (coordinate.latitude, coordinate.longitude)
                                    showAlert_new_location_to_database = true
                                }
                            }
                        }
                    }) {
                        Image(systemName: "magnifyingglass")
                            .padding(12)
                            .background(Color.blue.opacity(0.7))
                            .foregroundColor(.white)
                            .clipShape(Circle())
                    }
                    .padding(.trailing)
                }
                .cornerRadius(10)
                .padding(.horizontal)
            }
            
            // Main Content
            TabView {
                CurrentWeatherView()
                    .tabItem {
                        Label("Now", systemImage: "sun.max.fill")
                    }
                ForecastWeatherView()
                    .tabItem {
                        Label("5-Day Weather", systemImage: "calendar")
                    }
                MapViewContainer()
                    .tabItem {
                        Label("Place Map", systemImage: "map")
                    }
                VisitedPlacesView()
                    .tabItem {
                        Label("Stored Places", systemImage: "globe")
                    }
            }
        }
        .alert("Location Exists", isPresented: $showAlert_location_exists) {
            Button("OK") {
            }
        } message: {
            Text("The location \(searchText) exists in the saved list.")
        }
        .alert("Location Will Be Added", isPresented: $showAlert_new_location_to_database) {
            Button("OK") {
                if let coordinates = locationCoordinates {
                    location.addNewLocation(name: searchText, latitude: coordinates.latitude, longitude: coordinates.longitude)
                } else {
                    showAlert_invalid_location = true
                }
            }
        } message: {
            Text("The location \(searchText) will be added to the database.")
        }
        .alert("Invalid Location", isPresented: $showAlert_invalid_location) {
            Button("OK") {
            }
        } message: {
            Text("The location \(searchText) is invalid or could not be found.")
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(Location())
}

