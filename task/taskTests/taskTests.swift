//
//  taskTests.swift
//  taskTests
//
//  Created by Sasha Obraztsova on 07.10.2025.
//

import XCTest
import CoreData
@testable import task

final class TaskTests: XCTestCase {

    var persistenceController: PersistenceController!
    var moc: NSManagedObjectContext!

    override func setUpWithError() throws {
        persistenceController = PersistenceController(inMemory: true)
        moc = persistenceController.container.viewContext
    }

    override func tearDownWithError() throws {
        moc = nil
        persistenceController = nil
    }

    func testAddTaskVM_addTask_incrementsTaskCount() throws {
        let vm = AddTaskVM(moc: moc)
        vm.todo = "Новая задача"
        vm.completed = false
        vm.userId = 1

        vm.saveTask()

        XCTAssertEqual(vm.tasks.count, 1)
        XCTAssertEqual(vm.tasks.first?.todo, "Новая задача")
        XCTAssertFalse(vm.tasks.first!.completed)
    }

    func testAddTaskVM_removeTask_decrementsTaskCount() throws {
        let vm = AddTaskVM(moc: moc)
        vm.todo = "Задача для удаления"
        vm.saveTask()

        XCTAssertEqual(vm.tasks.count, 1)

        vm.removeTask(at: 0)
        XCTAssertEqual(vm.tasks.count, 0)
    }

    func testAddTaskVM_saveTask_resetsFields() throws {
        let vm = AddTaskVM(moc: moc)
        vm.todo = "Test"
        vm.completed = true
        vm.userId = 5

        vm.saveTask()

        XCTAssertEqual(vm.todo, "")
        XCTAssertEqual(vm.completed, false)
        XCTAssertEqual(vm.userId, 0)
    }

    func testTasksViewModel_fetchTodos_createsTasks() async throws {
        let vm = await TasksViewModel(moc: moc)
        
        let fetch: NSFetchRequest<CDTask> = CDTask.fetchRequest()
        let existing = try moc.fetch(fetch)
        for task in existing {
            moc.delete(task)
        }
        try moc.save()

        await vm.fetchTodos()
        
        let savedTasks = try moc.fetch(fetch)
        XCTAssertTrue(savedTasks.count > 0)
        XCTAssertNotNil(savedTasks.first?.todo)
    }
    
    func testFilteringTasks() throws {
        let task1 = CDTask(context: moc)
        task1.id = 1
        task1.todo = "Купить хлеб"
        task1.completed = false

        let task2 = CDTask(context: moc)
        task2.id = 2
        task2.todo = "Помыть машину"
        task2.completed = true

        try moc.save()

        let filtered = [task1, task2].filter { ($0.todo ?? "").localizedCaseInsensitiveContains("хлеб") }
        XCTAssertEqual(filtered.count, 1)
        XCTAssertEqual(filtered.first?.todo, "Купить хлеб")
    }
}
