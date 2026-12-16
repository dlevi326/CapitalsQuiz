//
//  QuizManager.swift
//  CapitalsQuiz
//
//  Created on 12/25/25.
//

import Foundation
import Observation

@MainActor
@Observable
class QuizManager {
    var currentSession: QuizSession?
    var showingResults = false

    let statsManager: StatsManager
    let quizType: QuizType

    init(statsManager: StatsManager, quizType: QuizType = .countryCapitals) {
        self.statsManager = statsManager
        self.quizType = quizType
    }

    func startQuiz(questionCount: Int = 10, category: String? = nil) {
        let availableItems = if let category {
            quizType.items.filter { $0.category == category }
        } else {
            quizType.items
        }

        // Adjust question count based on available items
        let adjustedCount = min(questionCount, max(5, availableItems.count))

        let selectedItems = selectItems(count: adjustedCount, from: availableItems)
        let questions = selectedItems.map { item in
            createQuestion(for: item, from: availableItems)
        }
        currentSession = QuizSession(
            questions: questions,
            categoryFilter: category,
            quizType: quizType
        )
        showingResults = false
    }

    func submitAnswer(_ answer: String) {
        guard var session = currentSession else { return }
        guard session.currentQuestion != nil else { return }

        _ = session.submitAnswer(answer)

        currentSession = session

        if session.isComplete && !session.quitEarly {
            // Only commit stats when quiz completes naturally (not quit)
            commitStatsForSession(session)
            statsManager.recordQuizSession(session, quizType: quizType)
            showingResults = true
        }
    }

    func quitQuiz() {
        guard var session = currentSession else { return }

        session.quitEarly = true
        session.endTime = Date()
        currentSession = session
        showingResults = true
        // Stats are NOT committed when quitting
    }

    private func commitStatsForSession(_ session: QuizSession) {
        for question in session.questions {
            if let isCorrect = session.answers[question.item.id] {
                statsManager.recordAnswer(for: question.item, isCorrect: isCorrect, quizType: quizType)
            }
        }
    }

    func endQuiz() {
        currentSession = nil
        showingResults = false
    }

    // Adaptive selection algorithm
    private func selectItems(count: Int, from availableItems: [QuizItem]) -> [QuizItem] {
        var selectedItems: [QuizItem] = []

        let neverAsked = statsManager.neverAskedItems(from: availableItems, quizType: quizType)
        let weakest = statsManager.weakestItems(from: availableItems, quizType: quizType, limit: count)

        // Strategy:
        // - 50% from weakest items (if available)
        // - 30% from never asked (if available)
        // - 20% random from all items

        let weakCount = min(count / 2, weakest.count)
        let neverAskedCount = min(count * 3 / 10, neverAsked.count)
        let randomCount = count - weakCount - neverAskedCount

        selectedItems.append(contentsOf: weakest.prefix(weakCount))
        selectedItems.append(contentsOf: neverAsked.shuffled().prefix(neverAskedCount))

        // Fill remaining with random items from available pool
        let remaining = availableItems.filter { item in
            !selectedItems.contains { $0.id == item.id }
        }
        selectedItems.append(contentsOf: remaining.shuffled().prefix(randomCount))

        return selectedItems.shuffled()
    }

    private func createQuestion(for item: QuizItem, from availableItems: [QuizItem]) -> QuizQuestion {
        // Get 3 random wrong answers from the available pool
        let wrongAnswers = availableItems
            .filter { $0.answer != item.answer }
            .map(\.answer)
            .shuffled()
            .prefix(3)

        return QuizQuestion(
            item: item,
            wrongAnswers: Array(wrongAnswers),
            questionFormat: quizType.questionFormat
        )
    }
}
