//
//  ContentView.swift
//  Toast_new
//
//  Created by Pavel Korostelev on 19.05.2026.
//

import SwiftUI

struct ContentView: View {
    @State private var toastTrigger = 0
    @State private var isToastVisible = false
    @State private var hideTask: Task<Void, Never>?

    var body: some View {
        ZStack {
            Color(.systemGray6)
                .ignoresSafeArea()

            if isToastVisible {
                AnimatedCopyToast(trigger: toastTrigger)
                    .transition(.opacity)
            }

            VStack {
                Spacer()

                Button {
                    showToast()
                } label: {
                    Label("Replay", systemImage: "arrow.clockwise")
                }
                .buttonStyle(.borderedProminent)
                .padding(.bottom, 48)
            }
        }
        .onAppear {
            showToast()
        }
        .onDisappear {
            hideTask?.cancel()
        }
    }

    private func showToast() {
        hideTask?.cancel()

        withAnimation(.easeOut(duration: 0.12)) {
            isToastVisible = true
        }
        toastTrigger += 1

        hideTask = Task {
            try? await Task.sleep(nanoseconds: 2_000_000_000)

            guard !Task.isCancelled else { return }

            await MainActor.run {
                withAnimation(.easeOut(duration: 0.16)) {
                    isToastVisible = false
                }
            }
        }
    }
}

private struct AnimatedCopyToast: View {
    let trigger: Int

    var body: some View {
        GeometryReader { proxy in
            KeyframeAnimator(
                initialValue: ToastAnimationValue(),
                trigger: trigger
            ) { value in
                CopyToastCapsule(value: value)
                    .position(
                        x: proxy.size.width / 2,
                        y: value.topY + ToastMetrics.height / 2
                    )
            } keyframes: { _ in
                KeyframeTrack(\.width) {
                    LinearKeyframe(ToastMetrics.finalWidth, duration: ToastTiming.duration, timingCurve: ToastTiming.revealEaseOut)
                }

                KeyframeTrack(\.topY) {
                    LinearKeyframe(72, duration: ToastTiming.segment62, timingCurve: ToastTiming.revealEaseOut)
                    LinearKeyframe(ToastMetrics.finalTopY, duration: ToastTiming.segment38, timingCurve: ToastTiming.revealEaseOut)
                }

                KeyframeTrack(\.opacity) {
                    LinearKeyframe(0.5, duration: ToastTiming.segment18, timingCurve: ToastTiming.revealEaseOut)
                    LinearKeyframe(1.0, duration: ToastTiming.segment18, timingCurve: ToastTiming.revealEaseOut)
                    LinearKeyframe(1.0, duration: ToastTiming.segment64, timingCurve: ToastTiming.revealEaseOut)
                }

                KeyframeTrack(\.blur) {
                    LinearKeyframe(0, duration: ToastTiming.duration, timingCurve: ToastTiming.revealEaseOut)
                }

                KeyframeTrack(\.edgeMaskOpacity) {
                    LinearKeyframe(0, duration: ToastTiming.duration, timingCurve: ToastTiming.revealEaseOut)
                }
            }
        }
        .allowsHitTesting(false)
    }
}

private struct CopyToastCapsule: View {
    let value: ToastAnimationValue

    var body: some View {
        ZStack {
            Color.white

            CopyToastContent()
                .frame(
                    width: ToastMetrics.contentWidth,
                    height: ToastMetrics.contentHeight,
                    alignment: .center
                )
                .blur(radius: value.blur)

            EdgeRevealMasks(opacity: value.edgeMaskOpacity)
        }
        .frame(width: value.width, height: ToastMetrics.height)
        .clipShape(RoundedRectangle(cornerRadius: ToastMetrics.cornerRadius, style: .continuous))
        .shadow(color: .black.opacity(0.10), radius: 20, x: 0, y: 5)
        .opacity(value.opacity)
    }
}

private struct CopyToastContent: View {
    var body: some View {
        HStack(spacing: ToastMetrics.iconTextSpacing) {
            Image(systemName: "doc.on.doc.fill")
                .font(.system(size: 17, weight: .regular))
                .foregroundStyle(Color.toastText)
                .frame(width: 24, height: 24)

            Text("Номер скопирован")
                .font(.system(size: 15, weight: .regular))
                .foregroundStyle(Color.toastText)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(width: ToastMetrics.contentWidth, height: ToastMetrics.contentHeight)
    }
}

private struct EdgeRevealMasks: View {
    let opacity: Double

    var body: some View {
        HStack(spacing: 0) {
            LinearGradient(
                colors: [.white, .white.opacity(0)],
                startPoint: .leading,
                endPoint: .trailing
            )
            .frame(width: 24)

            Spacer(minLength: 0)

            LinearGradient(
                colors: [.white.opacity(0), .white],
                startPoint: .leading,
                endPoint: .trailing
            )
            .frame(width: 24)
        }
        .opacity(opacity)
    }
}

private struct ToastAnimationValue {
    var width: CGFloat = 54
    var topY: CGFloat = 66
    var opacity: Double = 0
    var blur: CGFloat = 6
    var edgeMaskOpacity: Double = 1
}

private enum ToastMetrics {
    static let referenceScreenWidth: CGFloat = 402
    static let finalWidth: CGFloat = 198
    static let height: CGFloat = 48
    static let cornerRadius: CGFloat = 24
    static let finalTopY: CGFloat = 70
    static let contentInset: CGFloat = 12
    static let contentWidth: CGFloat = finalWidth - contentInset * 2
    static let contentHeight: CGFloat = 24
    static let iconTextSpacing: CGFloat = 8
}

private enum ToastTiming {
    static let revealEaseOut = UnitCurve.bezier(
        startControlPoint: UnitPoint(x: 0.33, y: 1.0),
        endControlPoint: UnitPoint(x: 0.68, y: 1.0)
    )

    static let duration: TimeInterval = 0.38
    static let segment18 = duration * 0.18
    static let segment38 = duration * 0.38
    static let segment62 = duration * 0.62
    static let segment64 = duration * 0.64
}

private extension Color {
    static let toastText = Color(red: 0.2, green: 0.2, blue: 0.2)
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .frame(width: ToastMetrics.referenceScreenWidth, height: 874)
    }
}
