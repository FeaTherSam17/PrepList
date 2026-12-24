import SwiftUI
import SwiftData

struct ItemFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let itemToEdit: ChecklistItem?

    @State private var title = ""
    @State private var note = ""
    @State private var category: ItemCategory = .hygiene

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    init(itemToEdit: ChecklistItem? = nil) {
        self.itemToEdit = itemToEdit
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text(itemToEdit == nil ? "Nuevo pendiente" : "Editar pendiente")
                        .font(AppTheme.heading(size: 26))
                        .foregroundStyle(AppTheme.primaryNavy)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Título")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppTheme.primaryNavy)

                        TextField("Ej. Pasta de dientes", text: $title)
                            .styledInputField()
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Categoría")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppTheme.primaryNavy)

                        Menu {
                            ForEach(ItemCategory.allCases) { option in
                                Button(option.rawValue) {
                                    category = option
                                }
                            }
                        } label: {
                            HStack {
                                Text(category.rawValue)
                                    .foregroundStyle(.primary)
                                Spacer()
                                Image(systemName: "chevron.down")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(AppTheme.secondaryText)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .background(AppTheme.inputBackground)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(AppTheme.border, lineWidth: 1)
                            )
                        }
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Nota (opcional)")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppTheme.primaryNavy)

                        TextField("Ej. Tamaño grande", text: $note, axis: .vertical)
                            .lineLimit(3...5)
                            .styledInputField()
                    }

                    Button {
                        save()
                    } label: {
                        Text(itemToEdit == nil ? "Agregar" : "Guardar cambios")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(AppTheme.buttonNavy)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .disabled(!canSave)
                    .opacity(canSave ? 1 : 0.6)
                    .padding(.top, 4)
                }
                .padding(18)
                .background(AppTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(AppTheme.border, lineWidth: 1)
                )
                .padding(.horizontal, 18)
                .padding(.top, 12)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .scrollDismissesKeyboard(.interactively)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") {
                        dismiss()
                    }
                    .foregroundStyle(AppTheme.primaryNavy)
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
        guard !cleanTitle.isEmpty else { return }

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
                category: category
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
