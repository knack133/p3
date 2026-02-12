//
//  TaskCardCell.swift
//  ModernTasks
//
//  IT8108 Re-Assessment - Modern Card Design
//

import UIKit

protocol TaskCardCellDelegate: AnyObject {
    func taskCardCell(_ cell: TaskCardCell, didToggleCompletion task: Task)
}

class TaskCardCell: UICollectionViewCell {
    
    weak var delegate: TaskCardCellDelegate?
    private var task: Task?
    
    private let containerView = UIView()
    private let checkButton = UIButton(type: .custom)
    private let titleLabel = UILabel()
    private let categoryLabel = UILabel()
    private let dueDateLabel = UILabel()
    private let priorityIndicator = UIView()
    private let notesIndicator = UIImageView()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupViews() {
        // Container
        containerView.backgroundColor = .white
        containerView.layer.cornerRadius = 16
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOpacity = 0.08
        containerView.layer.shadowRadius = 8
        containerView.layer.shadowOffset = CGSize(width: 0, height: 2)
        containerView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(containerView)
        
        // Check button
        checkButton.setImage(UIImage(systemName: "circle"), for: .normal)
        checkButton.setImage(UIImage(systemName: "checkmark.circle.fill"), for: .selected)
        checkButton.tintColor = UIColor(red: 0.20, green: 0.40, blue: 1.0, alpha: 1.0)
        checkButton.translatesAutoresizingMaskIntoConstraints = false
        checkButton.addTarget(self, action: #selector(checkButtonTapped), for: .touchUpInside)
        containerView.addSubview(checkButton)
        
        // Priority indicator
        priorityIndicator.layer.cornerRadius = 3
        priorityIndicator.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(priorityIndicator)
        
        // Title
        titleLabel.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        titleLabel.textColor = .black
        titleLabel.numberOfLines = 2
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(titleLabel)
        
        // Category
        categoryLabel.font = UIFont.systemFont(ofSize: 13, weight: .medium)
        categoryLabel.textColor = UIColor.gray
        categoryLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(categoryLabel)
        
        // Due date
        dueDateLabel.font = UIFont.systemFont(ofSize: 13, weight: .medium)
        dueDateLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(dueDateLabel)
        
        // Notes indicator
        notesIndicator.image = UIImage(systemName: "doc.text")
        notesIndicator.tintColor = UIColor.lightGray
        notesIndicator.contentMode = .scaleAspectFit
        notesIndicator.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(notesIndicator)
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            
            checkButton.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            checkButton.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            checkButton.widthAnchor.constraint(equalToConstant: 32),
            checkButton.heightAnchor.constraint(equalToConstant: 32),
            
            priorityIndicator.leadingAnchor.constraint(equalTo: checkButton.trailingAnchor, constant: 12),
            priorityIndicator.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            priorityIndicator.widthAnchor.constraint(equalToConstant: 4),
            priorityIndicator.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -16),
            
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: priorityIndicator.trailingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: notesIndicator.leadingAnchor, constant: -8),
            
            categoryLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            categoryLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            
            dueDateLabel.topAnchor.constraint(equalTo: categoryLabel.bottomAnchor, constant: 8),
            dueDateLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            
            notesIndicator.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            notesIndicator.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            notesIndicator.widthAnchor.constraint(equalToConstant: 20),
            notesIndicator.heightAnchor.constraint(equalToConstant: 20)
        ])
    }
    
    func configure(with task: Task) {
        self.task = task
        
        titleLabel.text = task.title
        titleLabel.textColor = task.isCompleted ? UIColor.lightGray : .black
        if task.isCompleted {
            let attributedString = NSAttributedString(
                string: task.title,
                attributes: [.strikethroughStyle: NSUnderlineStyle.single.rawValue]
            )
            titleLabel.attributedText = attributedString
        }
        
        categoryLabel.text = task.category.rawValue
        checkButton.isSelected = task.isCompleted
        
        // Priority color
        let color = task.priority.color
        priorityIndicator.backgroundColor = UIColor(red: color.red, green: color.green, blue: color.blue, alpha: 1.0)
        
        // Due date
        if let dueDate = task.dueDate {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            formatter.timeStyle = .short
            dueDateLabel.text = "📅 \(formatter.string(from: dueDate))"
            
            if task.isOverdue {
                dueDateLabel.textColor = UIColor(red: 0.95, green: 0.20, blue: 0.25, alpha: 1.0)
            } else if task.isDueSoon {
                dueDateLabel.textColor = UIColor(red: 1.0, green: 0.60, blue: 0.0, alpha: 1.0)
            } else {
                dueDateLabel.textColor = UIColor.gray
            }
        } else {
            dueDateLabel.text = ""
        }
        
        // Notes indicator
        notesIndicator.isHidden = (task.notes == nil || task.notes?.isEmpty == true)
    }
    
    @objc private func checkButtonTapped() {
        guard let task = task else { return }
        
        UIView.animate(withDuration: 0.2) {
            self.checkButton.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
        } completion: { _ in
            UIView.animate(withDuration: 0.2) {
                self.checkButton.transform = .identity
            }
        }
        
        delegate?.taskCardCell(self, didToggleCompletion: task)
    }
}
