import Foundation
import SwiftUI
import Combine

@MainActor
final class RunActionViewModel: ObservableObject {
    enum AppState: Hashable {
        case idle
        case running
        case success
    }

    @Published var dashPhaseIndex: Int = 0
    @Published var progressCount: Double = 0
    @Published var labelIndex: Int = 0
    @Published var appState: AppState = .idle
    @Published var giggle: Bool = false

    let baseLabels = ["Run Action", "Action Done"]
    let stepLabels = [
        "Importing Survey Data", "Refining Responses", "Labelling Responses",
        "Analyzing Sentiment", "Creating Reports", "Sharing Survey Reports",
    ]
    let stepImages = [
        "tray.and.arrow.down.fill", "sparkles", "tag.fill", "timer",
        "text.page.fill", "paperplane.fill",
    ]

    private var timer: Timer?

    private func performTick(_ timer: Timer?) {
        withAnimation(.linear(duration: 1.5)) {
            if self.progressCount < 6 {
                self.progressCount += 1
            } else {
                timer?.invalidate()
                self.timer = nil
            }
        }

        withAnimation(.bouncy) {
            if self.labelIndex < self.stepLabels.count - 1 {
                self.labelIndex += 1
                self.toggleGiggleRepeating()
            } else {
                self.appState = .success
                self.dashPhaseIndex = 1
                self.timer?.invalidate()
                self.timer = nil

                // Return to idle after success
                Timer.scheduledTimer(withTimeInterval: 1.5, repeats: false) { [weak self] _ in
                    guard let self = self else { return }
                    self.appState = .idle
                    withAnimation(.bouncy) {
                        self.dashPhaseIndex = 0
                    }
                    self.giggle = false
                }
            }
        }
    }

    func start() {
        guard appState != .running else { return }
        appState = .running
        progressCount = 1
        labelIndex = 0
        dashPhaseIndex = 0
        giggle = false

        toggleGiggleRepeating()
        performTick(nil)

        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.5, repeats: true) { [weak self] timer in
            self?.performTick(timer)
        }
    }

    func cancel() {
        timer?.invalidate()
        timer = nil
        appState = .idle
        progressCount = 0
        labelIndex = 0
        dashPhaseIndex = 0
        giggle = false
    }

    func toggleGiggleRepeating() {
        withAnimation(
            .bouncy(duration: 0.5)
                .repeatForever(autoreverses: true)
        ) {
            giggle.toggle()
        }
    }

    deinit {
        timer?.invalidate()
    }
}

