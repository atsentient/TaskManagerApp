//
//  TasksViewModel.swift
//  task
//
//  Created by Sasha Obraztsova on 07.10.2025.
//

import Foundation
import CoreData

@MainActor
class TasksViewModel: ObservableObject {
    
    @Published var isLoading = false
    @Published var errorMessage: String? = nil
    
    private let moc: NSManagedObjectContext
    
    init(moc: NSManagedObjectContext) {
        self.moc = moc
    }
    
    func fetchTodosIfNeeded() async {
        let fetchRequest: NSFetchRequest<CDTask> = CDTask.fetchRequest()
        fetchRequest.fetchLimit = 1
        if let count = try? moc.count(for: fetchRequest), count > 0 {
            return
        }
        
        await fetchTodos()
    }
    
    func fetchTodos() async {
        guard let url = URL(string: "https://dummyjson.com/todos") else { return }
        isLoading = true
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let response = try JSONDecoder().decode(TodoResponse.self, from: data)
            
            for item in response.todos {
                let task = CDTask(context: moc)
                task.id = Int64(item.id)
                task.todo = item.todo
                task.completed = item.completed
                task.userId = Int64(item.userId)
                task.createdAt = Date()
            }
            
            try moc.save()
            isLoading = false
        } catch {
            print("Ошибка загрузки: \(error)")
            errorMessage = error.localizedDescription
            isLoading = false
        }
    }
}

