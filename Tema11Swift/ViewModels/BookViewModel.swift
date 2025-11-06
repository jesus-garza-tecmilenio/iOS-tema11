//
//  BookViewModel.swift
//  Tema11Swift
//
//  Created by JESUS GARZA on 05/11/25.
//

import Foundation
import SwiftUI
import Combine

// MARK: - ViewModel: BookViewModel

/// ViewModel que maneja la lógica de negocio de los libros
///
/// **¿Por qué usar ViewModel en MVVM?**
/// - Separa la lógica de negocio de la vista (separación de responsabilidades)
/// - La Vista solo se preocupa de PRESENTAR datos
/// - El ViewModel se preocupa de MANEJAR y PROCESAR datos
/// - Facilita testing: podemos probar la lógica sin UI
/// - Reutilizable: múltiples vistas pueden usar el mismo ViewModel
///
/// **¿Por qué ObservableObject?**
/// - Permite que SwiftUI observe cambios en el ViewModel
/// - Cuando cambian propiedades @Published, la UI se actualiza automáticamente
/// - Es el "pegamento" entre Model y View en MVVM
class BookViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    /// Lista de todos los libros
    /// **@Published**: Cuando esta propiedad cambia, SwiftUI actualiza automáticamente la UI
    @Published var books: [Book] = []
    
    /// Texto de búsqueda para filtrar libros
    /// **@Published**: Cada tecla que escribe el usuario actualiza la lista filtrada
    @Published var searchText: String = ""
    
    /// Género seleccionado para filtrar
    /// **@Published**: Cuando cambia el Picker, la lista se actualiza automáticamente
    @Published var selectedGenre: String = BookGenre.all.rawValue
    
    // MARK: - Private Properties
    
    /// Key para guardar datos en UserDefaults
    /// **private**: Solo este ViewModel necesita conocer este detalle de implementación
    private let booksKey = "SavedBooks"
    
    // MARK: - Initializer
    
    /// Inicializador que carga los libros guardados al crear el ViewModel
    init() {
        loadBooks()
    }
    
    // MARK: - CRUD Operations
    
    /// Agrega un nuevo libro a la lista
    /// - Parameters:
    ///   - title: Título del libro
    ///   - author: Autor del libro
    ///   - genre: Género literario
    ///   - rating: Calificación (1-5 estrellas)
    /// - Returns: true si se agregó correctamente, false si faltan datos
    @discardableResult
    func addBook(title: String, author: String, genre: String, rating: Double) -> Bool {
        // Validación: no permitir campos vacíos
        guard !title.trimmingCharacters(in: .whitespaces).isEmpty,
              !author.trimmingCharacters(in: .whitespaces).isEmpty,
              !genre.isEmpty else {
            return false
        }
        
        let newBook = Book(title: title, author: author, genre: genre, rating: rating)
        books.append(newBook)
        
        // Guardar automáticamente después de agregar
        saveBooks()
        return true
    }
    
    /// Elimina libros en los índices especificados
    /// - Parameter indexSet: Conjunto de índices a eliminar
    /// **Nota**: IndexSet es usado por List para swipe actions
    func deleteBook(at indexSet: IndexSet) {
        books.remove(atOffsets: indexSet)
        saveBooks()
    }
    
    /// Elimina libros filtrados (usado cuando hay búsqueda/filtro activo)
    /// - Parameter indexSet: Conjunto de índices relativos a la lista filtrada
    func deleteFilteredBook(at indexSet: IndexSet) {
        let filteredBooks = self.filteredBooks()
        let idsToDelete = indexSet.map { filteredBooks[$0].id }
        books.removeAll { book in idsToDelete.contains(book.id) }
        saveBooks()
    }
    
    // MARK: - Filtering & Searching
    
    /// Retorna libros filtrados según búsqueda y género seleccionado
    /// - Returns: Array de libros filtrados
    ///
    /// **¿Por qué una función y no una propiedad computed?**
    /// - Más explícito y claro en la Vista
    /// - Podemos agregar parámetros en el futuro si es necesario
    func filteredBooks() -> [Book] {
        var result = books
        
        // Filtrar por género (si no es "All")
        if selectedGenre != BookGenre.all.rawValue {
            result = result.filter { $0.genre == selectedGenre }
        }
        
        // Filtrar por búsqueda (si hay texto)
        if !searchText.isEmpty {
            result = result.filter { book in
                book.title.localizedCaseInsensitiveContains(searchText) ||
                book.author.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return result
    }
    
    /// Agrupa libros por género para mostrar en secciones
    /// - Returns: Diccionario con género como key y array de libros como value
    ///
    /// **¿Por qué agrupar por género?**
    /// - List de SwiftUI permite secciones para mejor organización visual
    /// - Facilita encontrar libros por categoría
    /// - Demuestra uso de ForEach con datos agrupados
    func booksByGenre() -> [String: [Book]] {
        let filtered = filteredBooks()
        return Dictionary(grouping: filtered) { $0.genre }
    }
    
    /// Retorna géneros disponibles ordenados alfabéticamente
    var availableGenres: [String] {
        let genres = BookGenre.allCases.map { $0.rawValue }
        return genres
    }
    
    /// Cuenta total de libros
    var bookCount: Int {
        return books.count
    }
    
    // MARK: - Persistence (UserDefaults)
    
    /// Guarda los libros en UserDefaults
    ///
    /// **¿Por qué UserDefaults?**
    /// - Simple para datos pequeños como esta app educativa
    /// - No requiere configuración adicional ni frameworks externos
    /// - Perfecto para aprendizaje antes de pasar a CoreData o SwiftData
    ///
    /// **¿Cómo funciona?**
    /// 1. JSONEncoder convierte [Book] a Data (gracias a Codable)
    /// 2. UserDefaults guarda el Data con una key
    /// 3. Los datos persisten entre sesiones de la app
    func saveBooks() {
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(books)
            UserDefaults.standard.set(data, forKey: booksKey)
        } catch {
            print("Error al guardar libros: \(error.localizedDescription)")
        }
    }
    
    /// Carga los libros desde UserDefaults
    ///
    /// **¿Cuándo se llama?**
    /// - En el init() del ViewModel
    /// - Si no hay datos guardados, carga libros de ejemplo para demostración
    func loadBooks() {
        guard let data = UserDefaults.standard.data(forKey: booksKey) else {
            // Primera vez: cargar datos de ejemplo
            books = Book.sampleBooks
            saveBooks()
            return
        }
        
        do {
            let decoder = JSONDecoder()
            books = try decoder.decode([Book].self, from: data)
        } catch {
            print("Error al cargar libros: \(error.localizedDescription)")
            // En caso de error, cargar datos de ejemplo
            books = Book.sampleBooks
        }
    }
    
    /// Reinicia los datos a los libros de ejemplo
    /// Útil para testing o demostración
    func resetToSampleData() {
        books = Book.sampleBooks
        saveBooks()
    }
}
