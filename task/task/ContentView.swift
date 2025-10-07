//
//  ContentView.swift
//  task
//
//  Created by Sasha Obraztsova on 29.09.2025.
//

import SwiftUI
import CoreData

struct ContentView: View {
    
    @Environment(\.managedObjectContext) private var moc
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \CDTask.id, ascending: false)]
    ) private var tasks: FetchedResults<CDTask>

    @State private var selectedTask: CDTask? = nil
    @State private var showTaskActions = false
    @State private var navigateToEdit = false
    @State private var searchText: String = ""
    @StateObject private var viewModel: TasksViewModel
    
    init(moc: NSManagedObjectContext) {
        _viewModel = StateObject(wrappedValue: TasksViewModel(moc: moc))
    }

    var body: some View {
        NavigationView {
            ZStack(alignment: .bottomTrailing) {

                VStack(spacing: 0) {
                    
                    // MARK: - поиск
                    TextField("Поиск задач...", text: $searchText)
                        .textFieldStyle(.roundedBorder)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)

                    // MARK: - список задач
                    List {
                        ForEach(filteredTasks, id: \.self) { task in
                            HStack(alignment: .top, spacing: 12) {
                                Button {
                                    task.completed.toggle()
                                    try? moc.save()
                                } label: {
                                    Image(systemName: task.completed ? "checkmark.circle.fill" : "circle")
                                        .foregroundColor(task.completed ? .yellow : .gray)
                                        .font(.title2)
                                }
                                .padding(.top, 4)

                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Задача №\(task.id)")
                                        .font(.headline)

                                    Text(task.todo ?? "")
                                        .strikethrough(task.completed, color: .gray)
                                        .font(.body)

                                    if let createdAt = task.createdAt {
                                        Text("Создано: \(createdAt, formatter: dateFormatter)")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                }
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    selectedTask = task
                                    showTaskActions = true
                                }

                                Spacer()
                            }
                            .padding(.vertical, 8)
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.visible)
                            .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
                        }
                    }
                    .listStyle(.plain)
                    
                    // MARK: - скрытый navlink для редактирования
                    NavigationLink(
                        destination: Group {
                            if let task = selectedTask {
                                EditTaskView(task: task)
                            }
                        },
                        isActive: $navigateToEdit
                    ) {
                        EmptyView()
                    }
                }
                .background(Color(UIColor.systemBackground))
                .navigationTitle("Задачи")

                // MARK: - Футер
                HStack {
                    Spacer()
                    Text("Всего задач: \(tasks.count)")
                        .font(.caption)
                        .foregroundColor(.white)
                    Spacer()
                }
                .frame(height: 60)
                .frame(maxWidth: .infinity)
                .background(Color.gray)
                .edgesIgnoringSafeArea(.bottom)
                .overlay(
                    NavigationLink(
                        destination: AddTaskView(vm: AddTaskVM(moc: moc))
                    ) {
                        Image(systemName: "plus.circle.fill")
                            .resizable()
                            .frame(width: 50, height: 50)
                            .foregroundColor(.blue)
                    }
                    .padding(.trailing, 16),
                    alignment: .trailing
                )
            }
            .confirmationDialog(
                "Выберите действие",
                isPresented: $showTaskActions,
                titleVisibility: .visible
            ) {
                Button("Поделиться") {
                    if let task = selectedTask { shareTask(task) }
                    selectedTask = nil
                }
                Button("Редактировать") {
                    navigateToEdit = true
                }
                Button("Удалить", role: .destructive) {
                    if let task = selectedTask {
                        moc.delete(task)
                        try? moc.save()
                        selectedTask = nil
                    }
                }
                Button("Отмена", role: .cancel) {
                    selectedTask = nil
                }
            }
            .onChange(of: navigateToEdit) { newValue in
                if !newValue {
                    selectedTask = nil
                }
            }
        }
        .task {
            await viewModel.fetchTodosIfNeeded()
        }
    }
    
    private var filteredTasks: [CDTask] {
        if searchText.isEmpty {
            return Array(tasks)
        } else {
            return tasks.filter { ($0.todo ?? "").localizedCaseInsensitiveContains(searchText) }
        }
    }

    private func shareTask(_ task: CDTask) {
        guard let text = task.todo else { return }
        let activityVC = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            scene.windows.first?.rootViewController?.present(activityVC, animated: true)
        }
    }

    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter
    }
}


