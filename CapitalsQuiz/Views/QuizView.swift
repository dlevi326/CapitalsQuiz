//
//  QuizView.swift
//  CapitalsQuiz
//
//  Created on 12/25/25.
//

import SwiftUI

struct QuizView: View {
    let quizManager: QuizManager
    @State private var selectedAnswer: String?
    @State private var showingFeedback = false
    @State private var isCorrect = false
    @State private var showingQuitAlert = false
    @State private var questionScale: CGFloat = 1.0
    @State private var questionOpacity: Double = 1.0
    @State private var questionOffset: CGFloat = 0

    var body: some View {
        if let session = quizManager.currentSession,
           let currentQuestion = session.currentQuestion {
            quizContent(session: session, currentQuestion: currentQuestion)
        } else {
            loadingView
        }
    }

    private var loadingView: some View {
        ZStack {
            Theme.Gradients.backgroundTop.ignoresSafeArea()
            ProgressView()
                .tint(Theme.Colors.primaryBlue)
                .scaleEffect(1.5)
        }
    }

    @ViewBuilder
    private func quizContent(session: QuizSession, currentQuestion: QuizQuestion) -> some View {
        let progress = Double(session.currentQuestionIndex) / Double(session.totalQuestions)

        NavigationStack {
            ZStack {
                // Background gradient
                Theme.Gradients.backgroundTop
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Animated Progress Bar with gradient
                    VStack(spacing: Theme.Spacing.sm) {
                        HStack {
                            HStack(spacing: 4) {
                                Image(systemName: "brain.head.profile")
                                    .foregroundStyle(Theme.Gradients.primary)
                                Text("Question \(session.currentQuestionIndex + 1) of \(session.totalQuestions)")
                                    .font(Theme.Typography.headline)
                            }

                            Spacer()

                            HStack(spacing: 4) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(Theme.Gradients.success)
                                Text("\(session.correctCount)")
                                    .font(Theme.Typography.headline)
                                    .fontWeight(.bold)
                            }
                        }

                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: Theme.CornerRadius.sm)
                                    .fill(Color.gray.opacity(0.2))
                                    .frame(height: 8)

                                RoundedRectangle(cornerRadius: Theme.CornerRadius.sm)
                                    .fill(Theme.Gradients.primary)
                                    .frame(width: geo.size.width * progress, height: 8)
                                    .animation(Theme.Animation.smooth, value: progress)
                            }
                        }
                        .frame(height: 8)
                    }
                    .padding()
                    .cardStyle()
                    .padding(.horizontal)
                    .padding(.top, Theme.Spacing.sm)

                    ScrollView {
                        VStack(spacing: Theme.Spacing.lg) {
                            // Question Card with animation
                            VStack(spacing: Theme.Spacing.sm) {
                                Text(quizManager.quizType.emoji)
                                    .font(.system(size: 35))
                                    .scaleEffect(questionScale)

                                Text(currentQuestion.questionFormat)
                                    .font(Theme.Typography.title3)
                                    .foregroundStyle(Theme.Colors.textSecondary)

                                Text(currentQuestion.item.prompt)
                                    .font(Theme.Typography.title2)
                                    .foregroundStyle(Theme.Gradients.primary)
                                    .multilineTextAlignment(.center)
                                    .lineLimit(2)
                                    .minimumScaleFactor(0.6)
                                    .padding(.horizontal)
                            }
                            .padding(Theme.Spacing.md)
                            .frame(maxWidth: .infinity)
                            .gradientCardStyle(gradient: Theme.Gradients.quizCard)
                            .padding(.horizontal)
                            .scaleEffect(questionScale)
                            .opacity(questionOpacity)
                            .offset(x: questionOffset)
                            .id(currentQuestion.item.id)
                            .transition(.asymmetric(
                                insertion: .scale.combined(with: .opacity),
                                removal: .scale.combined(with: .opacity)
                            ))
                            .padding(.top, Theme.Spacing.md)

                            // Answer Options with bounce animations
                            VStack(spacing: Theme.Spacing.sm) {
                                ForEach(Array(currentQuestion.options.enumerated()), id: \.element) { index, option in
                                    AnswerButton(
                                        text: option,
                                        isSelected: selectedAnswer == option,
                                        isCorrect: showingFeedback && option == currentQuestion.correctAnswer,
                                        isWrong: showingFeedback && selectedAnswer == option && option != currentQuestion.correctAnswer,
                                        isDisabled: showingFeedback
                                    ) {
                                        selectAnswer(option)
                                    }
                                    .transition(.scale.combined(with: .opacity))
                                    .animation(
                                        Theme.Animation.bouncy.delay(Double(index) * 0.05),
                                        value: currentQuestion.item.id
                                    )
                                }
                            }
                            .padding(.horizontal)
                            .allowsHitTesting(!showingFeedback)

                            // Next Button with gradient
                            if showingFeedback {
                                Button {
                                    nextQuestion()
                                } label: {
                                    HStack {
                                        Text(session.currentQuestionIndex + 1 < session.totalQuestions ? "Next Question" : "Finish Quiz")
                                        Image(systemName: session.currentQuestionIndex + 1 < session.totalQuestions ? "arrow.right" : "flag.checkered")
                                    }
                                    .font(Theme.Typography.headline)
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(Theme.Spacing.md)
                                    .background(isCorrect ? Theme.Gradients.success : Theme.Gradients.primary)
                                    .clipShape(.rect(cornerRadius: Theme.CornerRadius.md))
                                    .shadow(
                                        color: (isCorrect ? Theme.Colors.successGreen : Theme.Colors.primaryBlue).opacity(0.4),
                                        radius: Theme.Shadow.colored.radius,
                                        x: Theme.Shadow.colored.x,
                                        y: Theme.Shadow.colored.y
                                    )
                                }
                                .padding(.horizontal)
                                .padding(.top, Theme.Spacing.md)
                                .padding(.bottom, Theme.Spacing.lg)
                                .transition(.move(edge: .bottom).combined(with: .opacity))
                            }
                        }
                    }
                }
                #if !os(macOS)
                .navigationBarTitleDisplayMode(.inline)
                #endif
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Button {
                            showingQuitAlert = true
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "xmark.circle.fill")
                                Text("Quit")
                            }
                            .foregroundStyle(Theme.Gradients.error)
                        }
                    }
                }
                .alert("Quit Quiz?", isPresented: $showingQuitAlert) {
                    Button("Cancel", role: .cancel) {}
                    Button("Quit", role: .destructive) {
                        quizManager.quitQuiz()
                    }
                } message: {
                    Text("Your progress will not be saved.")
                }
            }
        }
    }

    private func selectAnswer(_ answer: String) {
        guard let session = quizManager.currentSession,
              let currentQuestion = session.currentQuestion else { return }
        guard !showingFeedback else { return }

        selectedAnswer = answer
        isCorrect = answer == currentQuestion.correctAnswer

        // Bounce animation for question card
        withAnimation(Theme.Animation.bouncy) {
            questionScale = 1.05
        }
        withAnimation(Theme.Animation.bouncy.delay(0.1)) {
            questionScale = 1.0
        }

        withAnimation(Theme.Animation.smooth) {
            showingFeedback = true
        }
    }

    private func nextQuestion() {
        guard let answer = selectedAnswer else { return }

        // Animate question out
        withAnimation(Theme.Animation.quick) {
            questionOffset = -50
            questionOpacity = 0
        }

        // Reset state and submit answer after the exit animation
        Task {
            try? await Task.sleep(for: .seconds(0.2))
            selectedAnswer = nil
            showingFeedback = false
            questionOffset = 50

            quizManager.submitAnswer(answer)

            // Animate question in
            withAnimation(Theme.Animation.smooth) {
                questionOffset = 0
                questionOpacity = 1
            }
        }
    }
}

struct AnswerButton: View {
    let text: String
    let isSelected: Bool
    let isCorrect: Bool
    let isWrong: Bool
    let isDisabled: Bool
    let action: () -> Void
    @State private var isPressed = false

    var backgroundColor: LinearGradient {
        if isCorrect {
            return Theme.Gradients.success
        } else if isWrong {
            return Theme.Gradients.error
        } else {
            return LinearGradient(
                colors: [Color.clear],
                startPoint: .leading,
                endPoint: .trailing
            )
        }
    }

    var body: some View {
        Button(action: {
            isPressed = true
            withAnimation(Theme.Animation.bouncy) {
                isPressed = false
            }
            action()
        }) {
            HStack {
                Text(text)
                    .font(Theme.Typography.title3)
                    .multilineTextAlignment(.leading)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Spacer()

                if isCorrect {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.white)
                        .font(.title2)
                        .transition(.scale.combined(with: .opacity))
                } else if isWrong {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.white)
                        .font(.title2)
                        .transition(.scale.combined(with: .opacity))
                } else if isSelected {
                    Image(systemName: "circle.fill")
                        .foregroundStyle(Theme.Colors.primaryBlue)
                        .font(.title3)
                }
            }
            .padding(Theme.Spacing.lg)
            .frame(maxWidth: .infinity)
            .background(
                ZStack {
                    if isCorrect || isWrong {
                        backgroundColor
                    } else {
                        Color.clear.background(.ultraThinMaterial)
                    }
                }
            )
            .foregroundStyle(isCorrect || isWrong ? .white : Theme.Colors.textPrimary)
            .clipShape(.rect(cornerRadius: Theme.CornerRadius.md))
            .overlay(
                RoundedRectangle(cornerRadius: Theme.CornerRadius.md)
                    .stroke(
                        isSelected ? Theme.Gradients.primary : LinearGradient(colors: [.clear], startPoint: .leading, endPoint: .trailing),
                        lineWidth: 2
                    )
            )
            .shadow(
                color: isCorrect ? Theme.Colors.successGreen.opacity(0.3) :
                       isWrong ? Theme.Colors.errorRed.opacity(0.3) :
                       Theme.Shadow.sm.color,
                radius: isCorrect || isWrong ? Theme.Shadow.md.radius : Theme.Shadow.sm.radius,
                x: 0,
                y: isCorrect || isWrong ? Theme.Shadow.md.y : Theme.Shadow.sm.y
            )
        }
        .disabled(isDisabled)
        .scaleEffect(isPressed ? 0.97 : 1.0)
        .animation(Theme.Animation.bouncy, value: isCorrect)
        .animation(Theme.Animation.bouncy, value: isWrong)
        .animation(Theme.Animation.bouncy, value: isPressed)
        // isCorrect also marks the revealed answer after a wrong pick, so only the tapped
        // button plays success. The closure ignores the flip back to false on Next.
        .sensoryFeedback(.success, trigger: isCorrect && isSelected) { _, new in new }
        .sensoryFeedback(.error, trigger: isWrong) { _, new in new }
        .sensoryFeedback(.impact(weight: .light), trigger: isPressed)
    }
}

#Preview {
    let statsManager = StatsManager()
    let quizManager = QuizManager(statsManager: statsManager)
    quizManager.startQuiz(questionCount: 5)
    return QuizView(quizManager: quizManager)
}
