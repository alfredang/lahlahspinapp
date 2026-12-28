import SwiftUI

/// Edit the wheel's labels — add (up to 20), rename, delete, reorder.
struct EditLabelsView: View {
    @EnvironmentObject var store: WheelStore
    @Environment(\.dismiss) private var dismiss
    @State private var newLabel = ""
    @FocusState private var addFocused: Bool

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()
                VStack(spacing: 0) {
                    addRow
                    listView
                }
            }
            .navigationTitle("Edit Labels")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                        .tint(Theme.accent)
                }
            }
            .toolbarBackground(Theme.background, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
        .preferredColorScheme(.light)
    }

    private var addRow: some View {
        VStack(spacing: 8) {
            HStack(spacing: 10) {
                TextField("", text: $newLabel, prompt: Text("Add a choice…").foregroundColor(Theme.mutedInk))
                    .focused($addFocused)
                    .foregroundStyle(Theme.ink)
                    .submitLabel(.done)
                    .onSubmit(add)
                    .padding(.vertical, 12).padding(.horizontal, 14)
                    .background(Theme.card, in: RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.cardStroke, lineWidth: 1))
                Button(action: add) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 34))
                        .foregroundStyle(store.canAddMore ? Theme.accent : Theme.mutedInk)
                }
                .disabled(!store.canAddMore || newLabel.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            Text(store.canAddMore
                 ? "\(store.labels.count)/\(WheelStore.maxLabels) choices"
                 : "Maximum of \(WheelStore.maxLabels) choices reached")
                .font(.caption)
                .foregroundStyle(Theme.mutedInk)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 8)
    }

    private var listView: some View {
        List {
            ForEach(Array(store.labels.enumerated()), id: \.offset) { index, label in
                HStack(spacing: 12) {
                    Circle()
                        .fill(store.segment(for: index).fill)
                        .frame(width: 18, height: 18)
                    TextField("Label", text: Binding(
                        get: { store.labels.indices.contains(index) ? store.labels[index] : "" },
                        set: { store.updateLabel(at: index, to: $0) }
                    ))
                    .foregroundStyle(Theme.ink)
                }
                .listRowBackground(Theme.card)
            }
            .onDelete(perform: store.removeLabel)
            .onMove { store.labels.move(fromOffsets: $0, toOffset: $1) }
        }
        .scrollContentBackground(.hidden)
        .environment(\.editMode, .constant(.active))
    }

    private func add() {
        store.addLabel(newLabel)
        newLabel = ""
        addFocused = true
    }
}
