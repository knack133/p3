//
//  Quiz.swift
//  FootballIQ
//
//  IT8108 Re-Assessment - Redesigned
//

import Foundation

// MARK: - Question Model
struct Question {
    var text: String
    var type: ResponseType
    var answers: [Answer]
}

// MARK: - Response Type Enum
enum ResponseType {
    case single, multiple, ranged
}

// MARK: - Answer Model
struct Answer {
    var text: String
    var type: PlayerType
}

// MARK: - PlayerType Enum (replaces MovieGenre)
enum PlayerType: Character {
    case striker  = "⚽"
    case keeper   = "🧤"
    case playmaker = "🎯"
    case defender = "🛡️"

    func definition(for quizTitle: String) -> String {
        if quizTitle.contains("Manager") {
            return managerDefinition
        } else if quizTitle.contains("Fan") {
            return fanDefinition
        } else {
            return playerDefinition
        }
    }

    func displayName(for quizTitle: String) -> String {
        if quizTitle.contains("Manager") {
            return managerName
        } else if quizTitle.contains("Fan") {
            return fanName
        } else {
            return playerName
        }
    }

    // --- Player definitions ---
    private var playerDefinition: String {
        switch self {
        case .striker:
            return "You're a STRIKER! You live for the spotlight and thrive under pressure. Natural-born finisher — when the moment counts, you deliver. Bold, instinctive, and always hungry for the next goal."
        case .keeper:
            return "You're a GOALKEEPER! The last line of defence and the backbone of any team. Calm under pressure, laser-focused, and incredibly resilient. You never give up on a ball others have written off."
        case .playmaker:
            return "You're a PLAYMAKER! The creative genius in the middle who sees passes nobody else can. You control the tempo, read the game two steps ahead, and make everyone around you better."
        case .defender:
            return "You're a DEFENDER! Gritty, disciplined, and utterly reliable. You put the team first, win every header, and shut down the opposition before they even get started. The rock every side needs."
        }
    }
    private var playerName: String {
        switch self {
        case .striker:   return "The Striker ⚽"
        case .keeper:    return "The Goalkeeper 🧤"
        case .playmaker: return "The Playmaker 🎯"
        case .defender:  return "The Defender 🛡️"
        }
    }

    // --- Manager definitions ---
    private var managerDefinition: String {
        switch self {
        case .striker:
            return "You're an ATTACKING MANAGER! You believe the best form of defence is attack. Your teams play breathtaking, high-scoring football. Think Pep Guardiola — bold, proactive, always pushing forward."
        case .keeper:
            return "You're a PRAGMATIC MANAGER! Results matter above all else. You study the opposition, build a solid defensive structure, and grind out wins. Think José Mourinho — ruthless, clinical, brilliant."
        case .playmaker:
            return "You're a TACTICAL GENIUS! You out-think opponents before the first whistle. Your flexible formations and meticulous preparation leave rivals second-guessing. Think Carlo Ancelotti — composed, adaptable, respected."
        case .defender:
            return "You're a MOTIVATOR MANAGER! You get the absolute maximum out of every player. Your passion on the touchline is infectious and your team would run through walls for you. Think Jürgen Klopp — intense, loyal, inspirational."
        }
    }
    private var managerName: String {
        switch self {
        case .striker:   return "Attacking Manager ⚽"
        case .keeper:    return "Pragmatic Manager 🧤"
        case .playmaker: return "Tactical Genius 🎯"
        case .defender:  return "The Motivator 🛡️"
        }
    }

    // --- Fan definitions ---
    private var fanDefinition: String {
        switch self {
        case .striker:
            return "You're an ULTRAS FAN! You live and breathe matchday. Front row, loudest voice in the stadium, face painted, flags waving. Football isn't just a sport for you — it's a religion."
        case .keeper:
            return "You're a STATS OBSESSIVE! You know every XG figure, passing percentage, and possession stat. You watch football with a spreadsheet in your head and can spot a tactical flaw before the pundits do."
        case .playmaker:
            return "You're a FOOTBALL PHILOSOPHER! You love the beautiful game for its artistry. You appreciate a perfectly weighted through-ball more than a screamer, and you can debate football tactics for hours."
        case .defender:
            return "You're a LOYAL SUPPORTER! Rain or shine, home or away, you're there. Results matter but what you love most is the community — the mates, the banter, and the shared experience of supporting your club."
        }
    }
    private var fanName: String {
        switch self {
        case .striker:   return "The Ultras Fan ⚽"
        case .keeper:    return "Stats Obsessive 🧤"
        case .playmaker: return "Football Philosopher 🎯"
        case .defender:  return "Loyal Supporter 🛡️"
        }
    }
}

// MARK: - Quiz Model
struct Quiz {
    var title: String
    var questions: [Question]
}

// MARK: - Quiz Result Model (Codable for persistence)
struct QuizResult: Codable {
    var quizTitle: String
    var result: String
    var resultDefinition: String
    var date: Date
    var emoji: String
}

// MARK: - All Quizzes
extension Quiz {

    // QUIZ 1 — What Position Would You Play?
    static let positionQuiz = Quiz(
        title: "What Position Would You Play?",
        questions: [
            Question(
                text: "It's the 90th minute, 1-1. Your team wins a penalty. What do you do?",
                type: .single,
                answers: [
                    Answer(text: "Grab the ball — I'm taking it 💪", type: .striker),
                    Answer(text: "Tell the gaffer I'll save theirs 🧤", type: .keeper),
                    Answer(text: "Work out who their keeper dives to 🎯", type: .playmaker),
                    Answer(text: "Position myself for the rebound 🛡️", type: .defender)
                ]
            ),
            Question(
                text: "Which of these describe you on a team? (Select all that apply)",
                type: .multiple,
                answers: [
                    Answer(text: "I thrive in the spotlight ⚽", type: .striker),
                    Answer(text: "I stay cool when others panic 🧤", type: .keeper),
                    Answer(text: "I always see the bigger picture 🎯", type: .playmaker),
                    Answer(text: "I put the team before myself 🛡️", type: .defender)
                ]
            ),
            Question(
                text: "How much do you crave glory and recognition?",
                type: .ranged,
                answers: [
                    Answer(text: "I prefer working in the shadows 🛡️", type: .defender),
                    Answer(text: "A bit of credit is nice 🎯", type: .playmaker),
                    Answer(text: "I want the whole stadium chanting my name 🧤", type: .keeper),
                    Answer(text: "I want the Golden Boot every season ⚽", type: .striker)
                ]
            ),
            Question(
                text: "Your team is getting battered 3-0. What's your reaction?",
                type: .single,
                answers: [
                    Answer(text: "Keep shooting — I'll pull one back ⚽", type: .striker),
                    Answer(text: "Shut up shop and stop the bleeding 🧤", type: .keeper),
                    Answer(text: "Change the shape, find a way back 🎯", type: .playmaker),
                    Answer(text: "Organise the defence, no more goals 🛡️", type: .defender)
                ]
            )
        ]
    )

    // QUIZ 2 — What Kind of Football Manager Are You?
    static let managerQuiz = Quiz(
        title: "What Kind of Football Manager Are You?",
        questions: [
            Question(
                text: "You've just signed a big-money striker who isn't performing. What do you do?",
                type: .single,
                answers: [
                    Answer(text: "Play them every game until they click ⚽", type: .striker),
                    Answer(text: "Drop them to protect the team result 🧤", type: .keeper),
                    Answer(text: "Change the system to fit their strengths 🎯", type: .playmaker),
                    Answer(text: "Have a blunt honest chat in my office 🛡️", type: .defender)
                ]
            ),
            Question(
                text: "What does your training ground look like? (Select all that apply)",
                type: .multiple,
                answers: [
                    Answer(text: "Attacking drills and finishing sessions ⚽", type: .striker),
                    Answer(text: "Set piece organisation and discipline 🧤", type: .keeper),
                    Answer(text: "Tactical shape work and pressing patterns 🎯", type: .playmaker),
                    Answer(text: "Physical fitness and team bonding 🛡️", type: .defender)
                ]
            ),
            Question(
                text: "How cautious are you in big away games?",
                type: .ranged,
                answers: [
                    Answer(text: "Attack from the first whistle ⚽", type: .striker),
                    Answer(text: "Balanced — adapt as the game goes 🎯", type: .playmaker),
                    Answer(text: "Solid and hard to beat first 🧤", type: .keeper),
                    Answer(text: "Park the bus if I have to 🛡️", type: .defender)
                ]
            ),
            Question(
                text: "You're in a press conference after a bad loss. What's your message?",
                type: .single,
                answers: [
                    Answer(text: "We'll score more next week — trust the process ⚽", type: .striker),
                    Answer(text: "We were too open — it won't happen again 🧤", type: .keeper),
                    Answer(text: "We dominated the data but not the result 🎯", type: .playmaker),
                    Answer(text: "I take full responsibility — my team gave everything 🛡️", type: .defender)
                ]
            )
        ]
    )

    // QUIZ 3 — What Kind of Football Fan Are You?
    static let fanQuiz = Quiz(
        title: "What Kind of Football Fan Are You?",
        questions: [
            Question(
                text: "It's a cold Tuesday night, League Cup away trip. You're…",
                type: .single,
                answers: [
                    Answer(text: "Already on the away end — first in ⚽", type: .striker),
                    Answer(text: "Watching the live stats on my app 🧤", type: .keeper),
                    Answer(text: "Debating the team selection on Reddit 🎯", type: .playmaker),
                    Answer(text: "In the pub with my mates watching it 🛡️", type: .defender)
                ]
            ),
            Question(
                text: "Which things matter most to you on matchday? (Select all that apply)",
                type: .multiple,
                answers: [
                    Answer(text: "The atmosphere in the stadium ⚽", type: .striker),
                    Answer(text: "The tactical battle on the pitch 🧤", type: .keeper),
                    Answer(text: "The quality of football being played 🎯", type: .playmaker),
                    Answer(text: "Being with your mates and the banter 🛡️", type: .defender)
                ]
            ),
            Question(
                text: "How much does winning matter over the style of play?",
                type: .ranged,
                answers: [
                    Answer(text: "Style is everything — entertain me 🎯", type: .playmaker),
                    Answer(text: "Both matter equally 🧤", type: .keeper),
                    Answer(text: "Winning matters more than how 🛡️", type: .defender),
                    Answer(text: "Win at all costs — by any means ⚽", type: .striker)
                ]
            ),
            Question(
                text: "Your club sells your best player to a rival. You…",
                type: .single,
                answers: [
                    Answer(text: "Demand answers at the next AGM ⚽", type: .striker),
                    Answer(text: "Check the fee was market value 🧤", type: .keeper),
                    Answer(text: "Write a thread analysing the long-term impact 🎯", type: .playmaker),
                    Answer(text: "Grumble but trust the board — always loyal 🛡️", type: .defender)
                ]
            )
        ]
    )

    static let allQuizzes = [positionQuiz, managerQuiz, fanQuiz]
}
