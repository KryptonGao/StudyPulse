//
//  SPChrome.swift
//  StudyPulse
//
//  全应用 Liquid Glass 外观：氛围背景、玻璃表面、表单画布、区块标题、指标。
//  App-wide Liquid Glass chrome: ambient canvas, glass surfaces, form canvas,
//  section headers, and metrics.
//

import SwiftUI

// MARK: - Ambient canvas

/// 柔和氛围光，让玻璃有东西可折射。明暗模式都保持文字对比。
/// Soft ambient light so glass has something to refract, without washing out text.
struct SPAmbientBackground: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let accent = AppEnvironmentManager.shared.effectiveAccentColor
        let hour = Calendar.current.component(.hour, from: Date())
        let warm = hour < 11 || hour >= 18
        ZStack {
            (colorScheme == .dark ? Color(red: 0.06, green: 0.07, blue: 0.10) : Color(red: 0.94, green: 0.95, blue: 0.98))
            Circle()
                .fill(accent.opacity(colorScheme == .dark ? 0.28 : 0.22))
                .frame(width: 340, height: 340)
                .blur(radius: 70)
                .offset(x: warm ? 120 : -90, y: -220)
            Circle()
                .fill((warm ? Color.orange : Color.cyan).opacity(colorScheme == .dark ? 0.18 : 0.16))
                .frame(width: 280, height: 280)
                .blur(radius: 80)
                .offset(x: warm ? -130 : 140, y: 80)
            Circle()
                .fill(Color.indigo.opacity(colorScheme == .dark ? 0.16 : 0.10))
                .frame(width: 260, height: 260)
                .blur(radius: 90)
                .offset(x: 40, y: 320)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

extension View {
    /// 页面画布：透明导航底 + 氛围光。玻璃表面叠在这层之上。
    /// Page canvas: clear navigation chrome plus ambient light for glass to refract.
    func spPageCanvas() -> some View {
        self
            .background { SPAmbientBackground() }
            .containerBackground(.clear, for: .navigation)
            .scrollContentBackground(.hidden)
    }

    /// Form / List 画布：隐藏系统分组底，露出氛围光，行保持高对比。
    /// Form / List canvas: hide the grouped fill so ambient light shows through,
    /// while rows stay high-contrast.
    func spFormCanvas() -> some View {
        self
            .scrollContentBackground(.hidden)
            .background { SPAmbientBackground() }
            .containerBackground(.clear, for: .navigation)
    }

    /// Sheet / 全屏弹层画布：氛围光铺满呈现背景，内容保持高对比。
    /// Sheet canvas: ambient light fills the presentation background while
    /// content stays high-contrast.
    func spSheetCanvas() -> some View {
        self
            .spPageCanvas()
            .presentationBackground { SPAmbientBackground() }
    }

    /// 列表行玻璃底，浅色/深色都保持文字可读。
    /// Glass list-row fill that keeps labels readable in light and dark mode.
    func spGlassListRow() -> some View {
        self.listRowBackground(
            Color.clear
                .spGlass(cornerRadius: 12)
        )
    }

    /// 内容玻璃卡。文字保持 primary，避免玻璃发灰。
    func spSurface(padding: CGFloat = DesignToken.Spacing.cardPadding) -> some View {
        self
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .spGlass(cornerRadius: DesignToken.CornerRadius.card)
    }

    /// 列表玻璃容器，行自己负责内边距。
    func spListSurface() -> some View {
        self
            .frame(maxWidth: .infinity, alignment: .leading)
            .spGlass(cornerRadius: DesignToken.CornerRadius.card)
    }

    /// 原生 Liquid Glass；降低透明度时回退到实色表面，保证可读。
    @ViewBuilder
    func spGlass(cornerRadius: CGFloat, interactive: Bool = false) -> some View {
        modifier(SPGlassModifier(cornerRadius: cornerRadius, interactive: interactive))
    }
}

private struct SPGlassModifier: ViewModifier {
    var cornerRadius: CGFloat
    var interactive: Bool
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.exportMode) private var exportMode

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        if reduceTransparency || exportMode {
            content
                .background(Color(.secondarySystemBackground), in: shape)
                .overlay { shape.strokeBorder(Color.primary.opacity(0.08), lineWidth: 0.5) }
        } else if #available(iOS 26, *) {
            content
                .background {
                    Color.clear
                        .glassEffect(interactive ? .regular.interactive() : .regular, in: shape)
                }
        } else {
            content
                .background(.regularMaterial, in: shape)
                .overlay { shape.strokeBorder(Color.white.opacity(0.35), lineWidth: 0.6) }
        }
    }
}

/// 一组会互相融合的玻璃控件。
struct SPGlassGroup<Content: View>: View {
    var spacing: CGFloat = 12
    @ViewBuilder var content: () -> Content
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    var body: some View {
        if #available(iOS 26, *), !reduceTransparency {
            GlassEffectContainer(spacing: spacing) { content() }
        } else {
            content()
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

struct SPRowDivider: View {
    var leading: CGFloat = 16

    var body: some View {
        Rectangle()
            .fill(Color.primary.opacity(0.08))
            .frame(height: 0.5)
            .padding(.leading, leading)
    }
}

struct SPPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .opacity(configuration.isPressed ? 0.86 : 1)
            .animation(.snappy(duration: 0.18), value: configuration.isPressed)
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
        }
        .padding()
    }
    .spPageCanvas()
}
