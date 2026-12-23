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
        let percentage = Int((progress * 100).rounded())
        let groupedSections = viewModel.groupedItems(from: items)

        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                headerSection
                progressCard(completed: completed, total: items.count, progress: progress, percentage: percentage)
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
                        categoryCard(category: group.category, categoryItems: group.items)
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

    // MARK: - Subvistas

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

    private func progressCard(completed: Int, total: Int, progress: Double, percentage: Int) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("\(completed) de \(total) listos")
                    .font(AppTheme.heading(size: 19))
                    .foregroundStyle(AppTheme.primaryNavy)
                Spacer()
                Text("\(percentage)%")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.primaryNavy)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(AppTheme.progressTrack)

                    Capsule()
                        .fill(AppTheme.sageGreen)
                        .frame(width: geo.size.width * progress)
                        .animation(.easeInOut(duration: 0.25), value: progress)
                }
            }
            .frame(height: 10)
        }
        .padding(16)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(AppTheme.border, lineWidth: 1)
        )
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

            VStack(alignment: .leading, spacing: 6) {
                Text("Categoría")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.primaryNavy)

                Menu {
                    ForEach(ItemCategory.allCases) { option in
                        Button(option.rawValue) {
                            newCategory = option
                        }
                    }
                } label: {
                    HStack {
                        Text(newCategory.rawValue)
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
        .padding(18)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(AppTheme.border, lineWidth: 1)
        )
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

    private func categoryCard(category: ItemCategory, categoryItems: [ChecklistItem]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(category.rawValue)
                    .font(AppTheme.heading(size: 26))
                    .foregroundStyle(AppTheme.primaryNavy)
                Spacer()
                Text("\(viewModel.completedCount(in: categoryItems))/\(categoryItems.count)")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryText)
            }
            .padding(.horizontal, 4)

            VStack(spacing: 0) {
                ForEach(Array(categoryItems.enumerated()), id: \.element.id) { index, item in
                    itemRow(for: item)

                    if index < categoryItems.count - 1 {
                        Rectangle()
                            .fill(AppTheme.divider)
                            .frame(height: 1)
                            .padding(.horizontal, 14)
                    }
                }
            }
            .background(AppTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(AppTheme.border, lineWidth: 1)
            )
        }
    }

    private func itemRow(for item: ChecklistItem) -> some View {
        HStack(spacing: 14) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    item.isCompleted.toggle()
                }
            } label: {
                ZStack {
                    Circle()
                        .fill(item.isCompleted ? AppTheme.sageGreen : AppTheme.uncheckedFill)
                        .frame(width: 28, height: 28)
                        .overlay(
                            Circle()
                                .stroke(item.isCompleted ? Color.clear : AppTheme.uncheckedBorder, lineWidth: 1.2)
                        )

                    if item.isCompleted {
                        Image(systemName: "checkmark")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.white)
                    }
                }
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .font(.body)
                    .foregroundStyle(item.isCompleted ? AppTheme.completedText : .primary)
                    .strikethrough(item.isCompleted, color: AppTheme.completedText)

                if let note = item.note {
                    Text(note)
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 14) {
                Button {
                    itemToEdit = item
                } label: {
                    Image(systemName: "pencil")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                        .padding(4)
                }
                .buttonStyle(.plain)

                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        modelContext.delete(item)
                    }
                } label: {
                    Image(systemName: "trash")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                        .padding(4)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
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
        .padding(24)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(AppTheme.border, lineWidth: 1)
        )
    }

    // MARK: - Acciones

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

private extension View {
    func styledInputField() -> some View {
        self
            .font(.subheadline)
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

#Preview {
    ContentView()
        .modelContainer(for: ChecklistItem.self, inMemory: true)
}
