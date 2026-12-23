import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ChecklistItem.createdAt) private var items: [ChecklistItem]

    @State private var viewModel = ChecklistViewModel()
    @State private var isShowingAddSheet = false
    @State private var itemToEdit: ChecklistItem?

    var body: some View {
        @Bindable var viewModel = viewModel

        let completed = viewModel.completedCount(in: items)
        let progress = viewModel.progress(in: items)
        let percentage = Int((progress * 100).rounded())
        let groupedSections = viewModel.groupedItems(from: items)

        NavigationStack {
            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 12) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("\(completed) de \(items.count) listos")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text("\(percentage)%")
                                .font(.subheadline.weight(.semibold))
                        }
                        ProgressView(value: progress)
                    }

                    Picker("Filtro", selection: $viewModel.selectedFilter) {
                        ForEach(ItemFilter.allCases) { filter in
                            Text(filter.rawValue).tag(filter)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                .padding(.horizontal)
                .padding(.vertical, 10)

                if items.isEmpty {
                    ContentUnavailableView(
                        "Sin pendientes",
                        systemImage: "checklist",
                        description: Text("Toca + para agregar tu primer elemento.")
                    )
                    .frame(maxHeight: .infinity)
                } else if groupedSections.isEmpty {
                    ContentUnavailableView(
                        "Sin resultados",
                        systemImage: "magnifyingglass",
                        description: Text("Prueba otro filtro o cambia el texto de búsqueda.")
                    )
                    .frame(maxHeight: .infinity)
                } else {
                    List {
                        ForEach(groupedSections, id: \.category) { group in
                            Section {
                                ForEach(group.items) { item in
                                    itemRow(for: item)
                                }
                            } header: {
                                HStack {
                                    Text(group.category.rawValue)
                                    Spacer()
                                    Text("\(viewModel.completedCount(in: group.items))/\(group.items.count)")
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("PrepList")
            .searchable(text: $viewModel.searchText, prompt: "Buscar pendiente")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isShowingAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $isShowingAddSheet) {
                ItemFormView()
            }
            .sheet(item: $itemToEdit) { item in
                ItemFormView(itemToEdit: item)
            }
        }
    }

    private func itemRow(for item: ChecklistItem) -> some View {
        HStack(spacing: 12) {
            Button {
                item.isCompleted.toggle()
            } label: {
                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(item.isCompleted ? .green : .secondary)
            }
            .buttonStyle(.plain)

            Button {
                itemToEdit = item
            } label: {
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.title)
                        .strikethrough(item.isCompleted)
                        .foregroundStyle(item.isCompleted ? .secondary : .primary)

                    if let note = item.note {
                        Text(note)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive) {
                modelContext.delete(item)
            } label: {
                Label("Eliminar", systemImage: "trash")
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: ChecklistItem.self, inMemory: true)
}
