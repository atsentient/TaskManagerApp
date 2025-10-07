//
//  APImodel.swift
//  task
//
//  Created by Sasha Obraztsova on 05.10.2025.
//

import Foundation

struct TodoResponse: Codable {
    let todos: [TodoItem]
}

struct TodoItem: Codable, Identifiable {
    let id: Int
    let todo: String
    let completed: Bool
    let userId: Int
}

