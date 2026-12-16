//
//  QuizType.swift
//  CapitalsQuiz
//
//  Created on 12/25/25.
//

import Foundation

enum QuizType: String, CaseIterable, Codable, Identifiable {
    case countryCapitals = "Country Capitals"
    case usStateCapitals = "US State Capitals"
    case countryFlags = "Country Flags"
    
    var id: String { rawValue }
    
    var tabIcon: String {
        switch self {
        case .countryCapitals: return "globe.americas.fill"
        case .usStateCapitals: return "map.fill"
        case .countryFlags: return "flag.fill"
        }
    }
    
    var tabLabel: String {
        switch self {
        case .countryCapitals: return "Capitals"
        case .usStateCapitals: return "US States"
        case .countryFlags: return "Flags"
        }
    }
    
    var title: String {
        switch self {
        case .countryCapitals: return "Capitals Quiz"
        case .usStateCapitals: return "US States Quiz"
        case .countryFlags: return "Flags Quiz"
        }
    }
    
    var subtitle: String {
        switch self {
        case .countryCapitals: return "Test your geography knowledge!"
        case .usStateCapitals: return "Master all 50 state capitals!"
        case .countryFlags: return "Identify country flags!"
        }
    }
    
    var emoji: String {
        switch self {
        case .countryCapitals: return "🌍"
        case .usStateCapitals: return "🇺🇸"
        case .countryFlags: return "🚩"
        }
    }
    
    var questionFormat: String {
        switch self {
        case .countryCapitals: return "What is the capital of"
        case .usStateCapitals: return "What is the capital of"
        case .countryFlags: return "Which country has this flag?"
        }
    }
    
    var items: [QuizItem] {
        switch self {
        case .countryCapitals: return CountriesData.capitalQuizItems
        case .usStateCapitals: return StatesData.capitalQuizItems
        case .countryFlags: return []
        }
    }

    /// The values `QuizItem.category` takes in this mode, in picker order.
    var categories: [String] {
        switch self {
        case .countryCapitals, .countryFlags: return Continent.allCases.map(\.rawValue)
        case .usStateCapitals: return USRegion.allCases.map(\.rawValue)
        }
    }

    /// Picker label for "no category filter".
    var allCategoriesLabel: String {
        switch self {
        case .countryCapitals, .countryFlags: return "All Continents"
        case .usStateCapitals: return "All Regions"
        }
    }

    /// Plural noun for the items, e.g. the Stats tab segment and search placeholder.
    var itemsLabel: String {
        switch self {
        case .countryCapitals, .countryFlags: return "Countries"
        case .usStateCapitals: return "States"
        }
    }

    func categoryEmoji(_ category: String?) -> String {
        switch self {
        case .countryCapitals, .countryFlags:
            return category.flatMap { Continent(rawValue: $0)?.emoji } ?? "🌎"
        case .usStateCapitals:
            return category.flatMap { USRegion(rawValue: $0)?.emoji } ?? "🇺🇸"
        }
    }

    var isImplemented: Bool {
        switch self {
        case .countryCapitals: return true
        case .usStateCapitals: return true
        case .countryFlags: return false
        }
    }
}
