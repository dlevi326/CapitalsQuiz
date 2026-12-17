//
//  QuizItem.swift
//  CapitalsQuiz
//
//  Created on 12/25/25.
//

import Foundation

/// One thing to be quizzed on, independent of mode: "France" → "Paris", "Texas" → "Austin".
///
/// `id` is the key for per-item stats, so it must stay stable across releases
/// (for countries it is the country name, which is what existing saved stats use).
struct QuizItem: Identifiable, Hashable {
    let id: String
    let prompt: String
    let answer: String
    let category: String
}
