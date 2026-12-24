import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ChecklistItem.createdAt) private var items: [ChecklistItem]

    @State private var viewModel = ChecklistViewModel()
    @State private var itemToEdit: ChecklistItem?

    @State private var newTitle = ""
    @State private var newNote = ""
    @State private var newCategory: ItemCategory = .hygiene

    private var canAddItem: Bool {
        !newTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        let completed = viewModel.completedCount(in: items)
        let progress = viewModel.progress(in: items)
        let groupedSections = viewModel.groupedItems(from: items)

        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                headerSection

                ProgressCardView(
                    completed: completed,
                    total: items.count,
                    progress: progress
                )

                addItemCard
                filterPills
                searchField(text: $viewModel.searchText)

                if items.isEmpty {
                    emptyStateCard(
                        icon: "checklist",
                        title: "Sin pendientes todavía",
                        message: "Agrega tu primer básico desde la tarjeta de arriba."
                    )
                } else if groupedSections.isEmpty {
                    emptyStateCard(
                        icon: "magnifyingglass",
                        title: "Sin resultados",
                        message: "Prueba otro filtro o cambia el texto de búsqueda."
                    )
                } else {
                    ForEach(groupedSections, id: \.category) { group in
                        CategoryCardView(
                            category: group.category,
                            items: group.items,
                            completedCount: viewModel.completedCount(in: group.items),
                            onToggle: { item in
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    item.isCompleted.toggle()
                                }
                            },
                            onEdit: { item in
                                itemToEdit = item
                            },
                            onDelete: { item in
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    modelContext.delete(item)
                                }
                            }
                        )
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 16)
            .padding(.bottom, 32)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .scrollDismissesKeyboard(.interactively)
        .sheet(item: $itemToEdit) { item in
            ItemFormView(itemToEdit: item)
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("PrepList")
                .font(AppTheme.heading(size: 36))
                .foregroundStyle(AppTheme.primaryNavy)

            Text("Tu lista de básicos por categoría — ve tachando lo que ya tengas")
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryText)
        }
    }

    private var addItemCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Agregar algo más")
                .font(AppTheme.heading(size: 24))
                .foregroundStyle(AppTheme.primaryNavy)

            VStack(alignment: .leading, spacing: 6) {
                Text("¿Qué falta?")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.primaryNavy)

                TextField("Ej. detergente, toallas, café...", text: $newTitle)
                    .styledInputField()
            }

            CategoryPickerField(selection: $newCategory)

            VStack(alignment: .leading, spacing: 6) {
                Text("Nota (opcional)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.primaryNavy)

                TextField("Ej. tamaño grande o marca favorita", text: $newNote)
                    .styledInputField()
            }

            Button {
                addItem()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "plus")
                        .font(.subheadline.weight(.bold))
                    Text("Agregar a la lista")
                        .font(.subheadline.weight(.semibold))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(AppTheme.buttonNavy)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .disabled(!canAddItem)
            .opacity(canAddItem ? 1 : 0.6)
        }
        .cardStyle()
    }

    private var filterPills: some View {
        HStack(spacing: 10) {
            ForEach(ItemFilter.allCases) { filter in
                let isSelected = viewModel.selectedFilter == filter

                Button {
                    withAnimation(.easeInOut(duration: 0.18)) {
                        viewModel.selectedFilter = filter
                    }
                } label: {
                    Text(filter.rawValue)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(isSelected ? .white : AppTheme.secondaryText)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 9)
                        .background(isSelected ? AppTheme.primaryNavy : Color.white)
                        .clipShape(Capsule())
                        .overlay(
                            Capsule()
                                .stroke(isSelected ? Color.clear : AppTheme.border, lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
            }
            Spacer()
        }
    }

    private func searchField(text: Binding<String>) -> some View {
        HStack(spacing: 8) {
            TextField("Buscar en la lista...", text: text)
                .font(.subheadline)

            if !text.wrappedValue.isEmpty {
                Button {
                    text.wrappedValue = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(AppTheme.secondaryText.opacity(0.6))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(AppTheme.border, lineWidth: 1)
        )
    }

    private func emptyStateCard(icon: String, title: String, message: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(AppTheme.secondaryText)
            Text(title)
                .font(.headline)
                .foregroundStyle(AppTheme.primaryNavy)
            Text(message)
                .font(.caption)
                .foregroundStyle(AppTheme.secondaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .cardStyle(padding: 24)
    }

    private func addItem() {
        let cleanTitle = newTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanTitle.isEmpty else { return }

        let cleanNote = newNote.trimmingCharacters(in: .whitespacesAndNewlines)
        let newItem = ChecklistItem(
            title: cleanTitle,
            note: cleanNote.isEmpty ? nil : cleanNote,
            isCompleted: false,
            category: newCategory
        )

        withAnimation(.easeInOut(duration: 0.2)) {
            modelContext.insert(newItem)
        }

        newTitle = ""
        newNote = ""
    }
}

#Preview {
    ContentView()
        .modelContainer(for: ChecklistItem.self, inMemory: true)
}
