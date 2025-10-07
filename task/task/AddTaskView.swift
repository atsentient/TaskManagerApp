//
//  AddTaskView.swift
//  task
//
//  Created by Sasha Obraztsova on 06.10.2025.
//

import SwiftUI

struct AddTaskView: View {
    
    @Environment(\.managedObjectContext) private var moc
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var vm: AddTaskVM
    
    var body: some View {
        Form {
            Section(header: Text("Новая задача")) {
                TextField("Название задачи", text: $vm.todo)
                
                Toggle("Выполнено", isOn: $vm.completed)
                
                if let createdAt = vm.tasks.last?.createdAt { 
                                    Text("Создано: \(createdAt, formatter: dateFormatter)")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarItems(leading: Button("Назад") {
            // сохраняем и закрываем
            if !vm.todo.trimmingCharacters(in: .whitespaces).isEmpty {
                vm.saveTask()
            }
            dismiss()
        })
    }
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter
    }
}

