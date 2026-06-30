import SwiftUI

struct NoteEditorView: View {
    @Environment(\.dismiss) var dismiss
    @State private var title: String
    @State private var content: String
    var existingId: UUID?
    var existingDate: Date
    var onSave: (Note) -> Void
    
    init(note: Note?, onSave: @escaping (Note) -> Void) {
        _title = State(initialValue: note?.title ?? "")
        _content = State(initialValue: note?.content ?? "")
        self.existingId = note?.id
        self.existingDate = note?.date ?? Date()
        self.onSave = onSave
    }
    
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading) {
                TextField("Title", text: $title)
                    .font(.title2)
                    .padding(.horizontal)
                    .padding(.top)
                
                Divider()
                    .padding(.vertical, 4)
                
                TextEditor(text: $content)
                    .padding(.horizontal, 12)
            }
            .navigationTitle(existingId == nil ? "New Note" : "Edit Note")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let note = Note(
                            id: existingId ?? UUID(),
                            title: title,
                            content: content,
                            date: existingDate,
                            lastEdited: Date()
                        )
                        onSave(note)
                        dismiss()
                    }
                }
            }
        }
    }
}
