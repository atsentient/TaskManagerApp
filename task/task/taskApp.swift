//
//  taskApp.swift
//  task
//
//  Created by Sasha Obraztsova on 29.09.2025.
//

import SwiftUI

@main
struct taskApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView(moc: persistenceController.container.viewContext)
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}




