//
//  TaskDetailViewController.swift
//  ModernTasks
//
//  IT8108 Re-Assessment - Detail View
//

import UIKit
import UserNotifications

protocol TaskDetailDelegate: AnyObject {
    func taskDetailDidSave(_ task: Task)
    func taskDetailDidDelete(_ task: Task)
}

class TaskDetailViewController: UIViewController {
    
    weak var delegate: TaskDetailDelegate?
    var task: Task?
    
    // MARK: - UI Elements
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    
    private let titleTextField = UITextField()
    private let notesTextView = UITextView()
    private let categoryPicker = UIPickerView()
    private let prioritySegmentedControl = UISegmentedControl(items: ["🟢 Low", "🟡 Medium", "🟠 High", "🔴 Urgent"])
    private let dueDatePicker = UIDatePicker()
    private let reminderSwitch = UISwitch()
    private let categoryButton = UIButton(type: .system)
    
    private var selectedCategory: TaskCategory = .other
    private var hasChanges = false
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        populateData()
    }
    
    // MARK: - UI Setup
    func setupUI() {
        view.backgroundColor = UIColor(red: 0.95, green: 0.95, blue: 0.97, alpha: 1.0)
        
        title = task == nil ? "New Task" : "Edit Task"
        
        // Navigation buttons
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            title: "Cancel",
            style: .plain,
            target: self,
            action: #selector(cancelTapped)
        )
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Save",
            style: .done,
            target: self,
            action: #selector(saveTapped)
        )
        
        if task != nil {
            let deleteButton = UIBarButtonItem(
                image: UIImage(systemName: "trash"),
                style: .plain,
                target: self,
                action: #selector(deleteTapped)
            )
            deleteButton.tintColor = .systemRed
            navigationItem.rightBarButtonItems = [navigationItem.rightBarButtonItem!, deleteButton]
        }
        
        // Setup scroll view
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        setupFormFields()
        setupConstraints()
    }
    
    func setupFormFields() {
        // Title field
        titleTextField.placeholder = "Task title"
        titleTextField.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        titleTextField.borderStyle = .none
        titleTextField.backgroundColor = .white
        titleTextField.layer.cornerRadius = 12
        let titlePadding = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 50))
        titleTextField.leftView = titlePadding
        titleTextField.leftViewMode = .always
        titleTextField.translatesAutoresizingMaskIntoConstraints = false
        titleTextField.addTarget(self, action: #selector(textFieldChanged), for: .editingChanged)
        contentView.addSubview(titleTextField)
        
        // Priority selector
        let priorityLabel = createSectionLabel(text: "Priority")
        contentView.addSubview(priorityLabel)
        
        prioritySegmentedControl.selectedSegmentIndex = 1
        prioritySegmentedControl.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(prioritySegmentedControl)
        
        // Category selector
        let categoryLabel = createSectionLabel(text: "Category")
        contentView.addSubview(categoryLabel)
        
        categoryButton.setTitle(selectedCategory.rawValue, for: .normal)
        categoryButton.contentHorizontalAlignment = .left
        categoryButton.titleLabel?.font = UIFont.systemFont(ofSize: 16)
        categoryButton.backgroundColor = .white
        categoryButton.layer.cornerRadius = 12
        categoryButton.contentEdgeInsets = UIEdgeInsets(top: 14, left: 16, bottom: 14, right: 16)
        categoryButton.translatesAutoresizingMaskIntoConstraints = false
        categoryButton.addTarget(self, action: #selector(categoryButtonTapped), for: .touchUpInside)
        contentView.addSubview(categoryButton)
        
        // Due date
        let dueDateLabel = createSectionLabel(text: "Due Date")
        contentView.addSubview(dueDateLabel)
        
        dueDatePicker.datePickerMode = .dateAndTime
        dueDatePicker.preferredDatePickerStyle = .compact
        dueDatePicker.minimumDate = Date()
        dueDatePicker.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(dueDatePicker)
        
        // Reminder switch
        let reminderLabel = createSectionLabel(text: "Set Reminder")
        contentView.addSubview(reminderLabel)
        
        reminderSwitch.onTintColor = UIColor(red: 0.20, green: 0.40, blue: 1.0, alpha: 1.0)
        reminderSwitch.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(reminderSwitch)
        
        // Notes
        let notesLabel = createSectionLabel(text: "Notes")
        contentView.addSubview(notesLabel)
        
        notesTextView.font = UIFont.systemFont(ofSize: 16)
        notesTextView.backgroundColor = .white
        notesTextView.layer.cornerRadius = 12
        notesTextView.textContainerInset = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)
        notesTextView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(notesTextView)
        
        // Share button (Activity Controller)
        let shareButton = UIButton(type: .system)
        shareButton.setTitle("📤 Share Task", for: .normal)
        shareButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        shareButton.backgroundColor = .white
        shareButton.layer.cornerRadius = 12
        shareButton.translatesAutoresizingMaskIntoConstraints = false
        shareButton.addTarget(self, action: #selector(shareTapped), for: .touchUpInside)
        contentView.addSubview(shareButton)
        
        // Store labels for constraints
        categoryLabel.tag = 100
        priorityLabel.tag = 101
        dueDateLabel.tag = 102
        reminderLabel.tag = 103
        notesLabel.tag = 104
        shareButton.tag = 105
    }
    
    func createSectionLabel(text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        label.textColor = UIColor.darkGray
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }
    
    func setupConstraints() {
        let priorityLabel = contentView.viewWithTag(101)!
        let categoryLabel = contentView.viewWithTag(100)!
        let dueDateLabel = contentView.viewWithTag(102)!
        let reminderLabel = contentView.viewWithTag(103)!
        let notesLabel = contentView.viewWithTag(104)!
        let shareButton = contentView.viewWithTag(105)!
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            titleTextField.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            titleTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            titleTextField.heightAnchor.constraint(equalToConstant: 50),
            
            priorityLabel.topAnchor.constraint(equalTo: titleTextField.bottomAnchor, constant: 24),
            priorityLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            
            prioritySegmentedControl.topAnchor.constraint(equalTo: priorityLabel.bottomAnchor, constant: 8),
            prioritySegmentedControl.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            prioritySegmentedControl.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            categoryLabel.topAnchor.constraint(equalTo: prioritySegmentedControl.bottomAnchor, constant: 24),
            categoryLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            
            categoryButton.topAnchor.constraint(equalTo: categoryLabel.bottomAnchor, constant: 8),
            categoryButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            categoryButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            categoryButton.heightAnchor.constraint(equalToConstant: 50),
            
            dueDateLabel.topAnchor.constraint(equalTo: categoryButton.bottomAnchor, constant: 24),
            dueDateLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            
            dueDatePicker.topAnchor.constraint(equalTo: dueDateLabel.bottomAnchor, constant: 8),
            dueDatePicker.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            
            reminderLabel.topAnchor.constraint(equalTo: dueDatePicker.bottomAnchor, constant: 24),
            reminderLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            
            reminderSwitch.centerYAnchor.constraint(equalTo: reminderLabel.centerYAnchor),
            reminderSwitch.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            notesLabel.topAnchor.constraint(equalTo: reminderSwitch.bottomAnchor, constant: 24),
            notesLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            
            notesTextView.topAnchor.constraint(equalTo: notesLabel.bottomAnchor, constant: 8),
            notesTextView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            notesTextView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            notesTextView.heightAnchor.constraint(equalToConstant: 120),
            
            shareButton.topAnchor.constraint(equalTo: notesTextView.bottomAnchor, constant: 24),
            shareButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            shareButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            shareButton.heightAnchor.constraint(equalToConstant: 50),
            shareButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -40)
        ])
    }
    
    func populateData() {
        guard let task = task else { return }
        
        titleTextField.text = task.title
        notesTextView.text = task.notes
        selectedCategory = task.category
        categoryButton.setTitle(selectedCategory.rawValue, for: .normal)
        
        switch task.priority {
        case .low: prioritySegmentedControl.selectedSegmentIndex = 0
        case .medium: prioritySegmentedControl.selectedSegmentIndex = 1
        case .high: prioritySegmentedControl.selectedSegmentIndex = 2
        case .urgent: prioritySegmentedControl.selectedSegmentIndex = 3
        }
        
        if let dueDate = task.dueDate {
            dueDatePicker.date = dueDate
        }
        
        reminderSwitch.isOn = task.hasReminder
    }
    
    // MARK: - Actions
    @objc func textFieldChanged() {
        hasChanges = true
        updateSaveButtonState()
    }
    
    func updateSaveButtonState() {
        navigationItem.rightBarButtonItem?.isEnabled = !(titleTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true)
    }
    
    @objc func categoryButtonTapped() {
        let alert = UIAlertController(title: "Select Category", message: nil, preferredStyle: .actionSheet)
        
        for category in TaskCategory.allCases {
            alert.addAction(UIAlertAction(title: category.rawValue, style: .default) { [weak self] _ in
                self?.selectedCategory = category
                self?.categoryButton.setTitle(category.rawValue, for: .normal)
            })
        }
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }
    
    @objc func cancelTapped() {
        dismiss(animated: true)
    }
    
    @objc func saveTapped() {
        guard let title = titleTextField.text, !title.trimmingCharacters(in: .whitespaces).isEmpty else {
            return
        }
        
        let priority: PriorityLevel
        switch prioritySegmentedControl.selectedSegmentIndex {
        case 0: priority = .low
        case 1: priority = .medium
        case 2: priority = .high
        case 3: priority = .urgent
        default: priority = .medium
        }
        
        let updatedTask = Task(
            id: task?.id ?? UUID(),
            title: title,
            notes: notesTextView.text.isEmpty ? nil : notesTextView.text,
            isCompleted: task?.isCompleted ?? false,
            priority: priority,
            category: selectedCategory,
            dueDate: dueDatePicker.date,
            hasReminder: reminderSwitch.isOn,
            createdDate: task?.createdDate ?? Date()
        )
        
        if reminderSwitch.isOn {
            scheduleNotification(for: updatedTask)
        }
        
        delegate?.taskDetailDidSave(updatedTask)
        dismiss(animated: true)
    }
    
    @objc func deleteTapped() {
        let alert = UIAlertController(
            title: "Delete Task",
            message: "Are you sure you want to delete this task?",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
            guard let self = self, let task = self.task else { return }
            self.delegate?.taskDetailDidDelete(task)
            self.dismiss(animated: true)
        })
        
        present(alert, animated: true)
    }
    
    @objc func shareTapped() {
        guard let title = titleTextField.text, !title.isEmpty else { return }
        
        var shareText = "📋 Task: \(title)\n"
        shareText += "📂 Category: \(selectedCategory.rawValue)\n"
        
        if let notes = notesTextView.text, !notes.isEmpty {
            shareText += "📝 Notes: \(notes)\n"
        }
        
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        shareText += "📅 Due: \(formatter.string(from: dueDatePicker.date))"
        
        let activityVC = UIActivityViewController(activityItems: [shareText], applicationActivities: nil)
        activityVC.popoverPresentationController?.sourceView = view
        present(activityVC, animated: true)
    }
    
    func scheduleNotification(for task: Task) {
        let content = UNMutableNotificationContent()
        content.title = "Task Reminder"
        content.body = task.title
        content.sound = .default
        
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: task.dueDate ?? Date())
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        
        let request = UNNotificationRequest(identifier: task.id.uuidString, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error)")
            }
        }
    }
}
