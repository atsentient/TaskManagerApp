//
//  EditTaskView.swift
//  task
//
//  Created by Sasha Obraztsова on 06.10.2025.
//

import SwiftUI

struct EditTaskView: View {
    
    @Environment(\.managedObjectContext) private var moc
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var task: CDTask
    
    var body: some View {
        Form {
            Section(header: Text("Редактировать задачу")) {
                TextField("Название задачи", text: Binding(
                    get: { task.todo ?? "" },
                    set: { task.todo = $0 }
                ))
                
                Toggle("Выполнено", isOn: Binding(
                    get: { task.completed },
                    set: { task.completed = $0 }
                ))
                
                if let createdAt = task.createdAt {
                                   Text("Создано: \(createdAt, formatter: dateFormatter)")
                                       .font(.caption)
                                       .foregroundColor(.secondary)
                               }
            }
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarItems(leading: Button("Назад") {
            // сохраняем и закрываем
            do {
                try moc.save()
            } catch {
                print("Ошибка сохранения: \(error)")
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

