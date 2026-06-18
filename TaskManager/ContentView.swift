//
//  ContentView.swift
//  TaskManager
//
//  Created by Praveen V on 18/06/26.
//

import SwiftUI
// MARK: - Model
struct TaskItem: Identifiable {
    let id = UUID()
    var title: String
    var notes: String
    var isDone: Bool = false
}

// MARK: - Add Task Sheet

struct AddTaskSheet: View {
    @Environment(\.dismiss) private var dismiss

    @State private var title: String = ""
    @State private var notes: String = ""

    var onSave: (String, String) -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section("Title") {
                    TextField("e.g. Pick up dry cleaning", text: $title)
                }
                Section("Notes") {
                    TextField("Optional details", text: $notes)
                }
            }
            .navigationTitle("Add Task")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(title, notes)
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}

// MARK: - Task Row (with ContextMenu)

struct TaskRow: View {
    @Binding var tasks: [TaskItem]
    let task: TaskItem
    var onRequestDelete: (TaskItem) -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Button {
                toggle()
            } label: {
                Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(task.isDone ? .green : .gray)
                    .font(.system(size: 22))
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .strikethrough(task.isDone)
                    .foregroundColor(task.isDone ? .secondary : .primary)

                if !task.notes.isEmpty {
                    Text(task.notes)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer()
        }
        .contentShape(Rectangle())
        .contextMenu {
            Button {
                toggle()
            } label: {
                Label(task.isDone ? "Mark Undone" : "Mark Done", systemImage: "checkmark")
            }

            Button(role: .destructive) {
                onRequestDelete(task)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }

    private func toggle() {
        if let idx = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[idx].isDone.toggle()
        }
    }
}

// MARK: - Main Content View

struct TaskManagerView: View {
    @State private var tasks: [TaskItem] = [
        TaskItem(title: "Buy groceries", notes: "Milk, eggs, bread"),
        TaskItem(title: "Finish report", notes: "Q3 summary for manager"),
        TaskItem(title: "Call dentist", notes: "Reschedule appointment")
    ]

    @State private var isAddSheetPresented = false
    @State private var taskPendingDeletion: TaskItem? = nil
    @State private var showDeleteAlert = false

    var body: some View {
        NavigationStack {
            Group {
                if tasks.isEmpty {
                    ContentUnavailableView(
                        "No Tasks Yet",
                        systemImage: "checklist",
                        description: Text("Tap + to add your first task.")
                    )
                } else {
                    List {
                        ForEach(tasks) { task in
                            TaskRow(
                                tasks: $tasks,
                                task: task,
                                onRequestDelete: { tappedTask in
                                    taskPendingDeletion = tappedTask
                                    showDeleteAlert = true
                                }
                            )
                        }
                        .onDelete { offsets in
                            // Swipe-to-delete also routes through the same confirmation alert
                            if let firstIndex = offsets.first {
                                taskPendingDeletion = tasks[firstIndex]
                                showDeleteAlert = true
                            }
                        }
                    }
                }
            }
            .navigationTitle("My Tasks")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        isAddSheetPresented = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 20))
                    }
                }
            }
            .sheet(isPresented: $isAddSheetPresented) {
                AddTaskSheet { title, notes in
                    addTask(title: title, notes: notes)
                }
            }
            .alert(
                "Delete Task?",
                isPresented: $showDeleteAlert,
                presenting: taskPendingDeletion
            ) { task in
                Button("Delete", role: .destructive) {
                    deleteTask(task)
                }
                Button("Cancel", role: .cancel) {
                    taskPendingDeletion = nil
                }
            } message: { task in
                Text("\"\(task.title)\" will be permanently removed.")
            }
        }
    }

    private func addTask(title: String, notes: String) {
        guard !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        tasks.append(TaskItem(title: title, notes: notes))
    }

    private func deleteTask(_ task: TaskItem) {
        tasks.removeAll { $0.id == task.id }
        taskPendingDeletion = nil
    }
}


// MARK: - Preview

struct TaskManagerView_Previews: PreviewProvider {
    static var previews: some View {
        TaskManagerView()
    }
}
#Preview {
    TaskManagerView()
}
