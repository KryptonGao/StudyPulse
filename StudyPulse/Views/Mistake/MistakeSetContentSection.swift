//
//  MistakeSetContentSection.swift
//  StudyPulse
//
//  错题详情页的"主体内容"区块:原题 / 错因 / 错解 / 正解 四段 Markdown。
//  Each section uses `MarkdownView` (with `normalisingSingleDollarMath` for
//  the `$...$` → `$ ... $` rewrite) and a horizontal image strip (if any).
//
//  Phase 3 拆分 (2026-07-14):原 `MistakeSetDetailView.swift` 抽出,可独立预览。
//

import SwiftUI
import SwiftStreamingMarkdown

/// 错题详情页的"主体内容"区块:原题 / 错因 / 错解 / 正解 四段 Markdown。
/// Main body of the mistake detail page: original question / error reason /
/// wrong solution / correct solution (all rendered via `MarkdownView`).
struct MistakeSetContentSection: View {
    let mistake: MistakeNote
    @State private var wrongExpanded = true
    @State private var correctExpanded = true

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            if !mistake.originalQuestion.isEmpty {
                contentCard(title: "Original Question".localized(), tint: .blue) {
                    MarkdownView(
                        text: mistake.originalQuestion.normalisingSingleDollarMath(),
                        config: .previewConfig
                    )
                    .fixedSize(horizontal: false, vertical: true)
                    if !mistake.questionImages.isEmpty {
                        MistakeImageStrip(images: mistake.questionImages)
                    }
                }
            }

            if !mistake.errorReason.isEmpty {
                contentCard(title: "Error Reason".localized(), tint: .orange) {
                    MarkdownView(
                        text: mistake.errorReason.normalisingSingleDollarMath(),
                        config: .previewConfig
                    )
                    .fixedSize(horizontal: false, vertical: true)
                    if !mistake.reasonImages.isEmpty {
                        MistakeImageStrip(images: mistake.reasonImages)
                    }
                }
            }

            if !mistake.wrongSolution.isEmpty {
                disclosureCard(
                    title: "Wrong Solution".localized(),
                    icon: "xmark.circle.fill",
                    tint: .red,
                    expanded: $wrongExpanded
                ) {
                    MarkdownView(
                        text: mistake.wrongSolution.normalisingSingleDollarMath(),
                        config: .previewConfig
                    )
                    .fixedSize(horizontal: false, vertical: true)
                    if !mistake.wrongSolutionImages.isEmpty {
                        MistakeImageStrip(images: mistake.wrongSolutionImages)
                    }
                }
            }

            if !mistake.correctSolution.isEmpty {
                disclosureCard(
                    title: "Correct Solution".localized(),
                    icon: "checkmark.circle.fill",
                    tint: .green,
                    expanded: $correctExpanded
                ) {
                    MarkdownView(
                        text: mistake.correctSolution.normalisingSingleDollarMath(),
                        config: .previewConfig
                    )
                    .fixedSize(horizontal: false, vertical: true)
                    if !mistake.correctSolutionImages.isEmpty {
                        MistakeImageStrip(images: mistake.correctSolutionImages)
                    }
                }
            }
        }
    }

    private func contentCard<Content: View>(title: String, tint: Color, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 4)
            content()
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(alignment: .leading) { tint.frame(width: 4) }
                .spGlass(cornerRadius: 18)
        }
    }

    private func disclosureCard<Content: View>(
        title: String,
        icon: String,
        tint: Color,
        expanded: Binding<Bool>,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        DisclosureGroup(isExpanded: expanded) {
            content()
                .padding(.top, 8)
        } label: {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .foregroundStyle(tint)
                Text(title)
                    .font(.body.weight(.semibold))
            }
        }
        .padding(14)
        .background(alignment: .leading) { tint.frame(width: 4) }
        .spGlass(cornerRadius: 18)
        .onChange(of: expanded.wrappedValue) { _, _ in Haptics.selection() }
    }
}

/// 错题图横滑条(共享给 4 段内容)
/// Horizontal image strip used by all 4 mistake content sections.
struct MistakeImageStrip: View {
    let images: [Data]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(images.indices, id: \.self) { index in
                    ThumbnailImageView(data: images[index])
                        .frame(width: 150, height: 150)
                        .clipped()
                        .cornerRadius(8)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Preview / 独立预览入口

#Preview("Content Sections") {
    let m = MistakeNote(
        title: "二次函数顶点公式",
        subject: "Mathematics",
        originalQuestion: "已知 \\(f(x) = x^2 - 4x + 3\\),求顶点坐标。",
        source: "数学课本",
        date: Date(),
        errorReason: "忘记配方。",
        wrongSolution: "x = -b/2a = -(-4)/(2·1) = **2**  ←  算错符号",
        correctSolution: "顶点坐标: \\((2, -1)\\)。\n\n- 先配方: \\(x^2 - 4x + 3 = (x-2)^2 - 1\\)\n- 所以顶点为 (2, -1)"
    )
    ScrollView {
        MistakeSetContentSection(mistake: m)
            .padding()
    }
    .spPageCanvas()
    .spHidesTabBar()
}
