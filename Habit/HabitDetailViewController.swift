//
//  HabitDetailViewController.swift
//  Habit
//
//  Created by İlayda Çelikkaya on 13.01.2026.
//

import Foundation
import UIKit
final class HabitDetailViewController:UIViewController{
    var onTitleUpdated: ((String) -> Void)?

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
        navigationItem.rightBarButtonItem=UIBarButtonItem(
            title: "Edit Habit", style: .plain, target: self, action: #selector(didTapEdit))
    

    }
    @objc private func didTapEdit(){
        let alert=UIAlertController(title: "Edit Habit", message: "Update title", preferredStyle: .alert)
        alert.addTextField{ textField in
            textField.text=self.habit.title //suanda mevcut alısknalıgın ici neyse onu ver
        }
        let saveAction=UIAlertAction(title: "Save", style: .default){ [weak self] _ in //weak self hafızada selfi güclü tutmasın
            guard let self else{return} // weak dendiği için self optional Bellek yönetimi için güvenlik kapısı
            let newTitle=alert.textFields?.first?.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            guard !newTitle.isEmpty else { return }
            self.onTitleUpdated?(newTitle)
            self.navigationController?.popViewController(animated: true)
            
        }
        alert.addAction(saveAction) // Kaydet butonunu pencereye ekle
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel)) // Vazgeç butonunu ekle
        present(alert, animated: true) // bu hazırladığın pencereyi ekranda göster
 
    }
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

}
