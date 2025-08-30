import SwiftUI
import MapKit
import CoreLocation

struct MapViewContainer: View {
    @EnvironmentObject var location: Location
    @State private var selectedPlace: Location.TopLocation? = nil
    @State private var distanceToSelectedPlace: String = ""
    
    // Fetch top 5 tourist attractions based on the current location
    private func fetchTouristAttractions() {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = "Tourist Attraction"
        
        // Set the region based on the current location
        let coordinate = CLLocationCoordinate2D(latitude: location.currentLocation.latitude, longitude: location.currentLocation.longitude)
        request.region = MKCoordinateRegion(center: coordinate, latitudinalMeters: 10000, longitudinalMeters: 10000)
        
        let search = MKLocalSearch(request: request)
        search.start { response, error in
            if let error = error {
                print("Search error: \(error.localizedDescription)")
                return
            }
            
            guard let response = response else {
                print("No results found.")
                return
            }
            
            // Get the top 5 places
            let topPlaces = response.mapItems.prefix(5).map { mapItem in
                Location.TopLocation(
                    name: mapItem.name ?? "Unknown Place",
                    latitude: mapItem.placemark.coordinate.latitude,
                    longitude: mapItem.placemark.coordinate.longitude
                )
            }
            
            DispatchQueue.main.async {
                // Update the topLocations list
                location.topLocations = Array(topPlaces)
            }
        }
    }
    
    // Calculate distance between current location and selected place
    private func calculateDistance(to place: Location.TopLocation) {
        let currentLocation = CLLocation(latitude: location.currentLocation.latitude, longitude: location.currentLocation.longitude)
        let targetLocation = CLLocation(latitude: place.latitude, longitude: place.longitude)
        
        let distanceInMeters = currentLocation.distance(from: targetLocation)
        let distanceInKilometers = distanceInMeters / 1000  // Convert to kilometers
        distanceToSelectedPlace = String(format: "%.2f km", distanceInKilometers)
        
        // Show an alert with the calculated distance
        showDistanceAlert()
    }
    
    // Show an alert with the distance
    private func showDistanceAlert() {
        guard let place = selectedPlace else { return }
        let alert = UIAlertController(title: "Distance Information", message: "The distance from \(location.currentLocation.name) to \(place.name) is \(distanceToSelectedPlace).", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        
        // Present the alert
        if let rootViewController = UIApplication.shared.windows.first?.rootViewController {
            rootViewController.present(alert, animated: true, completion: nil)
        }
    }
    
    var body: some View {
        ZStack {
            Image("sky")
                .resizable()
                .scaledToFill()
                .edgesIgnoringSafeArea(.all)
            
            // List of attractions
            List(location.topLocations) { place in
                HStack {
                    Image(systemName: "mappin.and.ellipse.circle.fill")
                        .foregroundColor(.red)
                        .font(.title3)
                    
                    Text(place.name)
                        .font(.headline)
                        .foregroundColor(.black)
                }
                .onTapGesture {
                    selectedPlace = place
                    calculateDistance(to: place)
                } // When tapped, calculate the distance
                .listRowBackground(Color.clear)
                .padding(.horizontal, 20)
            }
            .scrollContentBackground(.hidden)
            .background(Color.clear)
            .frame(maxHeight: 250)
            .padding(.top, 350)
            
            VStack {
                Map {
                    ForEach(Array(location.topLocations)) { place in
                        Marker(place.name, coordinate: CLLocationCoordinate2D(latitude: place.latitude, longitude: place.longitude))
                    }
                }
                .frame(height: 350)
                .cornerRadius(15)
                .padding(.horizontal, 10)
                .shadow(radius: 5)
                
                // Title for the list of attractions
                Text("Top 5 Tourist Attractions in \(location.currentLocation.name)")
                    .padding(.horizontal, 30)
                    .padding(.vertical, 8)
                    .background(Color.gray.opacity(0.7))
                    .cornerRadius(10)
                    .bold()
            }
            .padding(.bottom, 245)
        }
        .onAppear {
            // Fetch tourist attractions when the view appears
            fetchTouristAttractions()
        }
        .onChange(of: location.currentLocation) { _ in
            // Call fetchTouristAttractions whenever the location changes
            fetchTouristAttractions()
        }
    }
}

#Preview {
    MapViewContainer().environmentObject(Location())
}
