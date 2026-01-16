//
//  Habit.swift
//  Habit
//
//  Created by İlayda Çelikkaya on 12.01.2026.
//

import Foundation
//uygulamamda hangi veri gezecek
struct Habit:Codable{ //jsona cevirdim saklamak icin
    let id:UUID
    var title: String
    var isCompleted: Bool
    let createdAt: Date //bu alışkanlığı ne zaman eklemiştim
    
    
}
