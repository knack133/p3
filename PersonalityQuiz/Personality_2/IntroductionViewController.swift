//
//  IntroductionViewController.swift
//  FootballIQ
//
//  IT8108 Re-Assessment - Redesigned
//

import UIKit

class IntroductionViewController: UIViewController {

    // MARK: - Outlets
    @IBOutlet var quizSelectionStackView: UIStackView!
    @IBOutlet var titleLabel: UILabel!
    @IBOutlet var subtitleLabel: UILabel!
    @IBOutlet var historyButton: UIButton! // Keep for storyboard compatibility

    // MARK: - Properties
    var selectedQuiz: Quiz?

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        createQuizButtons()
        createBottomHistoryButton()
    }

    // MARK: - UI Setup (dark red football theme)
    func setupUI() {
        // Dark pitch background
        view.backgroundColor = UIColor(red: 0.08, green: 0.08, blue: 0.10, alpha: 1.0)

        // Subtle top accent stripe
        let stripe = UIView()
        stripe.backgroundColor = UIColor(red: 0.85, green: 0.10, blue: 0.15, alpha: 1.0)
        stripe.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stripe)
        view.sendSubviewToBack(stripe)
        NSLayoutConstraint.activate([
            stripe.topAnchor.constraint(equalTo: view.topAnchor),
            stripe.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            stripe.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            stripe.heightAnchor.constraint(equalToConstant: 6)
        ])

        // Title
        titleLabel.text          = "FootballIQ ⚽"
        titleLabel.font          = UIFont.systemFont(ofSize: 36, weight: .heavy)
        titleLabel.textColor     = .white
        titleLabel.textAlignment = .center

        // Subtitle
        subtitleLabel.text          = "Find out what kind of footballer you are"
        subtitleLabel.font          = UIFont.systemFont(ofSize: 16, weight: .regular)
        subtitleLabel.textColor     = UIColor(red: 0.70, green: 0.70, blue: 0.75, alpha: 1.0)
        subtitleLabel.textAlignment = .center
    }

    func createQuizButtons() {
        quizSelectionStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }

        // Three distinct button styles: red, dark, and charcoal
        let styles: [(UIColor, String)] = [
            (UIColor(red: 0.85, green: 0.10, blue: 0.15, alpha: 1.0), "⚽"),
            (UIColor(red: 0.15, green: 0.15, blue: 0.20, alpha: 1.0), "🧢"),
            (UIColor(red: 0.20, green: 0.20, blue: 0.28, alpha: 1.0), "📣")
        ]

        for (index, quiz) in Quiz.allQuizzes.enumerated() {
            let btn = UIButton(type: .custom)
            let (bgColor, emoji) = styles[index % styles.count]

            btn.setTitle("\(emoji)  \(quiz.title)", for: .normal)
            btn.setTitleColor(.white, for: .normal)
            btn.titleLabel?.font           = UIFont.systemFont(ofSize: 17, weight: .semibold)
            btn.titleLabel?.numberOfLines  = 2
            btn.titleLabel?.textAlignment  = .center
            btn.contentEdgeInsets          = UIEdgeInsets(top: 18, left: 20, bottom: 18, right: 20)
            btn.backgroundColor            = bgColor
            btn.layer.cornerRadius         = 14
            btn.layer.masksToBounds        = false

            // White left accent bar for the red button, subtle border for others
            if index == 0 {
                btn.layer.shadowColor   = UIColor(red: 0.85, green: 0.10, blue: 0.15, alpha: 1).cgColor
                btn.layer.shadowOpacity = 0.45
                btn.layer.shadowRadius  = 10
                btn.layer.shadowOffset  = CGSize(width: 0, height: 4)
            } else {
                btn.layer.borderWidth = 1
                btn.layer.borderColor = UIColor(white: 1, alpha: 0.10).cgColor
            }

            btn.heightAnchor.constraint(equalToConstant: 64).isActive = true
            btn.tag = index
            btn.addTarget(self, action: #selector(quizButtonTapped(_:)), for: .touchUpInside)
            quizSelectionStackView.addArrangedSubview(btn)
        }
    }
    
    func createBottomHistoryButton() {
        // If button exists from storyboard, remove it from its current position
        historyButton?.removeFromSuperview()
        
        // Create modern floating button at bottom
        historyButton = UIButton(type: .system)
        historyButton.setTitle("📊  View Your Results", for: .normal)
        historyButton.setTitleColor(.white, for: .normal)
        historyButton.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        historyButton.backgroundColor = UIColor(red: 0.15, green: 0.15, blue: 0.20, alpha: 1.0)
        historyButton.layer.cornerRadius = 14
        historyButton.layer.borderWidth = 1.5
        historyButton.layer.borderColor = UIColor(red: 0.85, green: 0.10, blue: 0.15, alpha: 0.5).cgColor
        historyButton.contentEdgeInsets = UIEdgeInsets(top: 18, left: 24, bottom: 18, right: 24)
        historyButton.translatesAutoresizingMaskIntoConstraints = false
        historyButton.addTarget(self, action: #selector(historyButtonTapped), for: .touchUpInside)
        
        // Add shadow
        historyButton.layer.shadowColor = UIColor(red: 0.85, green: 0.10, blue: 0.15, alpha: 0.4).cgColor
        historyButton.layer.shadowOpacity = 1.0
        historyButton.layer.shadowRadius = 12
        historyButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        
        view.addSubview(historyButton)
        
        NSLayoutConstraint.activate([
            historyButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            historyButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            historyButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            historyButton.heightAnchor.constraint(equalToConstant: 56)
        ])
    }

    // MARK: - Actions
    @objc func quizButtonTapped(_ sender: UIButton) {
        selectedQuiz = Quiz.allQuizzes[sender.tag]

        // Quick press animation
        UIView.animate(withDuration: 0.10, animations: {
            sender.transform = CGAffineTransform(scaleX: 0.96, y: 0.96)
            sender.alpha = 0.85
        }) { _ in
            UIView.animate(withDuration: 0.10) {
                sender.transform = .identity
                sender.alpha = 1.0
            }
            self.performSegue(withIdentifier: "beginQuiz", sender: nil)
        }
    }

    @objc func historyButtonTapped() {
        // Animate button press
        UIView.animate(withDuration: 0.10, animations: {
            self.historyButton.transform = CGAffineTransform(scaleX: 0.96, y: 0.96)
            self.historyButton.alpha = 0.85
        }) { _ in
            UIView.animate(withDuration: 0.10) {
                self.historyButton.transform = .identity
                self.historyButton.alpha = 1.0
            }
            self.performSegue(withIdentifier: "showHistory", sender: nil)
        }
    }

    @IBAction func unwindToQuizIntroduction(segue: UIStoryboardSegue) { }

    // MARK: - Navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "beginQuiz",
           let navController = segue.destination as? UINavigationController,
           let questionVC = navController.topViewController as? QuestionViewController {
            questionVC.quiz = selectedQuiz
        }
    }
}
