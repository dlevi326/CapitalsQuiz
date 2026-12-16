//
//  USState.swift
//  CapitalsQuiz
//
//  Created on 12/16/26.
//

import Foundation

/// US Census Bureau regions.
enum USRegion: String, CaseIterable, Identifiable {
    case northeast = "Northeast"
    case midwest = "Midwest"
    case south = "South"
    case west = "West"

    var id: String { rawValue }

    var emoji: String {
        switch self {
        case .northeast: return "🗽"
        case .midwest: return "🌽"
        case .south: return "🌴"
        case .west: return "🏔️"
        }
    }
}

struct USState: Identifiable, Hashable {
    let name: String
    let capital: String
    let region: USRegion

    var id: String { name }

    var capitalQuizItem: QuizItem {
        QuizItem(id: id, prompt: name, answer: capital, category: region.rawValue)
    }
}

struct StatesData {
    static let capitalQuizItems = allStates.map(\.capitalQuizItem)

    static let allStates: [USState] = [
        // Northeast
        USState(name: "Connecticut", capital: "Hartford", region: .northeast),
        USState(name: "Maine", capital: "Augusta", region: .northeast),
        USState(name: "Massachusetts", capital: "Boston", region: .northeast),
        USState(name: "New Hampshire", capital: "Concord", region: .northeast),
        USState(name: "New Jersey", capital: "Trenton", region: .northeast),
        USState(name: "New York", capital: "Albany", region: .northeast),
        USState(name: "Pennsylvania", capital: "Harrisburg", region: .northeast),
        USState(name: "Rhode Island", capital: "Providence", region: .northeast),
        USState(name: "Vermont", capital: "Montpelier", region: .northeast),

        // Midwest
        USState(name: "Illinois", capital: "Springfield", region: .midwest),
        USState(name: "Indiana", capital: "Indianapolis", region: .midwest),
        USState(name: "Iowa", capital: "Des Moines", region: .midwest),
        USState(name: "Kansas", capital: "Topeka", region: .midwest),
        USState(name: "Michigan", capital: "Lansing", region: .midwest),
        USState(name: "Minnesota", capital: "Saint Paul", region: .midwest),
        USState(name: "Missouri", capital: "Jefferson City", region: .midwest),
        USState(name: "Nebraska", capital: "Lincoln", region: .midwest),
        USState(name: "North Dakota", capital: "Bismarck", region: .midwest),
        USState(name: "Ohio", capital: "Columbus", region: .midwest),
        USState(name: "South Dakota", capital: "Pierre", region: .midwest),
        USState(name: "Wisconsin", capital: "Madison", region: .midwest),

        // South
        USState(name: "Alabama", capital: "Montgomery", region: .south),
        USState(name: "Arkansas", capital: "Little Rock", region: .south),
        USState(name: "Delaware", capital: "Dover", region: .south),
        USState(name: "Florida", capital: "Tallahassee", region: .south),
        USState(name: "Georgia", capital: "Atlanta", region: .south),
        USState(name: "Kentucky", capital: "Frankfort", region: .south),
        USState(name: "Louisiana", capital: "Baton Rouge", region: .south),
        USState(name: "Maryland", capital: "Annapolis", region: .south),
        USState(name: "Mississippi", capital: "Jackson", region: .south),
        USState(name: "North Carolina", capital: "Raleigh", region: .south),
        USState(name: "Oklahoma", capital: "Oklahoma City", region: .south),
        USState(name: "South Carolina", capital: "Columbia", region: .south),
        USState(name: "Tennessee", capital: "Nashville", region: .south),
        USState(name: "Texas", capital: "Austin", region: .south),
        USState(name: "Virginia", capital: "Richmond", region: .south),
        USState(name: "West Virginia", capital: "Charleston", region: .south),

        // West
        USState(name: "Alaska", capital: "Juneau", region: .west),
        USState(name: "Arizona", capital: "Phoenix", region: .west),
        USState(name: "California", capital: "Sacramento", region: .west),
        USState(name: "Colorado", capital: "Denver", region: .west),
        USState(name: "Hawaii", capital: "Honolulu", region: .west),
        USState(name: "Idaho", capital: "Boise", region: .west),
        USState(name: "Montana", capital: "Helena", region: .west),
        USState(name: "Nevada", capital: "Carson City", region: .west),
        USState(name: "New Mexico", capital: "Santa Fe", region: .west),
        USState(name: "Oregon", capital: "Salem", region: .west),
        USState(name: "Utah", capital: "Salt Lake City", region: .west),
        USState(name: "Washington", capital: "Olympia", region: .west),
        USState(name: "Wyoming", capital: "Cheyenne", region: .west)
    ]
}
