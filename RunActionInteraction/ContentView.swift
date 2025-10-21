import SwiftUI
import Combine

struct ContentView: View {
    @StateObject private var viewModel = RunActionViewModel()

    private var isRunning: Bool { viewModel.appState == .running }
    private var isSuccess: Bool { viewModel.appState == .success }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 26)
                .foregroundStyle(isSuccess ? .green.opacity(0.1) : .gray.opacity(isRunning ? 0 : 0.1))
                .frame(
                    maxWidth: !isRunning ? 160 : .infinity,
                    maxHeight: 60
                )
                .overlay(
                    HStack {
                        Group {
                            if !isRunning {
                                Image(systemName: isSuccess ? "checkmark.seal.fill" : "bolt.fill")
                                    .scaleEffect(1.2)
                                Text(viewModel.baseLabels[viewModel.dashPhaseIndex])
                                    .contentTransition(.numericText())
                                    .transition(
                                        .asymmetric(
                                            insertion: .opacity,
                                            removal: .scale(scale: 1.2)
                                                .combined(with: .opacity)
                                        )
                                    )
                            } else {
                                Image(systemName: viewModel.stepImages[viewModel.labelIndex])
                                    .scaleEffect(1.2)
                                    .id(viewModel.stepImages[viewModel.labelIndex])
                                    .onAppear {
                                        viewModel.toggleGiggleRepeating()
                                    }
                                    .onChange(of: viewModel.labelIndex) { _ in
                                        viewModel.toggleGiggleRepeating()
                                    }
                                    .offset(y: viewModel.giggle ? 0.7 : -0.7)

                                Text(viewModel.stepLabels[viewModel.labelIndex])
                                    .contentTransition(.numericText())
                                    .transition(.opacity)
                            }
                        }
                        .foregroundStyle(isSuccess ? .green : .black)
                        .transition(.identity)
                        .fontWeight(.bold)
                        .onTapGesture {
                            viewModel.start()
                        }

                        if isRunning {
                            Spacer()
                            Button {
                                viewModel.cancel()
                            } label: {
                                Image(systemName: "xmark")
                                    .padding(6)
                                    .font(.caption.weight(.black))
                                    .foregroundColor(.white)
                                    .background(.quaternary)
                                    .clipShape(.circle)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, isRunning ? 0 : 0)
                )
                .padding(.horizontal)

            RoundedRectangle(cornerRadius: 28)
                .stroke(
                    style: StrokeStyle(
                        lineWidth: 2.5,
                        lineCap: .round,
                        dash: [10, 10],
                        dashPhase: viewModel.progressCount * -50
                    )
                )
                .foregroundStyle(.gray.opacity(0.5))
                .frame(
                    maxWidth: viewModel.appState == .idle ? 150 : .infinity,
                    maxHeight: 60
                )
                .scaleEffect(
                    x: isRunning ? 1.0 : 0.8,
                    y: 1.0,
                    anchor: .center
                )
                .opacity(isRunning ? 1 : 0)
                .animation(.bouncy(duration: 0.45), value: isRunning)
        }
        .padding(.horizontal, 40)
    }
}

#Preview {
    ContentView()
}
