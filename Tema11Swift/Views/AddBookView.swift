//
//  AddBookView.swift
//  Tema11Swift
//
//  Created by JESUS GARZA on 05/11/25.
//

import SwiftUI

// MARK: - View: AddBookView

/// Vista con formulario para agregar nuevos libros
///
/// **Conceptos de SwiftUI demostrados:**
/// - @State: Para manejar estado local de la vista
/// - @Binding: Para recibir referencias mutables desde la vista padre
/// - Form: Contenedor optimizado para formularios
/// - Validation: Validación de datos antes de guardar
struct AddBookView: View {
    
    // MARK: - Properties
    
    /// Referencia al ViewModel
    /// **@ObservedObject**: La vista observa cambios en el ViewModel
    @ObservedObject var viewModel: BookViewModel
    
    /// Control para cerrar esta vista
    /// **@Environment**: Accede a valores del entorno de SwiftUI
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - State Properties
    
    /// Estado local para los campos del formulario
    /// **@State**: Cada cambio en estos campos actualiza la UI automáticamente
    /// **private**: Solo esta vista necesita acceder a estos valores
    @State private var title: String = ""
    @State private var author: String = ""
    @State private var selectedGenre: String = BookGenre.fiction.rawValue
    @State private var rating: Double = 4.0
    
    /// Estado para mostrar alertas
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            Form {
                // MARK: - Sección: Información Básica
                Section(header: Text("Información del Libro")) {
                    // Campo: Título
                    TextField("Título", text: $title)
                        .autocorrectionDisabled()
                    
                    // Campo: Autor
                    TextField("Autor", text: $author)
                        .autocorrectionDisabled()
                }
                
                // MARK: - Sección: Categorización
                Section(header: Text("Categoría")) {
                    // Picker: Selección de género
                    /// **Picker**: Permite seleccionar entre opciones predefinidas
                    /// **ForEach**: Genera opciones dinámicamente desde un array
                    Picker("Género", selection: $selectedGenre) {
                        ForEach(BookGenre.allCases.filter { $0 != .all }, id: \.self) { genre in
                            Text(genre.displayName).tag(genre.rawValue)
                        }
                    }
                    .pickerStyle(.menu)
                }
                
                // MARK: - Sección: Calificación
                Section(header: Text("Calificación")) {
                    // Slider para rating
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Rating:")
                            Spacer()
                            // Mostrar rating actual con estrellas
                            HStack(spacing: 2) {
                                ForEach(0..<Int(rating.rounded()), id: \.self) { _ in
                                    Image(systemName: "star.fill")
                                        .foregroundColor(.yellow)
                                        .font(.caption)
                                }
                            }
                            Text(String(format: "%.1f", rating))
                                .foregroundColor(.secondary)
                        }
                        
                        /// **Slider**: Control para seleccionar valores numéricos
                        /// **$rating**: Binding bidireccional - cambios en el slider actualizan rating
                        Slider(value: $rating, in: 1...5, step: 0.5)
                            .accentColor(.yellow)
                    }
                }
                
                // MARK: - Sección: Acciones
                Section {
                    // Botón para agregar libro
                    Button(action: addBook) {
                        HStack {
                            Spacer()
                            Image(systemName: "plus.circle.fill")
                            Text("Agregar Libro")
                            Spacer()
                        }
                    }
                    .disabled(!isValidForm)
                }
            }
            .navigationTitle("Nuevo Libro")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
            }
            .alert("Atención", isPresented: $showingAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(alertMessage)
            }
        }
    }
    
    // MARK: - Computed Properties
    
    /// Valida que el formulario esté completo
    /// **private**: Solo esta vista necesita esta lógica
    private var isValidForm: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty &&
        !author.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    // MARK: - Methods
    
    /// Agrega el libro al ViewModel y cierra la vista
    private func addBook() {
        let success = viewModel.addBook(
            title: title,
            author: author,
            genre: selectedGenre,
            rating: rating
        )
        
        if success {
            // Limpiar campos
            resetForm()
            // Cerrar vista
            dismiss()
        } else {
            alertMessage = "Por favor completa todos los campos"
            showingAlert = true
        }
    }
    
    /// Reinicia el formulario a valores por defecto
    private func resetForm() {
        title = ""
        author = ""
        selectedGenre = BookGenre.fiction.rawValue
        rating = 4.0
    }
}

// MARK: - Preview

#Preview {
    AddBookView(viewModel: BookViewModel())
}
