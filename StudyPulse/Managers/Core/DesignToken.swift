//
//  DesignToken.swift
//  StudyPulse
//
//  Created by Chenkai Gao on 2026/7/14.
//

import SwiftUI

/// StudyPulse 统一设计语言常量体系 (Design Tokens)
/// StudyPulse Design Tokens Constants
enum DesignToken {

    // MARK: - Spacing (间距)
    enum Spacing {
        /// 极小间距 (4pt)：微小边距、小图标与文字间距
        static let tiny: CGFloat = 4
        /// 小间距 (8pt)：子视图紧凑排布
        static let small: CGFloat = 8
        /// 中间距 (12pt)：通用元素间距、卡片内部子视图间距
        static let medium: CGFloat = 12
        /// 大间距 (16pt)：默认卡片边距、内容外边距
        static let large: CGFloat = 16
        /// 超大间距 (24pt)：页面上下安全边距、核心区块间距
        static let extraLarge: CGFloat = 24
        /// 区域/卡片之间的垂直间距 (28pt)：模块间隔，拉开阅读节奏
        static let section: CGFloat = 28

        /// 主页面水平内边距 (iPhone 20pt, iPad 28pt)
        static var mainHorizontal: CGFloat {
            isIPad ? 28 : 20
        }

        /// 主页面水平内边距，根据 sizeClass 判断
        static func mainHorizontal(for sizeClass: UserInterfaceSizeClass?) -> CGFloat {
            sizeClass == .regular ? 28 : 20
        }

        /// 二级页水平内边距 (16pt)
        static let secondaryHorizontal: CGFloat = 16

        /// 统一默认卡片内边距 (18pt)
        static let cardPadding: CGFloat = 18

        /// 统一默认卡片间距/区块间距 (28pt)
        static let cardSpacing: CGFloat = 28
    }

    // MARK: - Corner Radius (圆角)
    enum CornerRadius {
        /// 小圆角 (8pt)：微型标签、迷你徽章
        static let small: CGFloat = 8
        /// 中圆角 (12pt)：按钮、细条目卡片、小型弹窗
        static let medium: CGFloat = 12
        /// 大圆角 (18pt)：标准卡片圆角
        static let large: CGFloat = 18
        /// 超大圆角 (24pt)：页面顶部底色卡、底栏浮层
        static let extraLarge: CGFloat = 24

        /// 统一默认卡片圆角 (18pt)
        static let card: CGFloat = 18
        /// 统一默认按钮圆角 (12pt)
        static let button: CGFloat = 12
    }

    // MARK: - Opacity & Transparency (透明度)
    enum Opacity {
        /// 页面根背景透明度
        static let rootBackground: Double = 1
        /// 通用卡片背景透明度
        static let cardBackground: Double = 1
        /// 描边/分割线透明度
        static let border: Double = 0.12
        /// 阴影透明度
        static let shadow: Double = 0.04
    }

    // MARK: - Font & Typography (字体规范)
    /// 语义字体 token:正文用系统默认字形保证中英混排可读;数字与标题用 rounded。
    /// Semantic font tokens. Body copy uses the default face for CJK/Latin readability;
    /// titles and metrics use rounded + tabular figures.
    enum Font {
        /// 页面大标题
        static let titleLarge: SwiftUI.Font = .system(.largeTitle, design: .default, weight: .bold)
        /// 中标题
        static let titleMedium: SwiftUI.Font = .system(.title2, design: .default, weight: .bold)
        /// 小标题 / 区块标题
        static let titleSmall: SwiftUI.Font = .system(.headline, design: .default, weight: .semibold)
        /// 强调正文
        static let bodyBold: SwiftUI.Font = .system(.body, design: .default, weight: .semibold)
        /// 标准正文
        static let body: SwiftUI.Font = .system(.body, design: .default, weight: .regular)
        /// 次要正文
        static let subheadline: SwiftUI.Font = .system(.subheadline, design: .default, weight: .regular)
        /// 辅助信息
        static let caption: SwiftUI.Font = .system(.caption, design: .default, weight: .regular)
        /// 指标大数字
        static let metric: SwiftUI.Font = .system(.largeTitle, design: .rounded, weight: .bold)
        /// 指标中数字
        static let metricMedium: SwiftUI.Font = .system(.title, design: .rounded, weight: .bold)
        /// 行内数字
        static let metricSmall: SwiftUI.Font = .system(.title3, design: .rounded, weight: .semibold)
    }
}
