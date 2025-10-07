//
//  AddTaskViewModel.swift
//  task
//
//  Created by Sasha Obraztsova on 06.10.2025.
//

import Foundation
import CoreData

class AddTaskVM: ObservableObject {
    
    private let moc: NSManagedObjectContext
    
    init(moc: NSManagedObjectContext) {
        self.moc = moc
        fetchTasks()
    }
    
    @Published var completed: Bool = false
    @Published var todo: String = ""
    @Published var userId: Int64 = 0
    
    @Published var tasks: [CDTask] = []
    
    func saveTask() {
        let newTask = CDTask(context: moc)
        newTask.id = (tasks.map { $0.id }.max() ?? 0) + 1
        newTask.completed = completed
        newTask.todo = todo
        newTask.userId = userId
        newTask.createdAt = Date()
        
        saveContext()
        fetchTasks()
        
        todo = ""
        completed = false
        userId = 0
    }
    func removeTask(at index: Int) {
        guard tasks.indices.contains(index) else { return }
        moc.delete(tasks[index])
        saveContext()
        fetchTasks()
    }
    
    func fetchTasks() {
        let request: NSFetchRequest<CDTask> = CDTask.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \CDTask.id, ascending: true)]
        
        do {
            tasks = try moc.fetch(request)
        } catch {
            print("Failed to fetch tasks: \(error)")
        }
    }
    
    private func saveContext() {
        do {
            try moc.save()
        } catch {
            print("Error occurred while saving: \(error)")
        }
    }
}


