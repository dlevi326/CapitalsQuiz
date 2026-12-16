//
//  StatsView.swift
//  CapitalsQuiz
//
//  Created on 12/25/25.
//

import SwiftUI

struct StatsView: View {
    let statsManager: StatsManager
    @Environment(\.dismiss) private var dismiss
    @Environment(\.isPresented) private var isPresented
    @State private var selectedTab = 0
    @State private var selectedQuizType: QuizType

    init(statsManager: StatsManager, quizType: QuizType = .countryCapitals) {
        self.statsManager = statsManager
        _selectedQuizType = State(initialValue: quizType)
    }
    
    var body: some View {
        ZStack {
            Theme.Gradients.backgroundTop.ignoresSafeArea()
                
            VStack(spacing: 0) {
                // Header with gradient text
                HStack {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text("Statistics")
                            .font(Theme.Typography.largeTitle)
                            .foregroundStyle(Theme.Gradients.primary)
                        Text("Track your progress")
                            .font(Theme.Typography.caption)
                            .foregroundStyle(Theme.Colors.textSecondary)
                    }
                    Spacer()
                    // Also shown as the root of the Stats tab, where there is nothing to dismiss.
                    if isPresented {
                        Button("Done") {
                            dismiss()
                        }
                        .font(Theme.Typography.headline)
                        .foregroundStyle(Theme.Gradients.primary)
                    }
                }
                .padding()
                    
                // Quiz Type Picker
                Picker("Quiz Type", selection: $selectedQuizType.animation(Theme.Animation.smooth)) {
                    ForEach(QuizType.allCases) { type in
                        Text("\(type.emoji) \(type.tabLabel)")
                            .tag(type)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.bottom, Theme.Spacing.xs)
                    
                // Animated Tab Picker
                Picker("Stats View", selection: $selectedTab.animation(Theme.Animation.smooth)) {
                    Label("Overview", systemImage: "chart.bar.fill").tag(0)
                    Label(selectedQuizType.itemsLabel, systemImage: selectedQuizType.tabIcon).tag(1)
                    Label("History", systemImage: "clock.fill").tag(2)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.bottom, Theme.Spacing.sm)
                    
                // Content with smooth transitions
                Group {
                    switch selectedTab {
                    case 1: ItemsTab(statsManager: statsManager, quizType: selectedQuizType)
                    case 2: HistoryTab(statsManager: statsManager, quizType: selectedQuizType)
                    default: OverviewTab(statsManager: statsManager, quizType: selectedQuizType)
                    }
                }
                // Category filters are per mode ("Europe" means nothing for states), so start fresh.
                .id(selectedQuizType)
                .frame(maxHeight: .infinity, alignment: .top)
            }
        }
    }
}

struct OverviewTab: View {
    let statsManager: StatsManager
    let quizType: QuizType
    @State private var selectedCategory: String? = nil
    
    private var typeStats: QuizTypeStats? {
        statsManager.stats[quizType]
    }
    
    private var filteredStats: (questions: Int, correct: Int, accuracy: Double) {
        guard let typeStats = typeStats else {
            return (0, 0, 0.0)
        }
        
        if let selectedCategory {
            if let cStats = typeStats.categoryStats[selectedCategory] {
                return (cStats.questionsAnswered, cStats.correctAnswers, cStats.accuracy)
            }
            return (0, 0, 0.0)
        } else {
            return (typeStats.totalQuestions, typeStats.totalCorrect, typeStats.accuracy)
        }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                // Category Filter Card
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    HStack {
                        Text("Filter by Region")
                            .font(Theme.Typography.headline)
                            .foregroundStyle(Theme.Gradients.primary)
                        Spacer()
                        Text(quizType.categoryEmoji(selectedCategory))
                            .font(.title2)
                    }
                    
                    Picker("Region", selection: $selectedCategory.animation(Theme.Animation.smooth)) {
                        Text("\(quizType.categoryEmoji(nil)) \(quizType.allCategoriesLabel)").tag(nil as String?)
                        ForEach(quizType.categories, id: \.self) { category in
                            Text("\(quizType.categoryEmoji(category)) \(category)").tag(category as String?)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(Theme.Colors.primaryPurple)
                }
                .padding(Theme.Spacing.lg)
                .cardStyle()
                .padding(.horizontal)
                
                // Overall Stats
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    Text(selectedCategory.map { "\($0) Performance" } ?? "Overall Performance")
                        .font(Theme.Typography.title2)
                        .foregroundStyle(Theme.Gradients.primary)
                        .padding(.horizontal)
                    
                    VStack(spacing: Theme.Spacing.md) {
                        ModernStatsCard(
                            icon: "number",
                            gradient: Theme.Gradients.primary,
                            title: "Total Questions",
                            value: "\(filteredStats.questions)"
                        )
                        
                        ModernStatsCard(
                            icon: "checkmark.circle.fill",
                            gradient: Theme.Gradients.success,
                            title: "Correct Answers",
                            value: "\(filteredStats.correct)"
                        )
                        
                        ModernStatsCard(
                            icon: "target",
                            gradient: LinearGradient(colors: [Theme.Colors.primaryPurple, Theme.Colors.accentPink], startPoint: .leading, endPoint: .trailing),
                            title: "Accuracy",
                            value: String(format: "%.1f%%", filteredStats.accuracy * 100)
                        )
                        
                        if selectedCategory == nil {
                            ModernStatsCard(
                                icon: "flame.fill",
                                gradient: Theme.Gradients.warning,
                                title: "Current Streak",
                                value: "\(typeStats?.currentStreak ?? 0)"
                            )
                            
                            ModernStatsCard(
                                icon: "trophy.fill",
                                gradient: LinearGradient(colors: [Theme.Colors.accentYellow, Theme.Colors.warningOrange], startPoint: .leading, endPoint: .trailing),
                                title: "Best Streak",
                                value: "\(typeStats?.longestStreak ?? 0)"
                            )
                        }
                    }
                    .padding(.horizontal)
                }
                
                // Learning Progress
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    Text("Learning Progress")
                        .font(Theme.Typography.title2)
                        .foregroundStyle(Theme.Gradients.primary)
                        .padding(.horizontal)
                    
                    let filteredItems = selectedCategory == nil ? quizType.items : quizType.items.filter { $0.category == selectedCategory }
                    let seenStats = filteredItems.compactMap { typeStats?.itemStats[$0.id] }
                    let masteredCount = seenStats.filter { $0.accuracy >= 0.8 && $0.timesAsked >= 3 }.count
                    
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: Theme.Spacing.md) {
                        ProgressCard(icon: quizType.tabIcon, gradient: Theme.Gradients.primary, title: "Total", value: "\(filteredItems.count)")
                        ProgressCard(icon: "eye.fill", gradient: Theme.Gradients.success, title: "Seen", value: "\(seenStats.count)")
                        ProgressCard(icon: "star.fill", gradient: LinearGradient(colors: [Theme.Colors.accentYellow, Theme.Colors.warningOrange], startPoint: .topLeading, endPoint: .bottomTrailing), title: "Mastered", value: "\(masteredCount)")
                    }
                    .padding(.horizontal)
                }
            }
            .padding(.vertical)
        }
    }
    
}

struct ItemsTab: View {
    let statsManager: StatsManager
    let quizType: QuizType
    @State private var searchText = ""
    @State private var sortOrder = SortOrder.accuracy
    @State private var selectedCategory: String? = nil
    
    enum SortOrder {
        case accuracy, name, timesAsked
    }
    
    private var typeStats: QuizTypeStats? {
        statsManager.stats[quizType]
    }
    
    var sortedItems: [(item: QuizItem, stats: ItemStats?)] {
        let categoryFiltered = selectedCategory == nil ? quizType.items : quizType.items.filter { $0.category == selectedCategory }
        
        let allItemsWithStats = categoryFiltered.map { item in
            (item: item, stats: typeStats?.itemStats[item.id])
        }
        
        let filtered = searchText.isEmpty ? allItemsWithStats : allItemsWithStats.filter {
            $0.item.prompt.localizedCaseInsensitiveContains(searchText) ||
            $0.item.answer.localizedCaseInsensitiveContains(searchText)
        }
        
        return filtered.sorted { item1, item2 in
            switch sortOrder {
            case .accuracy:
                let acc1 = item1.stats?.accuracy ?? 0
                let acc2 = item2.stats?.accuracy ?? 0
                return acc1 < acc2
            case .name:
                return item1.item.prompt < item2.item.prompt
            case .timesAsked:
                let times1 = item1.stats?.timesAsked ?? 0
                let times2 = item2.stats?.timesAsked ?? 0
                return times1 > times2
            }
        }
    }
    
    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            // Filters Card
            VStack(spacing: Theme.Spacing.md) {
                Picker("Region", selection: $selectedCategory.animation(Theme.Animation.smooth)) {
                    Text("\(quizType.categoryEmoji(nil)) \(quizType.allCategoriesLabel)").tag(nil as String?)
                    ForEach(quizType.categories, id: \.self) { category in
                        Text("\(quizType.categoryEmoji(category)) \(category)").tag(category as String?)
                    }
                }
                .pickerStyle(.menu)
                .tint(Theme.Colors.primaryPurple)
                
                // Sort Picker
                Picker("Sort By", selection: $sortOrder.animation(Theme.Animation.smooth)) {
                    Text("Accuracy").tag(SortOrder.accuracy)
                    Text("Name").tag(SortOrder.name)
                    Text("Times Asked").tag(SortOrder.timesAsked)
                }
                .pickerStyle(.segmented)

                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(Theme.Colors.textSecondary)
                    TextField("Search \(quizType.itemsLabel.lowercased()) or capitals", text: $searchText)
                        .autocorrectionDisabled()
                    if !searchText.isEmpty {
                        Button {
                            searchText = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(Theme.Colors.textSecondary)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Clear search")
                    }
                }
                .padding(Theme.Spacing.sm)
                .background(.ultraThinMaterial)
                .clipShape(.rect(cornerRadius: Theme.CornerRadius.sm))
            }
            .padding(.horizontal)
            .padding(.top, Theme.Spacing.sm)
            
            List {
                ForEach(sortedItems, id: \.item.id) { entry in
                    ItemStatsRow(item: entry.item, stats: entry.stats)
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                }
            }
            .listStyle(.plain)
        }
    }
    
}

struct ItemStatsRow: View {
    let item: QuizItem
    let stats: ItemStats?
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(item.prompt)
                        .font(Theme.Typography.headline)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                    
                    Text(item.answer)
                        .font(Theme.Typography.subheadline)
                        .foregroundStyle(Theme.Colors.textSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                }
                
                Spacer()
                
                if let stats = stats {
                    if stats.accuracy >= 0.8 && stats.timesAsked >= 3 {
                        Text("✨")
                            .font(.title2)
                    }
                }
            }
            
            if let stats = stats {
                HStack(spacing: Theme.Spacing.md) {
                    HStack(spacing: 4) {
                        Image(systemName: "number")
                            .font(.caption)
                        Text("\(stats.timesAsked)")
                            .font(Theme.Typography.caption)
                    }
                    .foregroundStyle(Theme.Gradients.primary)
                    
                    HStack(spacing: 4) {
                        Image(systemName: "target")
                            .font(.caption)
                        Text(String(format: "%.0f%%", stats.accuracy * 100))
                            .font(Theme.Typography.caption)
                    }
                    .foregroundStyle(stats.accuracy >= 0.8 ? Theme.Gradients.success : stats.accuracy >= 0.5 ? Theme.Gradients.warning : Theme.Gradients.error)
                }
            } else {
                Text("Not yet asked")
                    .font(Theme.Typography.caption)
                    .foregroundStyle(Theme.Colors.textSecondary)
            }
        }
        .padding(Theme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
        .padding(.horizontal, Theme.Spacing.sm)
        .padding(.vertical, Theme.Spacing.xs)
    }
}

struct HistoryTab: View {
    let statsManager: StatsManager
    let quizType: QuizType
    @State private var emptyStateScale: CGFloat = 0.8
    
    private var typeStats: QuizTypeStats? {
        statsManager.stats[quizType]
    }
    
    private var quizHistory: [QuizHistoryEntry] {
        typeStats?.quizHistory ?? []
    }
    
    var body: some View {
        Group {
            if quizHistory.isEmpty {
                VStack(spacing: Theme.Spacing.lg) {
                    Spacer()
                    
                    Text("📚")
                        .font(.system(size: 100))
                        .scaleEffect(emptyStateScale)
                        .onAppear {
                            withAnimation(
                                .spring(response: 0.6, dampingFraction: 0.5)
                                .repeatForever(autoreverses: true)
                            ) {
                                emptyStateScale = 1.0
                            }
                        }
                    
                    VStack(spacing: Theme.Spacing.sm) {
                        Text("No Quiz History Yet")
                            .font(Theme.Typography.title)
                            .foregroundStyle(Theme.Gradients.primary)
                        
                        Text("Complete a quiz to see your history here!")
                            .font(Theme.Typography.callout)
                            .foregroundStyle(Theme.Colors.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                    
                    Spacer()
                }
                .padding()
            } else {
                List {
                    ForEach(quizHistory.reversed()) { entry in
                        ModernHistoryRow(entry: entry, quizType: quizType)
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                    }
                }
                .listStyle(.plain)
            }
        }
    }
}

struct ModernHistoryRow: View {
    let entry: QuizHistoryEntry
    let quizType: QuizType
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(entry.date, style: .date)
                        .font(Theme.Typography.headline)
                    Text(entry.date, style: .time)
                        .font(Theme.Typography.caption)
                        .foregroundStyle(Theme.Colors.textSecondary)
                }
                
                Spacer()
                
                if let category = entry.category {
                    Text(quizType.categoryEmoji(category))
                        .font(.title2)
                }
            }
            
            HStack(spacing: Theme.Spacing.md) {
                HStack(spacing: 4) {
                    Image(systemName: "checkmark.circle.fill")
                    Text("\(entry.correctCount)/\(entry.questionsCount)")
                        .font(Theme.Typography.caption)
                }
                .foregroundStyle(Theme.Gradients.success)
                
                HStack(spacing: 4) {
                    Image(systemName: "target")
                    Text(String(format: "%.0f%%", entry.accuracy * 100))
                        .font(Theme.Typography.caption)
                }
                .foregroundStyle(Theme.Gradients.primary)
                
                HStack(spacing: 4) {
                    Image(systemName: "clock")
                    Text(formatDuration(entry.duration))
                        .font(Theme.Typography.caption)
                }
                .foregroundStyle(Theme.Gradients.warning)
            }
        }
        .padding(Theme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
        .padding(.horizontal, Theme.Spacing.sm)
        .padding(.vertical, Theme.Spacing.xs)
    }
    
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        if minutes > 0 {
            return "\(minutes)m \(seconds)s"
        } else {
            return "\(seconds)s"
        }
    }
}

struct ModernStatsCard: View {
    let icon: String
    let gradient: LinearGradient
    let title: String
    let value: String
    
    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(systemName: icon)
                .font(.title)
                .foregroundStyle(gradient)
                .frame(width: 50)
            
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(title)
                    .font(Theme.Typography.subheadline)
                    .foregroundStyle(Theme.Colors.textSecondary)
                Text(value)
                    .font(Theme.Typography.title2)
                    .fontWeight(.bold)
            }
            
            Spacer()
        }
        .padding(Theme.Spacing.lg)
        .gradientCardStyle(gradient: Theme.Gradients.quizCard)
    }
}

struct ProgressCard: View {
    let icon: String
    let gradient: LinearGradient
    let title: String
    let value: String
    
    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Image(systemName: icon)
                .font(.system(size: 40))
                .foregroundStyle(gradient)
            
            VStack(spacing: Theme.Spacing.xs) {
                Text(value)
                    .font(Theme.Typography.title)
                    .fontWeight(.bold)
                
                Text(title)
                    .font(Theme.Typography.caption)
                    .foregroundStyle(Theme.Colors.textSecondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(Theme.Spacing.lg)
        .gradientCardStyle(gradient: Theme.Gradients.quizCard)
    }
}

#Preview {
    let statsManager = StatsManager()
    return StatsView(statsManager: statsManager)
}
