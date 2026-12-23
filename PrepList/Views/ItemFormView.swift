//
//  ItemFormView.swift
//  PrepList
//
//  Created by Sam on 22/12/26.
//

import SwiftUI
import SwiftData

struct ItemFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let itemToEdit: ChecklistItem?

    @State private var title = ""
    @State private var note = ""
    @State private var category: ItemCategory = .hygiene

    //Inicializacion si se manda nil se va a crear, caso contrario se edita
    init(itemToEdit: ChecklistItem? = nil) {
        self.itemToEdit = itemToEdit
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Datos del pendiente") {
                    TextField("Título (ej. Pasta de dientes)", text: $title)
                    Picker("Categoría", selection: $category) {
                        ForEach(ItemCategory.allCases) { option in
                            Text(option.rawValue).tag(option)
                        }
                    }
                }

                Section("Nota opcional") {
                    TextField("Ej. Tamaño grande", text: $note, axis: .vertical)
                        .lineLimit(3...5)
                }
            }
            .navigationTitle(itemToEdit == nil ? "Nuevo pendiente" : "Editar pendiente")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") {
                        save()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear {
                if let itemToEdit {
                    title = itemToEdit.title
                    note = itemToEdit.note ?? ""
                    category = itemToEdit.category
                }
            }
        }
    }

    private func save() {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanNote = note.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalNote = cleanNote.isEmpty ? nil : cleanNote

        if let itemToEdit {
            itemToEdit.title = cleanTitle
            itemToEdit.note = finalNote
            itemToEdit.category = category
        } else {
            let newItem = ChecklistItem(
                title: cleanTitle,
                note: finalNote,
                isCompleted: false,
                category: category,
            )
            modelContext.insert(newItem)
        }

        dismiss()
    }
}

#Preview {
    ItemFormView()
        .modelContainer(for: ChecklistItem.self, inMemory: true)
}
