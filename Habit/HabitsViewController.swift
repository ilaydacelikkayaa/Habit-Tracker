//
//  HabitsViewController.swift
//  Habit
//
//  Created by İlayda Çelikkaya on 12.01.2026.
//

import Foundation
import UIKit
//view controller kullanıcı ne görecek
private enum Filter {
    case all
    case active
    case completed
}

final class HabitsViewController: UIViewController {
    private var selectedFilter: Filter = .all {
        didSet {
            tableView.reloadData()
        }
    }

    private let store = HabitStore()

    private var habits: [Habit] = [
        Habit(id:UUID(),title: "Read 20 pages", isCompleted: false,createdAt: Date()),
        Habit(id:UUID(),title: "Walk 5k steps", isCompleted: true,createdAt:Date())
    ]{
        didSet{
            //veriyi kaydet
            store.save(habits)
            //arayuzu guncelle
            updateEmptyState()
        }
    }
    
    private func filteredHabits() -> [Habit] {
            switch selectedFilter {
            case .all:
                return habits
            case .active:
                return habits.filter { !$0.isCompleted } // isCompleted false olanları getir
            case .completed:
                return habits.filter { $0.isCompleted }  // isCompleted true olanları getir
            }
        }
    private let filterControl: UISegmentedControl = {
        let control = UISegmentedControl(items: ["All", "Active", "Completed"])
        control.selectedSegmentIndex = 0
        control.translatesAutoresizingMaskIntoConstraints = false
        return control
    }()

    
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
        habits = store.load()
        tableView.reloadData()
        updateEmptyState()
        filterControl.addTarget(self, action: #selector(filterChanged), for: .valueChanged) //valuechanged artık tıklandıgında degil secilen parca degistiginde
        view.addSubview(filterControl)
    }
    
    @objc private func filterChanged(){
        switch filterControl.selectedSegmentIndex {
        case 1:
            selectedFilter = .active
        case 2:
            selectedFilter = .completed
        default:
            selectedFilter = .all
        }
    }
    private func configureTableView() {
        tableView.rowHeight = 56
        tableView.tableFooterView = UIView() // boş separatorları kaldırır
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)

        tableView.dataSource = self //veriye sorulacak soruları datasource a sorulur
        tableView.delegate = self //kullanıcı aksiyonlarını bildir
        tableView.register(HabitCell.self, forCellReuseIdentifier: HabitCell.reuseIdentifier)
    }
    
    
    private func layout() {
        view.addSubview(filterControl)
        view.addSubview(tableView)
        view.addSubview(emptyStateLabel)

        NSLayoutConstraint.activate([
            filterControl.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            filterControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            filterControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),

            tableView.topAnchor.constraint(equalTo: filterControl.bottomAnchor, constant: 8),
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
        filteredHabits().count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let habit = filteredHabits()[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: HabitCell.reuseIdentifier, for: indexPath) as! HabitCell

        cell.configure(with: habit)
        cell.accessoryType = .none

        let habitId = habit.id

        cell.onToggle = { [weak self] in
            guard let self else { return }
            guard let index = self.habits.firstIndex(where: { $0.id == habitId }) else { return }
            self.habits[index].isCompleted.toggle()
            self.store.save(self.habits)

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
        detailVC.onTitleUpdated = { [weak self] newTitle in
            guard let self else {return}
            guard let index=self.habits.firstIndex( where:{
                $0.id == selectedHabit.id
            }
                
            ) else {return}
            self.habits[index].title = newTitle
            let indexPath=IndexPath(row: index, section: 0)
            self.tableView.reloadRows(at:[indexPath], with: .automatic)
            self.store.save(self.habits)
            
        }
        navigationController?.pushViewController(detailVC, animated: true)
        tableView.deselectRow(at: indexPath, animated: true)
    }

    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration { //Satırı sağdan sola kaydırdığında
        let habit=habits[indexPath.row]
        let deleteAction = UIContextualAction(style:.destructive, title: "Delete"){
            [weak self] _,_,completion in
            guard let self else{return}
            self.habits.remove(at: indexPath.row)
            tableView.deleteRows(at: [indexPath], with: .automatic)
            self.store.save(self.habits)
            completion(true)
        }
        let editAction=UIContextualAction(
            style : .normal,
            title : "Edit"
        
        ) {
            [weak self] _,_,completion in
            guard let self else {return}
            
            self.presentEditAlert(for:habit)
            completion(true)
        }
        editAction.backgroundColor = .systemBlue
        return UISwipeActionsConfiguration(actions: [deleteAction,editAction])
        
        
    }
    
    private func presentEditAlert(for habit: Habit) {
        let alert = UIAlertController(
            title: "Edit Habit",
            message: nil,
            preferredStyle: .alert
        )

        alert.addTextField { textField in
            textField.text = habit.title
        }

        let saveAction = UIAlertAction(title: "Save", style: .default) { [weak self] _ in
            guard let self else { return }

            let newTitle = alert.textFields?.first?.text?
                .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

            guard !newTitle.isEmpty else { return }

            guard let index = self.habits.firstIndex(where: { $0.id == habit.id }) else {
                return
            }

            self.habits[index].title = newTitle

            let indexPath = IndexPath(row: index, section: 0)
            self.tableView.reloadRows(at: [indexPath], with: .automatic)

            self.store.save(self.habits)
        }

        alert.addAction(saveAction)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }

    
}
