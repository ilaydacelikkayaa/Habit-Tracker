//
//  HabitsViewController.swift
//  Habit
//
//  Created by İlayda Çelikkaya on 12.01.2026.
//

import Foundation
import UIKit
final class HabitsViewController: UIViewController {
    private var habits: [Habit] = [
        Habit(id:UUID(),title: "Read 20 pages", isCompleted: false,createdAt: Date()),
        Habit(id:UUID(),title: "Walk 5k steps", isCompleted: true,createdAt:Date())
    ]
    private let tableView: UITableView = { //kaç satır bu satırın hucresi nedir
        let tv = UITableView()
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()
    private let emptyStateLabel:UILabel={
        let label=UILabel()
        label.translatesAutoresizingMaskIntoConstraints=false
        label.textAlignment = .center
        label.numberOfLines=0 //alta gecmesine izin verdim yazının
        label.textColor = .secondaryLabel
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.text = "No habits yet.\nTap + to add one."
        return label

        
    }()
    private func refreshUI(){
        tableView.reloadData()
        updateEmptyState()
    }
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Habits"
        configureTableView()
        layout()
        configureNavBar()
        updateEmptyState()
        
    }
    
    private func configureTableView() {
        tableView.rowHeight = 56
        tableView.tableFooterView = UIView() // boş separatorları kaldırır
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)

        tableView.dataSource = self //veriye sorulacak soruları datasource a sorulur
        tableView.delegate = self //kullanıcı aksiyonlarını bildir
        tableView.register(HabitCell.self, forCellReuseIdentifier: HabitCell.reuseIdentifier)
    }
    
    private func layout(){
        view.addSubview(tableView)
        view.addSubview(emptyStateLabel)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            emptyStateLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
               emptyStateLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
               emptyStateLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
               emptyStateLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24)
           ])
    
    }
    private func updateEmptyState(){
        let isEmpty=habits.isEmpty
        emptyStateLabel.isHidden = !isEmpty
        tableView.isHidden=isEmpty
        
    }
    private func configureNavBar() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(didTapAdd)
        )
    }
    
    @objc private func didTapAdd() {
        let alert = UIAlertController(title: "New Habit", message: "Enter a title", preferredStyle: .alert)
        alert.addTextField { textField in
            textField.placeholder = "e.g. Drink water"
        }
        
        let addAction = UIAlertAction(title: "Add", style: .default) { [weak self] _ in
            guard let self else { return }
            
            let title = alert.textFields?.first?.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            guard !title.isEmpty else { return }
            
            let newHabit = Habit(id: UUID(), title: title, isCompleted: false, createdAt: Date())
            self.habits.insert(newHabit, at: 0) //verinin beynine ekle

            let newIndexPath = IndexPath(row: 0, section: 0)
            self.tableView.insertRows(at: [newIndexPath], with: .automatic) // arayüz tabloya çiz
            self.updateEmptyState()
            self.refreshUI()


        }
        
        
        alert.addAction(addAction)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }
}
extension HabitsViewController: UITableViewDataSource { //protokol
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        habits.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let habit = habits[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: HabitCell.reuseIdentifier, for: indexPath) as! HabitCell

        cell.configure(with: habit)
        cell.accessoryType = .none

        let habitId = habit.id

        cell.onToggle = { [weak self] in
            guard let self else { return }
            guard let index = self.habits.firstIndex(where: { $0.id == habitId }) else { return }
            self.habits[index].isCompleted.toggle()
            let updatedIndexPath = IndexPath(row: index, section: 0)

            self.tableView.reloadRows(at: [updatedIndexPath], with: .automatic)
        }

        return cell
    }
}

extension HabitsViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let selectedHabit = habits[indexPath.row]
        let detailVC = HabitDetailViewController(habit: selectedHabit)
        navigationController?.pushViewController(detailVC, animated: true)
        tableView.deselectRow(at: indexPath, animated: true)
    }


    
    func tableView(_ tableView: UITableView,
                   commit editingStyle: UITableViewCell.EditingStyle,
                   forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            habits.remove(at: indexPath.row)
            tableView.deleteRows(at: [indexPath], with: .automatic)
            self.updateEmptyState()
            self.refreshUI()

        }
    }
}
