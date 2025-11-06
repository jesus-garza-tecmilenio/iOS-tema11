//
//  BookListView.swift
//  Tema11Swift
//
//  Created by JESUS GARZA on 05/11/25.
//

import SwiftUI

// MARK: - View: BookListView

/// Vista principal que muestra la lista de libros
///
/// **¿Por qué usar List en lugar de ScrollView?**
/// 1. **Optimización automática**: List recicla celdas (como UITableView)
/// 2. **Swipe actions**: List tiene soporte nativo para swipe actions
/// 3. **Secciones**: List maneja secciones de forma nativa y eficiente
/// 4. **Selección**: List tiene API para manejar selección de elementos
/// 5. **Accesibilidad**: List tiene mejor soporte de accesibilidad por defecto
/// 6. **Menos código**: No necesitamos LazyVStack, ScrollView, etc.
///
/// **ScrollView es mejor cuando:**
/// - Necesitas layouts complejos o personalizados
/// - Quieres mezclar múltiples tipos de contenido
/// - Necesitas control total del scroll
///
/// **List es mejor cuando:**
/// - Tienes datos tabulares (como esta app)
/// - Necesitas swipe actions
/// - Quieres secciones
/// - La performance es importante (muchos elementos)
struct BookListView: View {
    
    // MARK: - Properties
    
    /// Referencia al ViewModel
    /// **@StateObject**: Crea y mantiene el ViewModel durante el ciclo de vida de la vista
    /// La vista es "dueña" del ViewModel
    @StateObject private var viewModel = BookViewModel()
    
    /// Control para mostrar/ocultar la vista de agregar libro
    @State private var showingAddBook = false
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // MARK: - Sección: Filtros
                filterSection
                
                // MARK: - Sección: Lista de Libros
                if viewModel.filteredBooks().isEmpty {
                    emptyStateView
                } else {
                    booksList
                }
            }
            .navigationTitle("Mi Biblioteca")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingAddBook = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
                
                ToolbarItem(placement: .secondaryAction) {
                    Menu {
                        Button {
                            viewModel.resetToSampleData()
                        } label: {
                            Label("Reiniciar Datos", systemImage: "arrow.clockwise")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .sheet(isPresented: $showingAddBook) {
                AddBookView(viewModel: viewModel)
            }
        }
    }
    
    // MARK: - View Components
    
    /// Sección de filtros (búsqueda y género)
    private var filterSection: some View {
        VStack(spacing: 12) {
            // Campo de búsqueda
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                
                /// **TextField con binding**: Cambios en el texto actualizan automáticamente viewModel.searchText
                TextField("Buscar por título o autor", text: $viewModel.searchText)
                    .textFieldStyle(.plain)
                    .autocorrectionDisabled()
                
                if !viewModel.searchText.isEmpty {
                    Button {
                        viewModel.searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(10)
            .background(Color(.systemGray6))
            .cornerRadius(10)
            
            // Picker de género
            Picker("Género", selection: $viewModel.selectedGenre) {
                /// **ForEach**: Genera opciones dinámicamente
                /// Cada cambio en el Picker actualiza automáticamente la lista
                ForEach(viewModel.availableGenres, id: \.self) { genre in
                    Text(genre).tag(genre)
                }
            }
            .pickerStyle(.segmented)
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(Color(.systemBackground))
    }
    
    /// Lista de libros agrupados por género
    /// **List**: Componente optimizado para mostrar colecciones de datos
    private var booksList: some View {
        List {
            /// **ForEach con diccionario**: Genera secciones dinámicamente
            /// Dictionary.keys.sorted() asegura orden consistente
            ForEach(viewModel.booksByGenre().keys.sorted(), id: \.self) { genre in
                if let books = viewModel.booksByGenre()[genre], !books.isEmpty {
                    Section(header: sectionHeader(for: genre, count: books.count)) {
                        /// **ForEach anidado**: Genera filas dentro de cada sección
                        /// book.id es usado por SwiftUI para rastrear cada elemento
                        ForEach(books) { book in
                            BookRowView(book: book)
                        }
                        /// **onDelete**: Swipe action nativo de List
                        /// SwiftUI maneja la animación automáticamente
                        .onDelete { indexSet in
                            deleteBooks(in: genre, at: indexSet)
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }
    
    /// Vista mostrada cuando no hay libros
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: "books.vertical")
                .font(.system(size: 70))
                .foregroundColor(.secondary)
            
            Text("No hay libros")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text(emptyStateMessage)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Button {
                showingAddBook = true
            } label: {
                Label("Agregar Libro", systemImage: "plus.circle.fill")
                    .font(.headline)
            }
            .buttonStyle(.borderedProminent)
            .padding(.top, 10)
            
            Spacer()
        }
    }
    
    /// Header personalizado para cada sección
    private func sectionHeader(for genre: String, count: Int) -> some View {
        HStack {
            Text(genre)
                .font(.headline)
            Spacer()
            Text("\(count)")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
    
    // MARK: - Helper Methods
    
    /// Mensaje para el estado vacío dependiendo de filtros activos
    private var emptyStateMessage: String {
        if !viewModel.searchText.isEmpty {
            return "No se encontraron libros que coincidan con '\(viewModel.searchText)'"
        } else if viewModel.selectedGenre != BookGenre.all.rawValue {
            return "No tienes libros en la categoría '\(viewModel.selectedGenre)'"
        } else {
            return "Comienza agregando tu primer libro a la biblioteca"
        }
    }
    
    /// Elimina libros de un género específico
    /// - Parameters:
    ///   - genre: Género de los libros a eliminar
    ///   - indexSet: Índices de los libros en ese género
    private func deleteBooks(in genre: String, at indexSet: IndexSet) {
        guard let booksInGenre = viewModel.booksByGenre()[genre] else { return }
        
        // Obtener IDs de los libros a eliminar
        let idsToDelete = indexSet.map { booksInGenre[$0].id }
        
        // Eliminar del viewModel
        viewModel.books.removeAll { book in idsToDelete.contains(book.id) }
        
        // Guardar cambios
        viewModel.saveBooks()
    }
}

// MARK: - Preview

#Preview {
    BookListView()
}
