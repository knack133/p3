//
//  TasksViewController.swift
//  ModernTasks
//
//  IT8108 Re-Assessment - Unique Card-Based Design
//

import UIKit

class TasksViewController: UIViewController {
    
    // MARK: - Properties
    var tasks: [Task] = []
    var filteredTasks: [Task] = []
    var selectedCategory: TaskCategory?
    var searchText: String = ""
    
    private var collectionView: UICollectionView!
    private var segmentedControl: UISegmentedControl!
    private var searchBar: UISearchBar!
    private var addButton: UIButton!
    private var emptyStateView: UIView!
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadTasks()
        updateFilteredTasks()
        scheduleNotificationsIfNeeded()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        collectionView.reloadData()
    }
    
    // MARK: - UI Setup
    func setupUI() {
        title = "My Tasks"
        view.backgroundColor = UIColor(red: 0.95, green: 0.95, blue: 0.97, alpha: 1.0)
        
        setupNavigationBar()
        setupSearchBar()
        setupSegmentedControl()
        setupCollectionView()
        setupAddButton()
        setupEmptyState()
    }
    
    func setupNavigationBar() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .white
        appearance.titleTextAttributes = [
            .foregroundColor: UIColor.black,
            .font: UIFont.systemFont(ofSize: 24, weight: .bold)
        ]
        
        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
        
        // Add filter button
        let filterButton = UIBarButtonItem(
            image: UIImage(systemName: "line.3.horizontal.decrease.circle"),
            style: .plain,
            target: self,
            action: #selector(showFilterOptions)
        )
        filterButton.tintColor = UIColor(red: 0.20, green: 0.40, blue: 1.0, alpha: 1.0)
        navigationItem.rightBarButtonItem = filterButton
    }
    
    func setupSearchBar() {
        searchBar = UISearchBar()
        searchBar.placeholder = "Search tasks..."
        searchBar.delegate = self
        searchBar.searchBarStyle = .minimal
        searchBar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(searchBar)
    }
    
    func setupSegmentedControl() {
        let items = ["All", "Active", "Completed"]
        segmentedControl = UISegmentedControl(items: items)
        segmentedControl.selectedSegmentIndex = 0
        segmentedControl.addTarget(self, action: #selector(segmentChanged), for: .valueChanged)
        segmentedControl.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(segmentedControl)
    }
    
    func setupCollectionView() {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 16
        layout.minimumInteritemSpacing = 16
        layout.sectionInset = UIEdgeInsets(top: 16, left: 16, bottom: 100, right: 16)
        
        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(TaskCardCell.self, forCellWithReuseIdentifier: "TaskCard")
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(collectionView)
    }
    
    func setupAddButton() {
        addButton = UIButton(type: .custom)
        addButton.backgroundColor = UIColor(red: 0.20, green: 0.40, blue: 1.0, alpha: 1.0)
        addButton.setTitle("+ Add Task", for: .normal)
        addButton.setTitleColor(.white, for: .normal)
        addButton.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        addButton.layer.cornerRadius = 28
        addButton.layer.shadowColor = UIColor.black.cgColor
        addButton.layer.shadowOpacity = 0.3
        addButton.layer.shadowRadius = 10
        addButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        addButton.translatesAutoresizingMaskIntoConstraints = false
        addButton.addTarget(self, action: #selector(addTaskTapped), for: .touchUpInside)
        view.addSubview(addButton)
    }
    
    func setupEmptyState() {
        emptyStateView = UIView()
        emptyStateView.translatesAutoresizingMaskIntoConstraints = false
        emptyStateView.isHidden = true
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.alignment = .center
        stackView.spacing = 16
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        let emojiLabel = UILabel()
        emojiLabel.text = "✨"
        emojiLabel.font = UIFont.systemFont(ofSize: 80)
        
        let messageLabel = UILabel()
        messageLabel.text = "No tasks yet!\nTap + to create your first task"
        messageLabel.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        messageLabel.textColor = UIColor.gray
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
        
        stackView.addArrangedSubview(emojiLabel)
        stackView.addArrangedSubview(messageLabel)
        emptyStateView.addSubview(stackView)
        view.addSubview(emptyStateView)
        
        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: emptyStateView.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: emptyStateView.centerYAnchor)
        ])
    }
    
    // Layout
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        NSLayoutConstraint.activate([
            searchBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            
            segmentedControl.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 8),
            segmentedControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            segmentedControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            collectionView.topAnchor.constraint(equalTo: segmentedControl.bottomAnchor, constant: 8),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            addButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            addButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            addButton.widthAnchor.constraint(equalToConstant: 200),
            addButton.heightAnchor.constraint(equalToConstant: 56),
            
            emptyStateView.topAnchor.constraint(equalTo: segmentedControl.bottomAnchor),
            emptyStateView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            emptyStateView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            emptyStateView.bottomAnchor.constraint(equalTo: addButton.topAnchor)
        ])
    }
    
    // MARK: - Data Management
    func loadTasks() {
        if let data = UserDefaults.standard.data(forKey: "tasks"),
           let savedTasks = try? JSONDecoder().decode([Task].self, from: data) {
            tasks = savedTasks
        } else {
            tasks = Task.loadSampleTasks()
            saveTasks()
        }
    }
    
    func saveTasks() {
        if let encoded = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(encoded, forKey: "tasks")
        }
    }
    
    func updateFilteredTasks() {
        var result = tasks
        
        // Filter by search text
        if !searchText.isEmpty {
            result = result.filter { $0.title.lowercased().contains(searchText.lowercased()) }
        }
        
        // Filter by category
        if let category = selectedCategory {
            result = result.filter { $0.category == category }
        }
        
        // Filter by completion status
        switch segmentedControl.selectedSegmentIndex {
        case 1: result = result.filter { !$0.isCompleted }  // Active
        case 2: result = result.filter { $0.isCompleted }   // Completed
        default: break  // All
        }
        
        // Sort: incomplete first, then by priority, then by due date
        result.sort { task1, task2 in
            if task1.isCompleted != task2.isCompleted {
                return !task1.isCompleted
            }
            if task1.isOverdue != task2.isOverdue {
                return task1.isOverdue
            }
            return (task1.dueDate ?? Date.distantFuture) < (task2.dueDate ?? Date.distantFuture)
        }
        
        filteredTasks = result
        collectionView.reloadData()
        emptyStateView.isHidden = !filteredTasks.isEmpty
    }
    
    func scheduleNotificationsIfNeeded() {
        // Request notification permission
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            print("Notification permission: \(granted)")
        }
    }
    
    // MARK: - Actions
    @objc func segmentChanged() {
        updateFilteredTasks()
    }
    
    @objc func showFilterOptions() {
        let alert = UIAlertController(title: "Filter by Category", message: nil, preferredStyle: .actionSheet)
        
        alert.addAction(UIAlertAction(title: "All Categories", style: .default) { [weak self] _ in
            self?.selectedCategory = nil
            self?.updateFilteredTasks()
        })
        
        for category in TaskCategory.allCases {
            alert.addAction(UIAlertAction(title: category.rawValue, style: .default) { [weak self] _ in
                self?.selectedCategory = category
                self?.updateFilteredTasks()
            })
        }
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }
    
    @objc func addTaskTapped() {
        let detailVC = TaskDetailViewController()
        detailVC.delegate = self
        let navController = UINavigationController(rootViewController: detailVC)
        present(navController, animated: true)
    }
}

// MARK: - Collection View DataSource
extension TasksViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return filteredTasks.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "TaskCard", for: indexPath) as! TaskCardCell
        let task = filteredTasks[indexPath.item]
        cell.configure(with: task)
        cell.delegate = self
        return cell
    }
}

// MARK: - Collection View Delegate & Flow Layout
extension TasksViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = view.bounds.width - 32
        return CGSize(width: width, height: 140)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let task = filteredTasks[indexPath.item]
        let detailVC = TaskDetailViewController()
        detailVC.task = task
        detailVC.delegate = self
        let navController = UINavigationController(rootViewController: detailVC)
        present(navController, animated: true)
    }
}

// MARK: - Search Bar Delegate
extension TasksViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        self.searchText = searchText
        updateFilteredTasks()
    }
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}

// MARK: - Task Card Cell Delegate
extension TasksViewController: TaskCardCellDelegate {
    func taskCardCell(_ cell: TaskCardCell, didToggleCompletion task: Task) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[index].isCompleted.toggle()
            saveTasks()
            updateFilteredTasks()
        }
    }
}

// MARK: - Task Detail Delegate
extension TasksViewController: TaskDetailDelegate {
    func taskDetailDidSave(_ task: Task) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[index] = task
        } else {
            tasks.append(task)
        }
        saveTasks()
        updateFilteredTasks()
    }
    
    func taskDetailDidDelete(_ task: Task) {
        tasks.removeAll { $0.id == task.id }
        saveTasks()
        updateFilteredTasks()
    }
}
