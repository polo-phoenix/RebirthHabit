import SwiftUI

struct NotesView: View {
    @State private var notes: [Note] = []
    @State private var showingEditor = false
    @State private var selectedNote: Note?
    
    var body: some View {
        NavigationStack {
            VStack {
                if notes.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "note.text")
                            .font(.system(size: 50))
                            .foregroundColor(.gray)
                        Text("No notes yet")
                            .foregroundColor(.gray)
                    }
                    .frame(maxHeight: .infinity, alignment: .center)
                } else {
                    List {
                        ForEach(notes.sorted(by: { $0.lastEdited > $1.lastEdited })) { note in
                            Button(action: { selectedNote = note; showingEditor = true }) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(note.title.isEmpty ? "Untitled" : note.title)
                                        .font(.headline)
                                        .foregroundColor(.primary)
                                    Text(note.content)
                                        .font(.subheadline)
                                        .foregroundColor(.gray)
                                        .lineLimit(2)
                                    Text(note.lastEdited, style: .date)
                                        .font(.caption2)
                                        .foregroundColor(.gray.opacity(0.7))
                                }
                            }
                        }
                        .onDelete(perform: deleteNote)
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Notes")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        selectedNote = nil
                        showingEditor = true
                    }) {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $showingEditor) {
                NoteEditorView(note: selectedNote) { savedNote in
                    saveOrUpdateNote(savedNote)
                }
            }
            .onAppear {
                loadNotes()
            }
        }
    }
    
    func saveOrUpdateNote(_ note: Note) {
        if let index = notes.firstIndex(where: { $0.id == note.id }) {
            notes[index] = note
        } else {
            notes.append(note)
        }
        persistNotes()
    }
    
    func deleteNote(at offsets: IndexSet) {
        let sorted = notes.sorted(by: { $0.lastEdited > $1.lastEdited })
        let idsToDelete = offsets.map { sorted[$0].id }
        notes.removeAll { idsToDelete.contains($0.id) }
        persistNotes()
    }
    
    func persistNotes() {
        if let encoded = try? JSONEncoder().encode(notes) {
            UserDefaults.standard.set(encoded, forKey: "savedNotes")
        }
    }
    
    func loadNotes() {
        if let data = UserDefaults.standard.data(forKey: "savedNotes"),
           let decoded = try? JSONDecoder().decode([Note].self, from: data) {
            self.notes = decoded
        }
    }
}
