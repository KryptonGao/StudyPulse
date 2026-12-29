//
//  ScreenshotSampleSeeder.swift
//  StudyPulse
//
//  DEBUG / 截图专用示例数据。只在启动参数 `-SPScreenshotSeed` 时写入；
//  成绩等学习数据仅在本地还没有成绩时注入，教练目标仅在还没有目标时注入，
//  不覆盖已有用户记录。
//  Screenshot-only sample data. Runs only for `-SPScreenshotSeed`.
//  Study records are written only when the store has no grades yet; a coach
//  goal is written only when none exists. Existing user records are never overwritten.
//

import Foundation

#if DEBUG
@MainActor
enum ScreenshotSampleSeeder {
    static var isRequested: Bool {
        ProcessInfo.processInfo.arguments.contains("-SPScreenshotSeed")
    }

    static func seedIfNeeded(container: RepositoryContainer) {
        guard isRequested else { return }
        enableCoachPreview(container: container)

        let subjects = container.subjectRepo.subjects.filter(\.enabled).map(\.name)
        let names = subjects.isEmpty ? ["Chinese", "Mathematics", "English", "Physics"] : subjects
        let calendar = Calendar.current
        let now = Date()

        if container.gradeRepo.grades.isEmpty {
            seedStudyData(container: container, names: names, now: now, calendar: calendar)
        }
        seedCoach(container: container, subjects: names, now: now, calendar: calendar)
    }

    private static func seedStudyData(
        container: RepositoryContainer,
        names: [String],
        now: Date,
        calendar: Calendar
    ) {

        var grades: [Grade] = []
        for (subjectIndex, subject) in names.prefix(5).enumerated() {
            let full = container.subjectRepo.subjects.first(where: { $0.name == subject })?.fullScore ?? 100
            for step in 0..<6 {
                let daysAgo = 4 + step * 12 + subjectIndex
                let date = calendar.date(byAdding: .day, value: -daysAgo, to: now) ?? now
                let rate = 0.62 + Double((subjectIndex + step) % 5) * 0.06
                grades.append(Grade(
                    subject: subject,
                    score: (full * rate).rounded(),
                    ranking: 8 + subjectIndex * 3 + step,
                    importance: 3 + (step % 3),
                    date: date,
                    examName: step == 0 ? "Monthly Exam" : "Quiz \(step)",
                    fullScore: full
                ))
            }
        }
        container.addGrades(grades)

        let mistakeTitles = [
            ("二次函数易错点", "Mathematics", "配方时漏掉一次项系数"),
            ("完形填空逻辑", "English", "忽略了转折连词"),
            ("受力分析", "Physics", "漏画摩擦力方向"),
            ("文言文虚词", "Chinese", "把介词当成连词"),
            ("氧化还原配平", "Chemistry", "电子得失没有守恒")
        ]
        var mistakes: [MistakeNote] = []
        for (index, item) in mistakeTitles.enumerated() {
            let subject = names.contains(item.1) ? item.1 : names[index % names.count]
            let due = calendar.date(byAdding: .day, value: index == 0 ? -1 : 0, to: now) ?? now
            mistakes.append(MistakeNote(
                title: item.0,
                subject: subject,
                originalQuestion: item.0,
                source: "Monthly Exam",
                date: calendar.date(byAdding: .day, value: -(index + 2), to: now) ?? now,
                errorReason: item.2,
                wrongSolution: "按原来的思路直接代入。",
                correctSolution: "先核对条件，再按步骤书写。",
                reviewState: ReviewState(nextReviewDate: due),
                masteryScore: 0.35 + Double(index) * 0.08,
                difficulty: 3,
                tags: ["review"]
            ))
        }
        container.addMistakes(mistakes)

        var exams: [Exam] = []
        for (index, subject) in names.prefix(3).enumerated() {
            let date = calendar.date(byAdding: .day, value: 2 + index * 4, to: calendar.startOfDay(for: now)) ?? now
            exams.append(Exam(
                name: "\(subject) Midterm",
                date: date,
                importance: 4,
                subject: subject,
                examName: "Midterm",
                masteryDegree: 48 + index * 12
            ))
        }
        container.addExams(single: exams, comprehensive: [])

        var tasks: [TaskItem] = []
        let taskTitles = ["完成物理受力练习", "阅读英语说明文", "整理数学错题", "化学实验报告"]
        for (index, title) in taskTitles.enumerated() {
            let due = calendar.date(byAdding: .hour, value: 6 + index * 10, to: now) ?? now
            tasks.append(TaskItem(
                title: title,
                type: index == 1 ? .reading : .homework,
                dueDate: due,
                reminderDate: due.addingTimeInterval(-3600),
                subject: names[index % names.count],
                importance: 3,
                notes: "Screenshot sample",
                isCompleted: false
            ))
        }
        container.addTasks(tasks)
    }

    /// 截图时打开教练室,不写入真实 API Key。
    /// Opens the coach room for screenshots without storing a real API key.
    private static func enableCoachPreview(container: RepositoryContainer) {
        container.envManager.preferences.coachEnabled = true
        container.envManager.preferences.llmEnabled = true
    }

    private static func seedCoach(
        container: RepositoryContainer,
        subjects: [String],
        now: Date,
        calendar: Calendar
    ) {
        guard container.coachRepo.goals.isEmpty else { return }
        let target = calendar.date(byAdding: .day, value: 18, to: now) ?? now
        let goalSubjects = subjects.prefix(3).map { name in
            let full = container.subjectRepo.subjects.first(where: { $0.name == name })?.fullScore ?? 100
            return CoachGoalSubject(subject: name, baselineScore: full * 0.68, targetScore: full * 0.86, fullScore: full)
        }
        let goal = CoachGoal(
            title: "Midterm recovery",
            subjects: Array(goalSubjects),
            targetDate: target,
            dailyAvailableMinutes: 90,
            purpose: "Raise the weakest subjects before midterms",
            constraints: "Weeknights only"
        )
        container.coachRepo.addGoal(goal)

        let chat = CoachChat(goalID: goal.id, title: "Tonight's review plan")
        container.coachRepo.addChat(chat)
        container.coachRepo.addMessage(CoachConversationMessage(
            goalID: goal.id,
            chatID: chat.id,
            role: .user,
            content: "What should I review tonight?"
        ))
        container.coachRepo.addMessage(CoachConversationMessage(
            goalID: goal.id,
            chatID: chat.id,
            role: .assistant,
            content: "Start with the five due mistakes, then a 25-minute physics focus block."
        ))

        let due = calendar.date(byAdding: .hour, value: 3, to: now) ?? now
        container.addTask(TaskItem(
            title: "Review quadratic mistakes",
            type: .homework,
            dueDate: due,
            reminderDate: due.addingTimeInterval(-1800),
            subject: subjects.first ?? "Mathematics",
            importance: 4,
            notes: "Screenshot sample",
            coachGoalId: goal.id
        ))
    }
}
#endif
