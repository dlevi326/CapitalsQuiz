//
//  QuizQuestion.swift
//  CapitalsQuiz
//
//  Created on 12/25/25.
//

import Foundation

struct QuizQuestion: Identifiable {
    let id = UUID()
    let item: QuizItem
    let options: [String]
    let questionFormat: String

    var correctAnswer: String { item.answer }

    init(item: QuizItem, wrongAnswers: [String], questionFormat: String) {
        self.item = item
        self.questionFormat = questionFormat
        self.options = (wrongAnswers + [item.answer]).shuffled()
    }

    var questionText: String {
        "\(questionFormat) \(item.prompt)?"
    }
}
