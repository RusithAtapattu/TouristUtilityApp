//
//  TouristUtilityAppApp.swift
//  TouristUtilityApp
//
//  Created by Rusith Atapattu on 2024-12-29.
//

import SwiftUI

@main
struct TouristUtilityAppApp: App {
   
    @StateObject var location = Location()
    var body: some Scene {
        WindowGroup {
            ContentView().environmentObject(location)
        }
    }
}
