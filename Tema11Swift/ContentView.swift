//
//  ContentView.swift
//  Tema11Swift
//
//  Created by JESUS GARZA on 05/11/25.
//

import SwiftUI

// MARK: - ContentView

/// Vista principal de la aplicación
///
/// **Arquitectura de la App:**
/// Esta es la vista raíz que simplemente muestra BookListView
///
/// **¿Por qué tan simple?**
/// - Separación de responsabilidades: ContentView solo es el contenedor
/// - BookListView maneja toda la lógica de la lista
/// - Facilita agregar tabs o navegación en el futuro
///
/// **Conceptos MVVM implementados:**
/// - Model: Book.swift - Define la estructura de datos
/// - View: BookListView, AddBookView, BookRowView - Presentan la UI
/// - ViewModel: BookViewModel - Maneja la lógica de negocio
///
/// **Flujo de datos en MVVM:**
/// 1. Usuario interactúa con la View (ej: toca "Agregar")
/// 2. View llama métodos del ViewModel (ej: viewModel.addBook())
/// 3. ViewModel actualiza el Model (ej: books.append())
/// 4. ViewModel notifica cambios (@Published)
/// 5. SwiftUI actualiza automáticamente la View
struct ContentView: View {
    var body: some View {
        // Vista principal de la biblioteca de libros
        BookListView()
    }
}

// MARK: - Preview

#Preview {
    ContentView()
}
