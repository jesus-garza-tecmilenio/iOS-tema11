//
//  BookRowView.swift
//  Tema11Swift
//
//  Created by JESUS GARZA on 05/11/25.
//

import SwiftUI

// MARK: - View: BookRowView

/// Vista que representa una fila individual de libro en la lista
///
/// **¿Por qué separar en un componente?**
/// - Reutilizable: podemos usar esta vista en múltiples lugares
/// - Mantenible: cambios en el diseño solo se hacen aquí
/// - Testeable: podemos previsualizar solo esta fila
/// - Composición: SwiftUI favorece vistas pequeñas y componibles
struct BookRowView: View {
    
    // MARK: - Properties
    
    /// El libro a mostrar
    /// **let**: inmutable, la fila no modifica el libro
    let book: Book
    
    // MARK: - Body
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Icono del libro
            Image(systemName: "book.fill")
                .font(.title2)
                .foregroundColor(genreColor)
                .frame(width: 40)
            
            // Información del libro
            VStack(alignment: .leading, spacing: 4) {
                // Título
                Text(book.title)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                // Autor
                Text(book.author)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                // Género y rating
                HStack(spacing: 8) {
                    // Badge del género
                    Text(book.genre)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(genreColor.opacity(0.2))
                        .foregroundColor(genreColor)
                        .cornerRadius(8)
                    
                    // Rating con estrellas
                    HStack(spacing: 2) {
                        ForEach(0..<5) { index in
                            Image(systemName: starIcon(for: index))
                                .font(.caption)
                                .foregroundColor(.yellow)
                        }
                        
                        Text(String(format: "%.1f", book.rating))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
    
    // MARK: - Helper Methods
    
    /// Determina qué icono de estrella mostrar según el rating
    /// - Parameter index: Índice de la estrella (0-4)
    /// - Returns: Nombre del SF Symbol a usar
    private func starIcon(for index: Int) -> String {
        let starValue = Double(index) + 1.0
        if book.rating >= starValue {
            return "star.fill"
        } else if book.rating >= starValue - 0.5 {
            return "star.leadinghalf.filled"
        } else {
            return "star"
        }
    }
    
    /// Color asociado al género del libro
    /// Ayuda a identificar visualmente los géneros
    private var genreColor: Color {
        switch book.genre {
        case "Fiction":
            return .blue
        case "Science Fiction":
            return .purple
        case "Mystery":
            return .orange
        case "Romance":
            return .pink
        case "Biography":
            return .green
        default:
            return .gray
        }
    }
}

// MARK: - Preview

#Preview {
    VStack {
        BookRowView(book: Book.sampleBooks[0])
        BookRowView(book: Book.sampleBooks[1])
        BookRowView(book: Book.sampleBooks[3])
    }
    .padding()
}
