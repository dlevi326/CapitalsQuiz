//
//  QuizSession.swift
//  CapitalsQuiz
//
//  Created on 12/25/25.
//

import Foundation

struct QuizSession {
    let startTime: Date
    var endTime: Date?
    var questions: [QuizQuestion]
    var currentQuestionIndex: Int
    var answers: [String: Bool] // item id: isCorrect
    let categoryFilter: String?
    let quizType: QuizType
    var quitEarly: Bool = false
    
    var currentQuestion: QuizQuestion? {
        guard currentQuestionIndex < questions.count else { return nil }
        return questions[currentQuestionIndex]
    }
    
    var correctCount: Int {
        answers.values.filter { $0 }.count
    }
    
    var totalQuestions: Int {
        questions.count
    }
    
    var isComplete: Bool {
        quitEarly || currentQuestionIndex >= questions.count
    }
    
    init(questions: [QuizQuestion], categoryFilter: String?, quizType: QuizType) {
        self.startTime = Date()
        self.questions = questions
        self.currentQuestionIndex = 0
        self.answers = [:]
        self.categoryFilter = categoryFilter
        self.quizType = quizType
    }
    
    mutating func submitAnswer(_ answer: String) -> Bool {
        guard let question = currentQuestion else { return false }
        
        let isCorrect = answer == question.correctAnswer
        answers[question.item.id] = isCorrect
        currentQuestionIndex += 1
        
        if isComplete {
            endTime = Date()
        }
        
        return isCorrect
    }
}

