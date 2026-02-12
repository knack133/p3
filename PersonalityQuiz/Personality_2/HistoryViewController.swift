//
//  QuizHistoryViewController.swift
//  FootballIQ
//
//  IT8108 Re-Assessment - Redesigned
//

import UIKit

class QuizHistoryViewController: UIViewController {

    // MARK: - Properties
    var quizHistory: [QuizResult] = []
    private var collectionView: UICollectionView!
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTheme()
        setupCollectionView()
        setupNavigationBar()
        loadHistory()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadHistory()
    }

    // MARK: - Theme
    func setupTheme() {
        title = "Your Results"
        view.backgroundColor = UIColor(red: 0.08, green: 0.08, blue: 0.10, alpha: 1.0)
    }
    
    func setupNavigationBar() {
        // Modern navigation bar
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(red: 0.10, green: 0.10, blue: 0.12, alpha: 1.0)
        appearance.titleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: UIFont.systemFont(ofSize: 20, weight: .bold)
        ]
        
        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
        
        // Clear All button
        let clearButton = UIBarButtonItem(
            title: "Clear All",
            style: .plain,
            target: self,
            action: #selector(clearHistory)
        )
        clearButton.tintColor = UIColor(red: 0.85, green: 0.10, blue: 0.15, alpha: 1.0)
        navigationItem.rightBarButtonItem = clearButton
    }
    
    func setupCollectionView() {
        // Create flow layout
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumInteritemSpacing = 12
        layout.minimumLineSpacing = 12
        layout.sectionInset = UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)
        
        // Calculate card size (2 cards per row on most devices)
        let width = (view.bounds.width - 44) / 2
        layout.itemSize = CGSize(width: width, height: width * 1.2)
        
        // Create collection view
        collectionView = UICollectionView(frame: view.bounds, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(HistoryCardCell.self, forCellWithReuseIdentifier: "HistoryCard")
        collectionView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        
        view.addSubview(collectionView)
    }

    // MARK: - Data
    func loadHistory() {
        if let data = UserDefaults.standard.data(forKey: "quizHistory"),
           let history = try? JSONDecoder().decode([QuizResult].self, from: data) {
            quizHistory = history.reversed()
        }
        collectionView.reloadData()
        updateEmptyState()
    }
    
    func updateEmptyState() {
        if quizHistory.isEmpty {
            let emptyView = createEmptyStateView()
            collectionView.backgroundView = emptyView
        } else {
            collectionView.backgroundView = nil
        }
    }
    
    func createEmptyStateView() -> UIView {
        let container = UIView()
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.alignment = .center
        stackView.spacing = 16
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        let emojiLabel = UILabel()
        emojiLabel.text = "⚽"
        emojiLabel.font = UIFont.systemFont(ofSize: 72)
        
        let titleLabel = UILabel()
        titleLabel.text = "No Results Yet"
        titleLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        
        let messageLabel = UILabel()
        messageLabel.text = "Complete a quiz to see\nyour results here!"
        messageLabel.font = UIFont.systemFont(ofSize: 16)
        messageLabel.textColor = UIColor(white: 0.50, alpha: 1)
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
        
        stackView.addArrangedSubview(emojiLabel)
        stackView.addArrangedSubview(titleLabel)
        stackView.addArrangedSubview(messageLabel)
        
        container.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: container.centerYAnchor)
        ])
        
        return container
    }

    @objc func clearHistory() {
        let alert = UIAlertController(
            title: "Clear All Results",
            message: "Are you sure you want to delete all your quiz results?",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Clear", style: .destructive) { [weak self] _ in
            UserDefaults.standard.removeObject(forKey: "quizHistory")
            self?.quizHistory = []
            self?.collectionView.reloadData()
            self?.updateEmptyState()
        })
        present(alert, animated: true)
    }

    // MARK: - Helper
    func formatDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f.string(from: date)
    }
    
    func showDetailedResult(_ result: QuizResult) {
        let detailVC = ResultDetailViewController()
        detailVC.quizResult = result
        detailVC.modalPresentationStyle = .pageSheet
        
        if let sheet = detailVC.sheetPresentationController {
            sheet.detents = [.medium(), .large()]
            sheet.prefersGrabberVisible = true
        }
        
        present(detailVC, animated: true)
    }
}

// MARK: - Collection View Data Source
extension QuizHistoryViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return quizHistory.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "HistoryCard", for: indexPath) as! HistoryCardCell
        let result = quizHistory[indexPath.item]
        cell.configure(with: result)
        return cell
    }
}

// MARK: - Collection View Delegate
extension QuizHistoryViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let result = quizHistory[indexPath.item]
        showDetailedResult(result)
    }
}

// MARK: - History Card Cell
class HistoryCardCell: UICollectionViewCell {
    
    private let cardView = UIView()
    private let emojiLabel = UILabel()
    private let titleLabel = UILabel()
    private let resultLabel = UILabel()
    private let dateLabel = UILabel()
    private let gradientLayer = CAGradientLayer()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = cardView.bounds
    }
    
    func setupViews() {
        // Card container
        cardView.translatesAutoresizingMaskIntoConstraints = false
        cardView.layer.cornerRadius = 16
        cardView.clipsToBounds = true
        contentView.addSubview(cardView)
        
        // Gradient background
        gradientLayer.colors = [
            UIColor(red: 0.85, green: 0.10, blue: 0.15, alpha: 0.8).cgColor,
            UIColor(red: 0.60, green: 0.08, blue: 0.12, alpha: 0.9).cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        cardView.layer.insertSublayer(gradientLayer, at: 0)
        
        // Emoji
        emojiLabel.font = UIFont.systemFont(ofSize: 48)
        emojiLabel.textAlignment = .center
        emojiLabel.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(emojiLabel)
        
        // Title
        titleLabel.font = UIFont.systemFont(ofSize: 13, weight: .semibold)
        titleLabel.textColor = UIColor(white: 1, alpha: 0.9)
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 2
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(titleLabel)
        
        // Result
        resultLabel.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        resultLabel.textColor = .white
        resultLabel.textAlignment = .center
        resultLabel.numberOfLines = 2
        resultLabel.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(resultLabel)
        
        // Date
        dateLabel.font = UIFont.systemFont(ofSize: 11, weight: .medium)
        dateLabel.textColor = UIColor(white: 1, alpha: 0.6)
        dateLabel.textAlignment = .center
        dateLabel.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(dateLabel)
        
        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            
            emojiLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 20),
            emojiLabel.centerXAnchor.constraint(equalTo: cardView.centerXAnchor),
            
            titleLabel.topAnchor.constraint(equalTo: emojiLabel.bottomAnchor, constant: 12),
            titleLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -12),
            
            resultLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            resultLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 12),
            resultLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -12),
            
            dateLabel.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -12),
            dateLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 12),
            dateLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -12)
        ])
        
        // Shadow
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.3
        layer.shadowRadius = 8
        layer.shadowOffset = CGSize(width: 0, height: 4)
        layer.masksToBounds = false
    }
    
    func configure(with result: QuizResult) {
        emojiLabel.text = result.emoji
        titleLabel.text = result.quizTitle
        resultLabel.text = result.result
        
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        dateLabel.text = formatter.string(from: result.date)
    }
}

// MARK: - Result Detail View Controller
class ResultDetailViewController: UIViewController {
    
    var quizResult: QuizResult!
    
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let emojiLabel = UILabel()
    private let quizTitleLabel = UILabel()
    private let resultLabel = UILabel()
    private let definitionLabel = UILabel()
    private let dateLabel = UILabel()
    private let shareButton = UIButton(type: .system)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupViews()
        configureContent()
    }
    
    func setupViews() {
        view.backgroundColor = UIColor(red: 0.08, green: 0.08, blue: 0.10, alpha: 1.0)
        
        // Scroll view
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        
        // Emoji
        emojiLabel.font = UIFont.systemFont(ofSize: 80)
        emojiLabel.textAlignment = .center
        emojiLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(emojiLabel)
        
        // Quiz title
        quizTitleLabel.font = UIFont.systemFont(ofSize: 15, weight: .medium)
        quizTitleLabel.textColor = UIColor(red: 0.85, green: 0.10, blue: 0.15, alpha: 1.0)
        quizTitleLabel.textAlignment = .center
        quizTitleLabel.numberOfLines = 0
        quizTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(quizTitleLabel)
        
        // Result
        resultLabel.font = UIFont.systemFont(ofSize: 32, weight: .bold)
        resultLabel.textColor = .white
        resultLabel.textAlignment = .center
        resultLabel.numberOfLines = 0
        resultLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(resultLabel)
        
        // Definition
        definitionLabel.font = UIFont.systemFont(ofSize: 17, weight: .regular)
        definitionLabel.textColor = UIColor(white: 0.78, alpha: 1)
        definitionLabel.textAlignment = .center
        definitionLabel.numberOfLines = 0
        definitionLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(definitionLabel)
        
        // Date
        dateLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        dateLabel.textColor = UIColor(white: 0.50, alpha: 1)
        dateLabel.textAlignment = .center
        dateLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(dateLabel)
        
        // Share button
        shareButton.setTitle("Share Result 📤", for: .normal)
        shareButton.setTitleColor(.white, for: .normal)
        shareButton.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        shareButton.backgroundColor = UIColor(red: 0.85, green: 0.10, blue: 0.15, alpha: 1.0)
        shareButton.layer.cornerRadius = 12
        shareButton.contentEdgeInsets = UIEdgeInsets(top: 16, left: 32, bottom: 16, right: 32)
        shareButton.translatesAutoresizingMaskIntoConstraints = false
        shareButton.addTarget(self, action: #selector(shareButtonTapped), for: .touchUpInside)
        contentView.addSubview(shareButton)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            emojiLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 40),
            emojiLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            
            quizTitleLabel.topAnchor.constraint(equalTo: emojiLabel.bottomAnchor, constant: 16),
            quizTitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            quizTitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            
            resultLabel.topAnchor.constraint(equalTo: quizTitleLabel.bottomAnchor, constant: 12),
            resultLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            resultLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            
            definitionLabel.topAnchor.constraint(equalTo: resultLabel.bottomAnchor, constant: 24),
            definitionLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            definitionLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            
            dateLabel.topAnchor.constraint(equalTo: definitionLabel.bottomAnchor, constant: 32),
            dateLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            
            shareButton.topAnchor.constraint(equalTo: dateLabel.bottomAnchor, constant: 24),
            shareButton.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            shareButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -40)
        ])
    }
    
    func configureContent() {
        emojiLabel.text = quizResult.emoji
        quizTitleLabel.text = quizResult.quizTitle
        resultLabel.text = quizResult.result
        definitionLabel.text = quizResult.resultDefinition
        
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.timeStyle = .short
        dateLabel.text = "Completed: \(formatter.string(from: quizResult.date))"
    }
    
    @objc func shareButtonTapped() {
        let shareText = """
        ⚽ FootballIQ Quiz Result
        
        Quiz: \(quizResult.quizTitle)
        Result: \(quizResult.result)
        
        \(quizResult.resultDefinition)
        """
        
        let activityVC = UIActivityViewController(activityItems: [shareText], applicationActivities: nil)
        activityVC.popoverPresentationController?.sourceView = shareButton
        present(activityVC, animated: true)
    }
}
