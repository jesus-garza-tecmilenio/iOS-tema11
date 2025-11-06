//
//  Book.swift
//  Tema11Swift
//
//  Created by JESUS GARZA on 05/11/25.
//

import Foundation

// MARK: - Model: Book

/// Modelo de datos para representar un libro
/// 
/// **¿Por qué Identifiable?**
/// - SwiftUI List y ForEach requieren que los elementos sean identificables únicamente
/// - Identifiable proporciona una propiedad 'id' que SwiftUI usa para rastrear elementos
/// - Esto permite animaciones suaves y actualizaciones eficientes de la UI
///
/// **¿Por qué Codable?**
/// - Codable = Encodable + Decodable
/// - Permite convertir el struct a/desde JSON fácilmente
/// - Necesario para guardar/cargar datos en UserDefaults
struct Book: Identifiable, Codable {
    
    // MARK: - Properties
    
    /// ID único generado automáticamente para cada libro
    /// Identifiable requiere esta propiedad
    let id: UUID
    
    /// Título del libro
    var title: String
    
    /// Autor del libro
    var author: String
    
    /// Género literario (Fiction, Science Fiction, Mystery, Romance, Biography)
    var genre: String
    
    /// Calificación del libro (1.0 - 5.0 estrellas)
    var rating: Double
    
    // MARK: - Initializer
    
    /// Inicializador personalizado para crear un nuevo libro
    /// - Parameters:
    ///   - id: ID único (por defecto se genera automáticamente)
    ///   - title: Título del libro
    ///   - author: Autor del libro
    ///   - genre: Género literario
    ///   - rating: Calificación (1-5 estrellas)
    init(id: UUID = UUID(), title: String, author: String, genre: String, rating: Double) {
        self.id = id
        self.title = title
        self.author = author
        self.genre = genre
        // Aseguramos que el rating esté entre 1.0 y 5.0
        self.rating = min(max(rating, 1.0), 5.0)
    }
}

// MARK: - Sample Data

extension Book {
    /// Datos de ejemplo para testing y desarrollo
    /// Útil para previsualizar vistas en Xcode
    static let sampleBooks: [Book] = [
        Book(title: "1984", author: "George Orwell", genre: "Fiction", rating: 4.8),
        Book(title: "Dune", author: "Frank Herbert", genre: "Science Fiction", rating: 4.7),
        Book(title: "The Hobbit", author: "J.R.R. Tolkien", genre: "Fiction", rating: 4.9),
        Book(title: "Murder on the Orient Express", author: "Agatha Christie", genre: "Mystery", rating: 4.5),
        Book(title: "Foundation", author: "Isaac Asimov", genre: "Science Fiction", rating: 4.6),
        Book(title: "Pride and Prejudice", author: "Jane Austen", genre: "Romance", rating: 4.7),
        Book(title: "The Da Vinci Code", author: "Dan Brown", genre: "Mystery", rating: 4.3),
        Book(title: "Steve Jobs", author: "Walter Isaacson", genre: "Biography", rating: 4.5),
        Book(title: "Becoming", author: "Michelle Obama", genre: "Biography", rating: 4.8),
        Book(title: "The Martian", author: "Andy Weir", genre: "Science Fiction", rating: 4.7)
    ]
}

// MARK: - Genre Enum

/// Enumeración de géneros disponibles
/// Facilita el manejo de géneros y evita strings hardcodeados
enum BookGenre: String, CaseIterable {
    case all = "All"
    case fiction = "Fiction"
    case scienceFiction = "Science Fiction"
    case mystery = "Mystery"
    case romance = "Romance"
    case biography = "Biography"
    
    /// Nombre display para la UI
    var displayName: String {
        return self.rawValue
    }
}
