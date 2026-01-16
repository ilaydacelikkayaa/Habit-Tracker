//
//  HabitStore.swift
//  Habit
//
//  Created by İlayda Çelikkaya on 14.01.2026.
//

import Foundation
final class HabitStore{ //final baska sınıftan miras alınamayacak
    //habitstore veri nereden gelecek
    private let keys="habits"
    func load()->[Habit]{
        guard let data=UserDefaults.standard.data(forKey: keys) else { //userdefaults depolama alanı
            
            return []
        }
        do{
            //Data'yı [Habit] dizisine decode et

            return try JSONDecoder().decode([Habit].self, from: data)
        }
        catch{
            print("Failed to decode habits:",error)
            return[]
        }
        
    }
    func save(_ habits: [Habit]) {
        // Habit dizisini Data'ya encode et

           do {
               let data = try JSONEncoder().encode(habits)
               UserDefaults.standard.set(data, forKey: keys)
           } catch {
               print(" Failed to encode habits:", error)
           }
       }

}
