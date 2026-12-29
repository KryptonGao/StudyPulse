//
//  TaskDetailView.swift
//  StudyPulse
//
//  作业 / 阅读材料任务详情页：Hero 头部 + 分组玻璃信息卡 + 完成与提醒操作。
//  Task detail page: hero header, grouped glass info cards, and completion / reminder actions.
//

import SwiftUI

struct TaskDetailView: View {
    let task: TaskItem
    @Environment(RepositoryContainer.self) private var container
    @State private var showingEditSheet: Bool = false
    @State private var showingReminderAlert: Bool = false
    @State private var reminderAlertMessage: String = ""
    @State private var completePulse = false

    private var currentTask: TaskItem? {
        container.taskRepo.taskItems.first(where: { $0.id == task.id })
    }

    private var typeColor: Color {
        task.type == .homework ? Color(.systemGreen) : Color(.systemIndigo)
    }

    private var typeLabel: String {
        task.type == .homework ? "Homework".localized() : "Reading".localized()
    }

    var body: some View {
        Group {
            if let current = currentTask {
                contentBody(for: current)
                    .navigationTitle(current.title)
                    .navigationBarTitleDisplayMode(.inline)
            } else {
                ContentUnavailableView(
                    "Task Deleted".localized(),
                    systemImage: "trash",
                    description: Text("This task no longer exists.".localized())
                )
            }
        }
        .alert("Reminders".localized(), isPresented: $showingReminderAlert) {
            Button("OK".localized()) {}
        } message: {
            Text(reminderAlertMessage)
        }
        .containerBackground(.clear, for: .navigation)
        .debugModeContainer()
        .debugLayoutBoundsAuto()
    }

    @ViewBuilder
    private func contentBody(for current: TaskItem) -> some View {
        let daysLeft = Calendar.current.dateComponents([.day], from: Date(), to: current.dueDate).day ?? 0
        let dueTint: Color = daysLeft <= 1 ? .red : (daysLeft <= 3 ? .orange : .primary)

        ScrollView {
            VStack(alignment: .leading, spacing: DesignToken.Spacing.large) {
                hero(for: current, daysLeft: daysLeft, dueTint: dueTint)

                section("Overview".localized()) {
                    SPGlassInfoRow(title: "Title".localized(), value: current.title)
                    SPRowDivider()
                    if !current.subject.isEmpty {
                        SPGlassInfoRow(title: "Subject".localized(), value: current.subject.localized())
                        SPRowDivider()
                    }
                    SPGlassInfoRow(title: typeLabel, value: current.isCompleted ? "Completed".localized() : "Pending".localized())
                }

                section("Schedule".localized()) {
                    SPGlassInfoRow(
                        title: "Due Date".localized(),
                        value: current.dueDate.formatted(date: .abbreviated, time: .shortened)
                    )
                    SPRowDivider()
                    SPGlassInfoRow(
                        title: "Reminder Time".localized(),
                        value: current.reminderDate.formatted(date: .abbreviated, time: .shortened)
                    )
                    SPRowDivider()
                    SPGlassInfoRow(
                        title: "Days Until Due".localized(),
                        value: "\(max(0, daysLeft)) " + "days".localized(),
                        valueTint: dueTint
                    )
                }

                section("Assessment".localized()) {
                    HStack {
                        Text("Importance".localized())
                            .foregroundStyle(.secondary)
                        Spacer()
                        SPStarRating(value: importanceBinding(for: current))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }

                if !current.notes.isEmpty {
                    section("Notes".localized()) {
                        Text(current.notes)
                            .foregroundStyle(.primary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(16)
                    }
                }

                section("Reminders".localized()) {
                    if current.reminderEventId == nil {
                        Button {
                            addToReminders(current)
                        } label: {
                            Label("Add to System Reminders".localized(), systemImage: "bell.badge")
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(16)
                        }
                        .buttonStyle(.plain)
                    } else {
                        Label("Synced".localized(), systemImage: "bell.fill")
                            .foregroundStyle(.green)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(16)
                    }
                }
            }
            .padding(.horizontal, DesignToken.Spacing.secondaryHorizontal)
            .padding(.vertical, 16)
            .padding(.bottom, 36)
        }
        .spPageCanvas()
        .spHidesTabBar()
        .adaptiveMaxWidth(720)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button {
                        showingEditSheet = true
                    } label: {
                        Label("Edit".localized(), systemImage: "pencil")
                    }
                    Button {
                        toggleCompletion(current)
                    } label: {
                        if current.isCompleted {
                            Label("Mark Pending".localized(), systemImage: "circle")
                        } else {
                            Label("Mark Completed".localized(), systemImage: "checkmark.circle")
                        }
                    }
                    Button(role: .destructive) {
                        container.deleteTask(current)
                    } label: {
                        Label("Delete".localized(), systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showingEditSheet) {
            TaskDetailEditView(task: current)
                .adaptiveSheet()
        }
    }

    private func hero(for current: TaskItem, daysLeft: Int, dueTint: Color) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Label(typeLabel, systemImage: current.type == .homework ? "pencil.and.list.clipboard" : "book.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(typeColor)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .spGlass(cornerRadius: 12, interactive: true)
                if !current.subject.isEmpty {
                    Text(current.subject.localized())
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .spGlass(cornerRadius: 12)
                }
                Spacer()
                Text(daysLeft <= 0 ? "todo.v2.today".localized() : String(format: "todo.v2.inDays".localized(), daysLeft))
                    .font(.caption.weight(.bold))
                    .foregroundStyle(dueTint)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .spGlass(cornerRadius: 12)
            }

            Text(current.title)
                .font(.system(.title2, design: .rounded, weight: .bold))
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)

            Button {
                toggleCompletion(current)
            } label: {
                Label(
                    current.isCompleted ? "Mark Pending".localized() : "Mark Completed".localized(),
                    systemImage: current.isCompleted ? "arrow.uturn.backward.circle" : "checkmark.circle.fill"
                )
                .font(.headline)
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.glassProminent)
            .controlSize(.large)
            .scaleEffect(completePulse ? 1.04 : 1)
            .overlay {
                if completePulse {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(0.55), lineWidth: 2)
                        .blur(radius: 0.4)
                }
            }
        }
        .spSurface(padding: 16)
    }

    private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 4)
            SPGlassGroupCard { content() }
        }
    }

    private func importanceBinding(for current: TaskItem) -> Binding<Int> {
        Binding(
            get: { currentTask?.importance ?? current.importance },
            set: { newValue in
                var updated = currentTask ?? current
                updated.importance = newValue
                container.taskRepo.update(updated, reminderResult: nil)
            }
        )
    }

    private func toggleCompletion(_ current: TaskItem) {
        let next = !current.isCompleted
        withAnimation(.spring(response: 0.34, dampingFraction: 0.62)) {
            completePulse = true
            container.setTaskCompletion(current.id, isCompleted: next)
        }
        if next { Haptics.success() } else { Haptics.impact(.light) }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
            withAnimation(.easeOut(duration: 0.2)) { completePulse = false }
        }
    }

    private func addToReminders(_ current: TaskItem) {
        Task {
            do {
                let result = try await CalendarManager.shared.addTaskToReminders(
                    title: current.title,
                    dueDate: current.dueDate,
                    alarmDate: current.reminderDate,
                    notes: current.notes,
                    subject: current.subject.isEmpty ? nil : current.subject
                )
                await MainActor.run {
                    container.taskRepo.update(current, reminderResult: result)
                    reminderAlertMessage = "Added to system Reminders.".localized()
                    showingReminderAlert = true
                    Haptics.success()
                }
            } catch {
                await MainActor.run {
                    reminderAlertMessage = "Failed: \(error.localizedDescription)"
                    showingReminderAlert = true
                    Haptics.error()
                }
            }
        }
    }
}

#Preview {
    let mockContainer = RepositoryContainer()
    let task = TaskItem(
        title: "Math Homework Ch.3",
        type: .homework,
        dueDate: Date().addingTimeInterval(86400 * 2),
        reminderDate: Date().addingTimeInterval(86400),
        subject: "Mathematics",
        importance: 4,
        notes: "Problems 1-20"
    )
    mockContainer.taskRepo.add([task])
    return NavigationStack {
        TaskDetailView(task: task)
            .environment(mockContainer)
    }
}
