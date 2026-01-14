//
//  HabitCell.swift
//  Habit
//
//  Created by İlayda Çelikkaya on 13.01.2026.
//

import Foundation
import UIKit
final class HabitCell:UITableViewCell{

    static let reuseIdentifier="HabitCell"
    var onToggle: (() -> Void)?


    private let titleLabel=UILabel()
    private let toggleButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    override init(style:UITableViewCell.CellStyle,reuseIdentifier:String?){
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    private func setupUI(){
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(titleLabel)
        contentView.addSubview(toggleButton)
        toggleButton.addTarget(self, action: #selector(didTapToggle), for: .touchUpInside)
        NSLayoutConstraint.activate([
               titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
               titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),

               toggleButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
               toggleButton.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
               toggleButton.widthAnchor.constraint(equalToConstant: 44),
               toggleButton.heightAnchor.constraint(equalToConstant: 44),

               titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: toggleButton.leadingAnchor, constant: -12)
           ])
        selectionStyle = .default//gri olmasını sağlar uitableda sectigin satırın

        
    }
    @objc private func didTapToggle(){
        onToggle?()

    }

    func configure(with habit:Habit){
        titleLabel.text=habit.title
        let imageName=habit.isCompleted ? "checkmark.circle.fill" : "circle"
        toggleButton.setImage(UIImage(systemName: imageName), for: .normal)
        accessibilityLabel = habit.title


    }
    override func prepareForReuse() {
        super.prepareForReuse()
        titleLabel.text=nil
        onToggle=nil
        toggleButton.setImage(nil, for: .normal)
    }
}

