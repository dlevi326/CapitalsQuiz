//
//  HomeView.swift
//  CapitalsQuiz
//
//  Created on 12/25/25.
//

import SwiftUI

struct HomeView: View {
    let quizManager: QuizManager
    let statsManager: StatsManager
    let quizType: QuizType
    @State private var showingStats = false
    @State private var showingResetAlert = false
    @AppStorage private var storedCategory: String?
    @State private var globeScale: CGFloat = 1.0
    @State private var buttonPressed: String? = nil
    
    init(quizManager: QuizManager, statsManager: StatsManager, quizType: QuizType) {
        self.quizManager = quizManager
        self.statsManager = statsManager
        self.quizType = quizType
        // Keyed by case name, not rawValue: rawValue is display text and may be reworded.
        _storedCategory = AppStorage("selectedCategory.\(quizType)")
    }

    // A saved category can outlive the data (renamed or removed), so fall back to "All".
    private var selectedCategory: String? {
        get { storedCategory.flatMap { quizType.categories.contains($0) ? $0 : nil } }
        nonmutating set { storedCategory = newValue }
    }

    private var questionCount: Int {
        let availableItems = if let selectedCategory {
            quizType.items.filter { $0.category == selectedCategory }
        } else {
            quizType.items
        }
        return min(10, max(5, availableItems.count))
    }

    private var typeStats: QuizTypeStats? {
        statsManager.stats[quizType]
    }
    
    var body: some View {
        ZStack {
            // Background gradient
            Theme.Gradients.backgroundTop
                .ignoresSafeArea()
                
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    // Header with animated globe
                    VStack(spacing: Theme.Spacing.md) {
                        Text(quizType.emoji)
                            .font(.system(size: 100))
                            .scaleEffect(globeScale)
                            .shadow(
                                color: Theme.Colors.primaryBlue.opacity(0.3),
                                radius: 20,
                                x: 0,
                                y: 10
                            )
                            .onAppear {
                                withAnimation(
                                    .spring(response: 0.6, dampingFraction: 0.7)
                                ) {
                                    globeScale = 1.05
                                }
                            }
                            
                        Text(quizType.title)
                            .font(Theme.Typography.heroTitle)
                            .foregroundStyle(Theme.Gradients.primary)
                            
                        Text(quizType.subtitle)
                            .font(Theme.Typography.callout)
                            .foregroundStyle(Theme.Colors.textSecondary)
                    }
                    .padding(.top, Theme.Spacing.xl)
                        
                    // Stats Overview Card
                    VStack(spacing: Theme.Spacing.md) {
                        HStack {
                            Text("Your Progress")
                                .font(Theme.Typography.title3)
                                .foregroundStyle(Theme.Gradients.primary)
                            Spacer()
                            Text("✨")
                                .font(.title)
                        }
                            
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: Theme.Spacing.md) {
                            StatCard(
                                icon: "checkmark.circle.fill",
                                label: "Answered",
                                value: "\(typeStats?.totalQuestions ?? 0)",
                                gradient: Theme.Gradients.primary
                            )
                                
                            StatCard(
                                icon: "target",
                                label: "Accuracy",
                                value: String(format: "%.1f%%", (typeStats?.accuracy ?? 0) * 100),
                                gradient: Theme.Gradients.success
                            )
                                
                            StatCard(
                                icon: "flame.fill",
                                label: "Current Streak",
                                value: "\(typeStats?.currentStreak ?? 0)",
                                gradient: Theme.Gradients.warning
                            )
                                
                            StatCard(
                                icon: "trophy.fill",
                                label: "Best Streak",
                                value: "\(typeStats?.longestStreak ?? 0)",
                                gradient: Theme.Gradients.celebration
                            )
                        }
                    }
                    .padding(Theme.Spacing.lg)
                    .gradientCardStyle(gradient: Theme.Gradients.quizCard)
                    .padding(.horizontal)
                        
                    // Category Filter Card
                    VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                        HStack {
                            Text("Select Region")
                                .font(Theme.Typography.title3)
                                .foregroundStyle(Theme.Gradients.primary)
                            Spacer()
                            Text(quizType.categoryEmoji(selectedCategory))
                                .font(.title)
                        }
                            
                        Picker("Region", selection: Binding(get: { selectedCategory }, set: { selectedCategory = $0 })) {
                            Text("\(quizType.categoryEmoji(nil)) \(quizType.allCategoriesLabel)").tag(nil as String?)
                            ForEach(quizType.categories, id: \.self) { category in
                                Text("\(quizType.categoryEmoji(category)) \(category)").tag(category as String?)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(Theme.Colors.primaryPurple)
                            
                        HStack {
                            Image(systemName: "questionmark.circle.fill")
                                .foregroundStyle(Theme.Gradients.primary)
                            Text("\(questionCount) questions available")
                                .font(Theme.Typography.caption)
                                .foregroundStyle(Theme.Colors.textSecondary)
                        }
                    }
                    .padding(Theme.Spacing.lg)
                    .cardStyle()
                    .padding(.horizontal)
                        
                    // Action Buttons
                    VStack(spacing: Theme.Spacing.md) {
                        Button {
                            buttonPressed = "start"
                            withAnimation(Theme.Animation.bouncy) {
                                buttonPressed = nil
                            }
                            Task {
                                try? await Task.sleep(for: .seconds(0.1))
                                quizManager.startQuiz(questionCount: questionCount, category: selectedCategory)
                            }
                        } label: {
                            HStack {
                                Image(systemName: "play.fill")
                                Text("Start Quiz")
                            }
                            .font(Theme.Typography.title2)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(Theme.Spacing.lg)
                            .background(Theme.Gradients.primary)
                            .clipShape(.rect(cornerRadius: Theme.CornerRadius.md))
                            .shadow(
                                color: Theme.Colors.primaryBlue.opacity(0.4),
                                radius: Theme.Shadow.colored.radius,
                                x: Theme.Shadow.colored.x,
                                y: Theme.Shadow.colored.y
                            )
                        }
                        .scaleEffect(buttonPressed == "start" ? 0.95 : 1.0)
                        .sensoryFeedback(.impact, trigger: buttonPressed == "start")
                            
                        HStack(spacing: Theme.Spacing.md) {
                            Button {
                                buttonPressed = "stats"
                                withAnimation(Theme.Animation.bouncy) {
                                    buttonPressed = nil
                                }
                                showingStats = true
                            } label: {
                                VStack(spacing: Theme.Spacing.sm) {
                                    Image(systemName: "chart.bar.fill")
                                        .font(.title)
                                    Text("Statistics")
                                        .font(Theme.Typography.footnote)
                                }
                                .foregroundStyle(Theme.Gradients.primary)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .cardStyle()
                            }
                            .scaleEffect(buttonPressed == "stats" ? 0.95 : 1.0)
                            .sensoryFeedback(.impact, trigger: buttonPressed == "stats")
                                
                            Button {
                                buttonPressed = "reset"
                                withAnimation(Theme.Animation.bouncy) {
                                    buttonPressed = nil
                                }
                                showingResetAlert = true
                            } label: {
                                VStack(spacing: Theme.Spacing.sm) {
                                    Image(systemName: "arrow.counterclockwise")
                                        .font(.title)
                                    Text("Reset")
                                        .font(Theme.Typography.footnote)
                                }
                                .foregroundStyle(Theme.Gradients.error)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .cardStyle()
                            }
                            .scaleEffect(buttonPressed == "reset" ? 0.95 : 1.0)
                            .sensoryFeedback(.impact, trigger: buttonPressed == "reset")
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, Theme.Spacing.xl)
                }
            }
        }
        .sheet(isPresented: $showingStats) {
            StatsView(statsManager: statsManager, quizType: quizType)
        }
        .alert("Reset Statistics", isPresented: $showingResetAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Reset", role: .destructive) {
                statsManager.resetStats(for: quizType)
            }
        } message: {
            Text("Are you sure you want to reset your \(quizType.rawValue) statistics? This cannot be undone.")
        }
    }
}

struct StatCard: View {
    let icon: String
    let label: String
    let value: String
    let gradient: LinearGradient
    
    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Image(systemName: icon)
                .font(.title)
                .foregroundStyle(gradient)
            
            Text(value)
                .font(Theme.Typography.title)
                .fontWeight(.bold)
            
            Text(label)
                .font(Theme.Typography.caption)
                .foregroundStyle(Theme.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(.rect(cornerRadius: Theme.CornerRadius.md))
    }
}

#Preview {
    let statsManager = StatsManager()
    let quizManager = QuizManager(statsManager: statsManager, quizType: .countryCapitals)
    HomeView(quizManager: quizManager, statsManager: statsManager, quizType: .countryCapitals)
}

