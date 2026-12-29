//
//  SPChrome.swift
//  StudyPulse
//
//  一级页面共用的阅读优先外观：画布、表面、区块标题、指标、列表行、主按钮。
//  Shared reading-first chrome for the five top-level pages.
//

import SwiftUI

// MARK: - Canvas

enum SPCanvas {
    /// 页面底色：系统背景，保证明暗模式对比，不再用半透明 grouped 灰。
    static var background: Color { Color(.systemBackground) }

    /// 内容表面：次级背景，与画布形成一层清晰层级。
    static var surface: Color { Color(.secondarySystemBackground) }

    /// 更浅的嵌套表面（指标格、chip 未选中）。
    static var inset: Color { Color(.tertiarySystemBackground) }

    static var hairline: Color { Color(.separator).opacity(0.55) }
}

extension View {
    /// 一级页面画布：不透明系统背景，导航栏与内容同色。
    func spPageCanvas() -> some View {
        self
            .background(SPCanvas.background)
            .containerBackground(SPCanvas.background, for: .navigation)
    }

    /// 阅读表面：圆角 + 细描边，无厚重阴影。
    func spSurface(padding: CGFloat = DesignToken.Spacing.cardPadding) -> some View {
        self
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(SPCanvas.surface, in: RoundedRectangle(cornerRadius: DesignToken.CornerRadius.card, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: DesignToken.CornerRadius.card, style: .continuous)
                    .strokeBorder(SPCanvas.hairline, lineWidth: 1)
            }
    }

    /// 列表容器：零内边距，行自己负责 padding。
    func spListSurface() -> some View {
        self
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(SPCanvas.surface, in: RoundedRectangle(cornerRadius: DesignToken.CornerRadius.card, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: DesignToken.CornerRadius.card, style: .continuous)
                    .strokeBorder(SPCanvas.hairline, lineWidth: 1)
            }
    }
}

// MARK: - Section header

struct SPSectionHeader<Trailing: View>: View {
    let title: String
    var eyebrow: String? = nil
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: DesignToken.Spacing.small) {
            VStack(alignment: .leading, spacing: 2) {
                if let eyebrow, !eyebrow.isEmpty {
                    Text(eyebrow)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)
                        .tracking(0.6)
                }
                Text(title)
                    .font(DesignToken.Font.titleSmall)
                    .foregroundStyle(.primary)
                    .accessibilityAddTraits(.isHeader)
            }
            Spacer(minLength: 8)
            trailing()
                .font(.subheadline.weight(.semibold))
        }
    }
}

extension SPSectionHeader where Trailing == EmptyView {
    init(title: String, eyebrow: String? = nil) {
        self.init(title: title, eyebrow: eyebrow) { EmptyView() }
    }
}

// MARK: - Metric

struct SPMetric: View {
    let value: String
    var unit: String? = nil
    let label: String
    var tint: Color = .primary

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(value)
                    .font(DesignToken.Font.metricMedium)
                    .monospacedDigit()
                    .foregroundStyle(tint)
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                    .contentTransition(.numericText())
                if let unit {
                    Text(unit)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
            }
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - List row chrome

struct SPRowDivider: View {
    var leading: CGFloat = 16

    var body: some View {
        Rectangle()
            .fill(SPCanvas.hairline)
            .frame(height: 0.5)
            .padding(.leading, leading)
    }
}

// MARK: - Press style

struct SPPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .opacity(configuration.isPressed ? 0.86 : 1)
            .animation(.snappy(duration: 0.18), value: configuration.isPressed)
    }
}

// MARK: - Primary action

struct SPPrimaryButton: View {
    let title: String
    var systemImage: String? = nil
    var tint: Color = .accentColor
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let systemImage {
                    Image(systemName: systemImage)
                }
                Text(title)
            }
            .font(.headline)
            .frame(maxWidth: .infinity, minHeight: 48)
        }
        .buttonStyle(.borderedProminent)
        .tint(tint)
        .buttonBorderShape(.roundedRectangle(radius: 14))
    }
}

// MARK: - Empty canvas

struct SPEmptyState: View {
    let title: String
    let systemImage: String
    let message: String

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: systemImage)
                .font(.system(.largeTitle, weight: .medium))
                .foregroundStyle(.secondary)
                .symbolRenderingMode(.hierarchical)
            Text(title)
                .font(DesignToken.Font.titleMedium)
                .multilineTextAlignment(.center)
            Text(message)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
        .padding(.horizontal, 24)
    }
}

#Preview("SPChrome") {
    ScrollView {
        VStack(alignment: .leading, spacing: 24) {
            SPSectionHeader(title: "Progress", eyebrow: "Today") {
                Text("See all")
            }
            HStack {
                SPMetric(value: "86", unit: "%", label: "Average")
                SPMetric(value: "12", label: "Due", tint: .orange)
            }
            .spSurface()
            SPEmptyState(title: "No grades yet", systemImage: "chart.xyaxis.line", message: "Add a grade to see trends.")
        }
        .padding()
    }
    .spPageCanvas()
}
