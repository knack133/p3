//
//  ResultsViewController.swift
//  FootballIQ
//
//  IT8108 Re-Assessment - Redesigned
//

import UIKit

class ResultsViewController: UIViewController {

    // MARK: - Outlets
    @IBOutlet var resultAnswerLabel: UILabel!
    @IBOutlet var resultDefinitionLabel: UILabel!

    // MARK: - Properties
    var responses: [Answer] = []
    var quizTitle: String = ""

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTheme()
        navigationItem.hidesBackButton = true
        navigationItem.title = "Full Time ⚽"
        
        // Add Done button programmatically as backup
        let doneButton = UIBarButtonItem(title: "Done", style: .done, target: self, action: #selector(doneButtonPressed))
        doneButton.tintColor = UIColor(red: 0.85, green: 0.10, blue: 0.15, alpha: 1.0)
        navigationItem.rightBarButtonItem = doneButton
        
        calculateResult()
    }
    
    // Programmatic button action
    @objc func doneButtonPressed() {
        print("🔘 Done button pressed (programmatic)")
        dismissQuiz()
    }

    // MARK: - Theme
    func setupTheme() {
        view.backgroundColor = UIColor(red: 0.08, green: 0.08, blue: 0.10, alpha: 1.0)

        // Red top banner
        let banner = UIView()
        banner.backgroundColor = UIColor(red: 0.85, green: 0.10, blue: 0.15, alpha: 1.0)
        banner.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(banner)
        NSLayoutConstraint.activate([
            banner.topAnchor.constraint(equalTo: view.topAnchor),
            banner.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            banner.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            banner.heightAnchor.constraint(equalToConstant: 6)
        ])

        // Nav bar
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor     = UIColor(red: 0.10, green: 0.10, blue: 0.12, alpha: 1.0)
        appearance.titleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: UIFont.systemFont(ofSize: 17, weight: .bold)
        ]
        navigationController?.navigationBar.standardAppearance   = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
        navigationController?.navigationBar.tintColor            = UIColor(red: 0.85, green: 0.10, blue: 0.15, alpha: 1.0)

        // Result label
        resultAnswerLabel.font          = UIFont.systemFont(ofSize: 30, weight: .heavy)
        resultAnswerLabel.textColor     = .white
        resultAnswerLabel.textAlignment = .center
        resultAnswerLabel.numberOfLines = 0

        // Definition label
        resultDefinitionLabel.font          = UIFont.systemFont(ofSize: 17, weight: .regular)
        resultDefinitionLabel.textColor     = UIColor(white: 0.78, alpha: 1)
        resultDefinitionLabel.textAlignment = .center
        resultDefinitionLabel.numberOfLines = 0
    }

    // MARK: - Result Calculation
    func calculateResult() {
        let frequency = responses.reduce(into: [:]) { counts, answer in
            counts[answer.type, default: 0] += 1
        }

        guard let mostCommon = frequency.sorted(by: { $0.1 > $1.1 }).first?.key else { return }

        resultAnswerLabel.text      = "You are \(mostCommon.displayName(for: quizTitle))!"
        resultDefinitionLabel.text  = mostCommon.definition(for: quizTitle)

        // Entrance animation
        resultAnswerLabel.alpha     = 0
        resultDefinitionLabel.alpha = 0
        resultAnswerLabel.transform = CGAffineTransform(translationX: 0, y: 30)

        UIView.animate(withDuration: 0.55, delay: 0.2, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5) {
            self.resultAnswerLabel.alpha     = 1
            self.resultAnswerLabel.transform = .identity
        }
        UIView.animate(withDuration: 0.55, delay: 0.45) {
            self.resultDefinitionLabel.alpha = 1
        }

        saveResult(type: mostCommon)
    }

    // MARK: - History Save
    func saveResult(type: PlayerType) {
        let result = QuizResult(
            quizTitle:        quizTitle,
            result:           type.displayName(for: quizTitle),
            resultDefinition: type.definition(for: quizTitle),
            date:             Date(),
            emoji:            String(type.rawValue)
        )
        var history = loadHistory()
        history.append(result)
        if let encoded = try? JSONEncoder().encode(history) {
            UserDefaults.standard.set(encoded, forKey: "quizHistory")
        }
    }

    func loadHistory() -> [QuizResult] {
        if let data = UserDefaults.standard.data(forKey: "quizHistory"),
           let history = try? JSONDecoder().decode([QuizResult].self, from: data) {
            return history
        }
        return []
    }

    // MARK: - Actions
    @IBAction func doneButtonTapped(_ sender: UIBarButtonItem) {
        print("🔘 Done button tapped (IBAction)")
        dismissQuiz()
    }
    
    func dismissQuiz() {
        // Debug: Print the view controller hierarchy
        print("🔍 Attempting to dismiss from ResultsViewController")
        print("🔍 Navigation Controller: \(String(describing: navigationController))")
        print("🔍 Presenting VC: \(String(describing: presentingViewController))")
        
        // Method 1: Try dismissing the navigation controller
        if let navController = navigationController {
            print("✅ Dismissing navigation controller")
            navController.dismiss(animated: true) {
                print("✅ Dismiss completed")
            }
            return
        }
        
        // Method 2: Try dismissing self if no nav controller
        if presentingViewController != nil {
            print("✅ Dismissing self")
            dismiss(animated: true) {
                print("✅ Self dismiss completed")
            }
            return
        }
        
        // Method 3: Try popping to root
        if let navController = navigationController {
            print("✅ Popping to root")
            navController.popToRootViewController(animated: true)
            return
        }
        
        print("❌ No dismiss method worked - check storyboard segue setup")
    }
}
