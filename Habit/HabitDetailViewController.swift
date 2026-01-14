//
//  HabitDetailViewController.swift
//  Habit
//
//  Created by İlayda Çelikkaya on 13.01.2026.
//

import Foundation
import UIKit
final class HabitDetailViewController:UIViewController{
    private let statusLabel:UILabel = {
        let label=UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
           label.font = .systemFont(ofSize: 18, weight: .semibold)
           return label
    }()
    
    private let createdAtLabel:UILabel = {
        let label=UILabel()
       label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 16, weight: .regular)
        label.textColor = .secondaryLabel
        return label
    }()
    private let habit:Habit //tipini belirledim
    init(habit: Habit) {
        self.habit = habit
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = habit.title
        view.addSubview(statusLabel)
        view.addSubview(createdAtLabel)
        createdAtLabel.text = "Created: " + formattedDate(habit.createdAt)
        statusLabel.text=habit.isCompleted ? "Completed":"Not Completed"
        NSLayoutConstraint.activate([
            statusLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            statusLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            statusLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),

            createdAtLabel.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 12),
            createdAtLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            createdAtLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
        ])

    }
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

}
