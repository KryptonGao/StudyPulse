//
//  MistakeSetHeaderSection.swift
//  StudyPulse
//
//  错题详情页的"顶部 header"区块:掌握度曲线 + 错题基本字段。
//  Top "header" section of the mistake detail page: mastery curve + basic fields.
//
//  Phase 3 拆分 (2026-07-14):原 `MistakeSetDetailView.swift` 抽出,可独立预览。
//

import SwiftUI
import SwiftStreamingMarkdown

/// 错题详情页的顶部 header 区块:掌握度曲线 + 错题基本字段。
/// Top header block of the mistake detail page (mastery curve + basic fields).
struct MistakeSetHeaderSection: View {
    let mistake: MistakeNote
    let tintColor: Color
    /// 点击「立即复习」/ Tapped "Review now".
    var onReview: (() -> Void)? = nil

    private var reviewCaption: String {
        guard let days = MistakeHomeEngine.daysUntilReview(mistake) else {
            return "mistake.v2.detail.notEnrolled".localized()
        }
        if days == -1 { return "mistake.v2.detail.overdue.one".localized() }
        if days < 0 { return String(format: "mistake.v2.detail.overdue".localized(), -days) }
        if days == 0 { return "mistake.v2.detail.dueToday".localized() }
        return String(format: "mistake.v2.detail.dueIn".localized(), days)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 12) {
                    MiniRing(progress: mistake.masteryScore, color: tintColor, lineWidth: 5, size: 52)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(Int((mistake.masteryScore * 100).rounded()))%")
                            .font(.system(.title2, design: .rounded, weight: .bold))
                            .monospacedDigit()
                            .contentTransition(.numericText())
                        Text(reviewCaption)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    if let onReview {
                        Button {
                            Haptics.impact(.medium)
                            onReview()
                        } label: {
                            Text("mistake.v2.detail.reviewNow".localized())
                                .font(.system(.subheadline, design: .rounded, weight: .semibold))
                        }
                        .buttonStyle(.glassProminent)
                        .buttonBorderShape(.capsule)
                    }
                }

                MasteryCurveView(
                    history: mistake.masteryHistory,
                    currentScore: mistake.masteryScore,
                    exposureCount: mistake.exposureCount,
                    createdAt: mistake.date,
                    tintColor: tintColor,
                    showsHeader: false
                )
            }
            .padding(14)
            .spGlass(cornerRadius: 18)

            VStack(alignment: .leading, spacing: 8) {
                Text("Details".localized())
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 4)

                SPGlassGroupCard {
                    SPGlassInfoRow(title: "Title".localized(), value: mistake.title)
                    if !mistake.subject.isEmpty {
                        SPRowDivider()
                        SPGlassInfoRow(title: "Subject".localized(), value: mistake.subject.localized())
                    }
                    if !mistake.source.isEmpty {
                        SPRowDivider()
                        SPGlassInfoRow(title: "Source".localized(), value: mistake.source)
                    }
                    SPRowDivider()
                    SPGlassInfoRow(
                        title: "Date".localized(),
                        value: mistake.date.formatted(date: .abbreviated, time: .omitted)
                    )
                    if mistake.difficulty > 0 {
                        SPRowDivider()
                        HStack {
                            Text("Difficulty".localized())
                                .foregroundStyle(.secondary)
                            Spacer()
                            HStack(spacing: 2) {
                                ForEach(1...5, id: \.self) { i in
                                    Image(systemName: i <= mistake.difficulty ? "star.fill" : "star")
                                        .font(.caption)
                                        .foregroundStyle(i <= mistake.difficulty ? Color.orange : Color.gray.opacity(0.4))
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 13)
                    }
                    if !mistake.tags.isEmpty {
                        SPRowDivider()
                        HStack(alignment: .top) {
                            Text("Tags".localized())
                                .foregroundStyle(.secondary)
                            Spacer()
                            TagChipsView(tags: mistake.tags, compact: true)
                                .frame(maxWidth: 240, alignment: .trailing)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 13)
                    }
                    if let audioFileName = mistake.audioFileName {
                        SPRowDivider()
                        AudioPlaybackView(audioFileName: audioFileName, onDelete: nil)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                    }
                }
            }
        }
    }
}

// MARK: - Preview / 独立预览入口

#Preview("Header") {
    let m = MistakeNote(
        title: "二次函数顶点公式",
        subject: "Mathematics",
        originalQuestion: "已知 f(x) = x² - 4x + 3,求顶点坐标。",
        source: "数学课本",
        date: Date(),
        errorReason: "忘记配方",
        wrongSolution: "x = -b/2a = 2",
        correctSolution: "顶点 (2, -1)",
        tags: ["跳步", "计算粗心"]
    )
    ScrollView {
        MistakeSetHeaderSection(mistake: m, tintColor: .blue)
            .padding()
    }
    .spPageCanvas()
    .spHidesTabBar()
}
