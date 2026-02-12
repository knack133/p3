//
//  QuestionViewController.swift
//  FootballIQ
//
//  IT8108 Re-Assessment - Redesigned
//

import UIKit

class QuestionViewController: UIViewController {

    // MARK: - Outlets
    @IBOutlet var questionLabel: UILabel!
    @IBOutlet var singleStackView: UIStackView!
    @IBOutlet var multipleStackView: UIStackView!
    @IBOutlet var rangedStackView: UIStackView!
    @IBOutlet var questionProgressView: UIProgressView!
    @IBOutlet var timerLabel: UILabel!

    // MARK: - Properties
    var quiz: Quiz?
    var questions: [Question] = []
    var questionIndex = 0
    var answersChosen: [Answer] = []
    var currentShuffledAnswers: [Answer] = []

    var questionTimer: Timer?
    var timeRemaining: Int = 30
    let questionTimeLimit: Int = 30

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTheme()

        if let quiz = quiz {
            questions = quiz.questions.shuffled()
            navigationItem.title = quiz.title
        }

        updateUI()
        startQuestionTimer()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        stopQuestionTimer()
    }

    // MARK: - Theme
    func setupTheme() {
        view.backgroundColor = UIColor(red: 0.08, green: 0.08, blue: 0.10, alpha: 1.0)

        // Nav bar — dark with red tint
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

        // Question label
        questionLabel.font          = UIFont.systemFont(ofSize: 20, weight: .semibold)
        questionLabel.textColor     = .white
        questionLabel.numberOfLines = 0

        // Progress bar — red
        questionProgressView.progressTintColor = UIColor(red: 0.85, green: 0.10, blue: 0.15, alpha: 1.0)
        questionProgressView.trackTintColor    = UIColor(white: 1, alpha: 0.12)
        questionProgressView.layer.cornerRadius = 3
        questionProgressView.clipsToBounds      = true

        // Timer label
        timerLabel.font      = UIFont.monospacedDigitSystemFont(ofSize: 15, weight: .semibold)
        timerLabel.textColor = UIColor(red: 0.85, green: 0.10, blue: 0.15, alpha: 1.0)
    }

    // MARK: - Timer
    func startQuestionTimer() {
        timeRemaining = questionTimeLimit
        updateTimerLabel()
        questionTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.timeRemaining -= 1
            self.updateTimerLabel()
            if self.timeRemaining <= 0 {
                self.stopQuestionTimer()
                self.handleTimeExpired()
            }
        }
    }

    func stopQuestionTimer() {
        questionTimer?.invalidate()
        questionTimer = nil
    }

    func updateTimerLabel() {
        timerLabel.text = "⏱ \(timeRemaining)s"
        if timeRemaining <= 10 {
            timerLabel.textColor = UIColor(red: 1.0, green: 0.25, blue: 0.20, alpha: 1.0)
        } else if timeRemaining <= 20 {
            timerLabel.textColor = UIColor(red: 1.0, green: 0.65, blue: 0.0, alpha: 1.0)
        } else {
            timerLabel.textColor = UIColor(red: 0.85, green: 0.10, blue: 0.15, alpha: 1.0)
        }
    }

    func handleTimeExpired() {
        let alert = UIAlertController(
            title: "⏰ Whistle Blown!",
            message: "Time's up — moving to the next question.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Continue", style: .default) { [weak self] _ in
            self?.nextQuestion()
        })
        present(alert, animated: true)
    }

    // MARK: - UI Update
    func updateUI() {
        singleStackView.isHidden   = true
        multipleStackView.isHidden = true
        rangedStackView.isHidden   = true

        let currentQuestion = questions[questionIndex]
        questionLabel.text = currentQuestion.text
        questionProgressView.setProgress(Float(questionIndex) / Float(questions.count), animated: true)
        navigationItem.title = "Question \(questionIndex + 1) of \(questions.count)"

        currentShuffledAnswers = currentQuestion.answers.shuffled()

        switch currentQuestion.type {
        case .single:   updateSingleStack(using: currentShuffledAnswers)
        case .multiple: updateMultipleStack(using: currentShuffledAnswers)
        case .ranged:   updateRangedStack(using: currentShuffledAnswers)
        }
    }

    // MARK: - Single Answer
    func updateSingleStack(using answers: [Answer]) {
        singleStackView.isHidden = false
        singleStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }

        for (index, answer) in answers.enumerated() {
            let btn = UIButton(type: .custom)
            btn.setTitle(answer.text, for: .normal)
            btn.setTitleColor(.white, for: .normal)
            btn.titleLabel?.font          = UIFont.systemFont(ofSize: 16, weight: .medium)
            btn.titleLabel?.numberOfLines = 2
            btn.titleLabel?.textAlignment = .center
            btn.contentEdgeInsets         = UIEdgeInsets(top: 14, left: 16, bottom: 14, right: 16)
            btn.backgroundColor           = UIColor(red: 0.15, green: 0.15, blue: 0.20, alpha: 1.0)
            btn.layer.cornerRadius        = 12
            btn.layer.borderWidth         = 1.2
            btn.layer.borderColor         = UIColor(white: 1, alpha: 0.12).cgColor
            btn.tag                       = index
            btn.addTarget(self, action: #selector(singleAnswerButtonPressed(_:)), for: .touchUpInside)

            btn.heightAnchor.constraint(greaterThanOrEqualToConstant: 52).isActive = true
            singleStackView.addArrangedSubview(btn)
        }
    }

    // MARK: - Multiple Answer
    func updateMultipleStack(using answers: [Answer]) {
        multipleStackView.isHidden = false
        multipleStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }

        for (index, answer) in answers.enumerated() {
            let row = UIStackView()
            row.axis         = .horizontal
            row.alignment    = .center
            row.distribution = .fill
            row.spacing      = 12

            let lbl = UILabel()
            lbl.text          = answer.text
            lbl.font          = UIFont.systemFont(ofSize: 15, weight: .regular)
            lbl.textColor     = UIColor(white: 0.88, alpha: 1)
            lbl.numberOfLines = 0

            let sw = UISwitch()
            sw.tag         = index
            sw.isOn        = false
            sw.onTintColor = UIColor(red: 0.85, green: 0.10, blue: 0.15, alpha: 1.0)
            sw.setContentHuggingPriority(.required, for: .horizontal)

            row.addArrangedSubview(lbl)
            row.addArrangedSubview(sw)
            multipleStackView.addArrangedSubview(row)
        }

        let submit = makeSubmitButton(title: "Submit ✓")
        submit.addTarget(self, action: #selector(multipleAnswerButtonPressed), for: .touchUpInside)
        multipleStackView.addArrangedSubview(submit)
    }

    // MARK: - Ranged Answer
    func updateRangedStack(using answers: [Answer]) {
        rangedStackView.isHidden = false
        rangedStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }

        let labelRow = UIStackView()
        labelRow.axis         = .horizontal
        labelRow.distribution = .equalSpacing

        let left = UILabel()
        left.text          = answers.first?.text ?? ""
        left.font          = UIFont.systemFont(ofSize: 13)
        left.textColor     = UIColor(white: 0.60, alpha: 1)
        left.numberOfLines = 2

        let right = UILabel()
        right.text          = answers.last?.text ?? ""
        right.font          = UIFont.systemFont(ofSize: 13)
        right.textColor     = UIColor(white: 0.60, alpha: 1)
        right.textAlignment = .right
        right.numberOfLines = 2

        labelRow.addArrangedSubview(left)
        labelRow.addArrangedSubview(right)

        let slider = UISlider()
        slider.minimumValue          = 0
        slider.maximumValue          = Float(answers.count - 1)
        slider.value                 = 0
        slider.minimumTrackTintColor = UIColor(red: 0.85, green: 0.10, blue: 0.15, alpha: 1.0)
        slider.maximumTrackTintColor = UIColor(white: 1, alpha: 0.18)
        slider.thumbTintColor        = .white

        let submit = makeSubmitButton(title: "Submit ✓")
        submit.addTarget(self, action: #selector(rangedAnswerButtonPressed), for: .touchUpInside)

        rangedStackView.addArrangedSubview(labelRow)
        rangedStackView.addArrangedSubview(slider)
        rangedStackView.addArrangedSubview(submit)
    }

    private func makeSubmitButton(title: String) -> UIButton {
        let btn = UIButton(type: .system)
        btn.setTitle(title, for: .normal)
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font      = UIFont.systemFont(ofSize: 17, weight: .bold)
        btn.backgroundColor       = UIColor(red: 0.85, green: 0.10, blue: 0.15, alpha: 1.0)
        btn.layer.cornerRadius    = 12
        btn.contentEdgeInsets     = UIEdgeInsets(top: 16, left: 20, bottom: 16, right: 20)
        btn.layer.shadowColor     = UIColor(red: 0.85, green: 0.10, blue: 0.15, alpha: 1).cgColor
        btn.layer.shadowOpacity   = 0.45
        btn.layer.shadowRadius    = 8
        btn.layer.shadowOffset    = CGSize(width: 0, height: 3)
        return btn
    }

    // MARK: - Actions
    @objc func singleAnswerButtonPressed(_ sender: UIButton) {
        UIView.animate(withDuration: 0.1, animations: {
            sender.backgroundColor = UIColor(red: 0.85, green: 0.10, blue: 0.15, alpha: 0.7)
        }) { _ in
            self.answersChosen.append(self.currentShuffledAnswers[sender.tag])
            self.nextQuestion()
        }
    }

    @objc func multipleAnswerButtonPressed() {
        for view in multipleStackView.arrangedSubviews.dropLast() {
            if let row = view as? UIStackView,
               let sw  = row.arrangedSubviews.last as? UISwitch, sw.isOn {
                answersChosen.append(currentShuffledAnswers[sw.tag])
            }
        }
        nextQuestion()
    }

    @objc func rangedAnswerButtonPressed() {
        if let slider = rangedStackView.arrangedSubviews.compactMap({ $0 as? UISlider }).first {
            answersChosen.append(currentShuffledAnswers[Int(round(slider.value))])
        }
        nextQuestion()
    }

    // MARK: - Navigation
    func nextQuestion() {
        questionIndex += 1
        if questionIndex < questions.count {
            stopQuestionTimer()
            startQuestionTimer()
            updateUI()
        } else {
            stopQuestionTimer()
            performSegue(withIdentifier: "Results", sender: nil)
        }
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "Results",
           let resultsVC = segue.destination as? ResultsViewController {
            resultsVC.responses  = answersChosen
            resultsVC.quizTitle  = quiz?.title ?? "Quiz"
        }
    }
}
