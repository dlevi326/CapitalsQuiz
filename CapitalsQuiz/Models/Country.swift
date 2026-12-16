//
//  Country.swift
//  CapitalsQuiz
//
//  Created on 12/25/25.
//

import Foundation

enum Continent: String, Codable, CaseIterable, Identifiable {
    case africa = "Africa"
    case asia = "Asia"
    case europe = "Europe"
    case northAmerica = "North America"
    case southAmerica = "South America"
    case oceania = "Oceania"
    
    var id: String { rawValue }

    var emoji: String {
        switch self {
        case .africa: return "🌍"
        case .asia: return "🌏"
        case .europe: return "🇪🇺"
        case .northAmerica: return "🌎"
        case .southAmerica: return "🗺️"
        case .oceania: return "🏝️"
        }
    }
}

struct Country: Identifiable, Hashable {
    let id: String
    let name: String
    let capital: String
    let continent: Continent
    
    init(name: String, capital: String, continent: Continent) {
        self.id = name
        self.name = name
        self.capital = capital
        self.continent = continent
    }
    
    var capitalQuizItem: QuizItem {
        QuizItem(id: id, prompt: name, answer: capital, category: continent.rawValue)
    }
}
