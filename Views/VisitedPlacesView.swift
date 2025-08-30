//
//  VisitedPlacesView.swift
//  TouristUtilityApp
//
//  Created by Rusith Atapattu on 2024-12-30.
//

import SwiftUI

struct VisitedPlacesView: View {
    @EnvironmentObject var location: Location
    
    var body: some View {
        ZStack {
            Image("sky")
                .resizable()
                .scaledToFill()
                .edgesIgnoringSafeArea(.all)
            
            // Foreground Content
            VStack {
                Text("Weather Locations in Database")
                    .font(.title3)
                    .bold(true)
                    .foregroundColor(.black)
                
                List {
                    ForEach(location.locations) { locationData in
                        VStack(alignment: .leading) {
                            Text(locationData.name)
                                .font(.headline)
                                .foregroundColor(.black)
                            Text("Lat: \(locationData.latitude), Lon: \(locationData.longitude)")
                                .font(.subheadline)
                                .foregroundColor(.black)
                        }
                        .padding(.vertical, 5)
                        .listRowBackground(Color.clear)
                        
                    }
                    .onDelete(perform: deleteItems) // Add swipe-to-delete functionality
                }
                .listStyle(PlainListStyle()) // Remove default list background styling
                .background(Color.clear)
            }
            .padding(.top, 120)
            .padding(.horizontal)
        }
    }
    
    // Function to delete items
    private func deleteItems(at offsets: IndexSet) {
        offsets.forEach { index in
            let locationToDelete = location.locations[index]
            location.deleteLocation(locationToDelete)
        }
    }
}

#Preview {
    VisitedPlacesView().environmentObject(Location())
}
