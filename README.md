# Tema 11 Swift - Gestor de Libros Favoritos

Una aplicación educativa en SwiftUI que demuestra los conceptos del **Tema 11: Tablas I** (Arquitectura MVVM, List, ForEach, ScrollView).

![Swift](https://img.shields.io/badge/Swift-5.9-orange.svg)
![SwiftUI](https://img.shields.io/badge/SwiftUI-iOS%2017-blue.svg)
![Xcode](https://img.shields.io/badge/Xcode-15.0-blue.svg)

---

## 📚 Índice

- [Descripción](#-descripción)
- [Conceptos Implementados](#-conceptos-implementados)
- [Arquitectura MVVM](#-arquitectura-mvvm)
- [Estructura del Proyecto](#-estructura-del-proyecto)
- [Características Principales](#-características-principales)
- [List vs ScrollView](#-list-vs-scrollview)
- [Cómo Ejecutar](#-cómo-ejecutar)
- [Buenas Prácticas Aplicadas](#-buenas-prácticas-aplicadas)
- [Cómo Extender la Aplicación](#-cómo-extender-la-aplicación)
- [Referencias](#-referencias)

---

## 📖 Descripción

**Gestor de Libros Favoritos** es una aplicación que permite:
- ✅ Ver lista de libros organizados por género
- ✅ Agregar nuevos libros con título, autor, género y calificación
- ✅ Eliminar libros con swipe actions
- ✅ Buscar libros por título o autor
- ✅ Filtrar libros por género
- ✅ Persistir datos usando UserDefaults

Esta app está diseñada con fines **educativos** para enseñar conceptos de SwiftUI y arquitectura de software.

---

## 🎯 Conceptos Implementados

### Del Tema 11: Tablas I

1. **Arquitectura MVVM (Model-View-ViewModel)**
   - Separación clara de responsabilidades
   - Model con datos puros (Book.swift)
   - ViewModel con lógica de negocio (BookViewModel.swift)
   - Views con presentación (BookListView, AddBookView, BookRowView)

2. **List (en lugar de ScrollView)**
   - Optimización automática de rendimiento
   - Soporte nativo para swipe actions
   - Secciones organizadas
   - Reciclaje de celdas automático

3. **ForEach**
   - Generación dinámica de vistas
   - Iteración sobre colecciones
   - ForEach anidado para secciones

4. **SwiftUI Components**
   - TextField con bindings bidireccionales
   - Picker para selección de opciones
   - Slider para valores numéricos
   - Form para formularios

### Conceptos Adicionales de SwiftUI

5. **Property Wrappers**
   - `@StateObject`: Para crear y mantener el ViewModel
   - `@ObservedObject`: Para observar el ViewModel
   - `@Published`: Para notificar cambios automáticamente
   - `@State`: Para estado local de vistas
   - `@Environment`: Para acceder a valores del entorno

6. **Protocolos de Swift**
   - `Identifiable`: Para identificar elementos en List
   - `Codable`: Para serialización JSON
   - `ObservableObject`: Para hacer el ViewModel observable

7. **Persistencia**
   - UserDefaults para guardar/cargar datos
   - JSONEncoder/JSONDecoder para serialización

---

## 🏗️ Arquitectura MVVM

### ¿Qué es MVVM?

**MVVM (Model-View-ViewModel)** es un patrón de arquitectura que separa la lógica de negocio de la interfaz de usuario.

```
┌─────────────────────────────────────────────────┐
│                    VIEW                          │
│  (BookListView, AddBookView, BookRowView)       │
│  - Presenta datos al usuario                    │
│  - Captura interacciones del usuario            │
│  - NO contiene lógica de negocio                │
└─────────────────┬───────────────────────────────┘
                  │
                  │ observa cambios (@Published)
                  │ llama métodos
                  ▼
┌─────────────────────────────────────────────────┐
│                 VIEWMODEL                        │
│             (BookViewModel)                      │
│  - Contiene lógica de negocio                   │
│  - Maneja el estado de la aplicación            │
│  - Transforma datos del Model para la View      │
│  - NO conoce detalles de la UI                  │
└─────────────────┬───────────────────────────────┘
                  │
                  │ lee/modifica
                  ▼
┌─────────────────────────────────────────────────┐
│                   MODEL                          │
│                 (Book)                           │
│  - Estructura de datos pura                     │
│  - Sin lógica de negocio                        │
│  - Inmutable (struct con let/var)               │
└─────────────────────────────────────────────────┘
```

### Flujo de Datos en MVVM

```
Usuario toca "Agregar Libro"
         ↓
   View captura evento
         ↓
   View llama viewModel.addBook()
         ↓
   ViewModel valida datos
         ↓
   ViewModel actualiza Model (books.append())
         ↓
   ViewModel notifica cambios (@Published)
         ↓
   SwiftUI actualiza View automáticamente
         ↓
   Usuario ve el nuevo libro en la lista
```

### Ventajas de MVVM

✅ **Separación de responsabilidades**: Cada capa tiene un propósito claro
✅ **Testeable**: Podemos probar el ViewModel sin UI
✅ **Reutilizable**: El ViewModel puede usarse en múltiples vistas
✅ **Mantenible**: Cambios en la UI no afectan la lógica
✅ **Escalable**: Fácil agregar nuevas características

---

## 📁 Estructura del Proyecto

```
Tema11Swift/
│
├── Tema11SwiftApp.swift          # Punto de entrada de la app
├── ContentView.swift              # Vista raíz (contenedor)
│
├── Models/
│   └── Book.swift                 # Model: Estructura de datos
│       - struct Book (Identifiable, Codable)
│       - enum BookGenre
│       - Datos de ejemplo
│
├── ViewModels/
│   └── BookViewModel.swift        # ViewModel: Lógica de negocio
│       - @Published properties
│       - Métodos CRUD (Create, Read, Update, Delete)
│       - Filtrado y búsqueda
│       - Persistencia con UserDefaults
│
├── Views/
│   ├── BookListView.swift         # Vista principal con List
│   │   - Muestra libros en secciones por género
│   │   - Búsqueda y filtrado
│   │   - Swipe actions para eliminar
│   │
│   ├── AddBookView.swift          # Vista para agregar libros
│   │   - Formulario con TextField, Picker, Slider
│   │   - Validación de datos
│   │
│   └── BookRowView.swift          # Vista de fila individual
│       - Composición de vistas (HStack, VStack)
│       - Iconos, texto, badges, rating
│
└── README.md                      # Este archivo
```

---

## ✨ Características Principales

### 1. Lista de Libros con Secciones

```swift
List {
    ForEach(viewModel.booksByGenre().keys.sorted(), id: \.self) { genre in
        Section(header: Text(genre)) {
            ForEach(books) { book in
                BookRowView(book: book)
            }
            .onDelete { indexSet in
                // Eliminar libro
            }
        }
    }
}
```

**Conceptos:**
- `List`: Contenedor optimizado para listas
- `ForEach`: Iteración dinámica sobre colecciones
- `Section`: Agrupa elementos relacionados
- `.onDelete`: Swipe action nativo

### 2. Búsqueda en Tiempo Real

```swift
TextField("Buscar", text: $viewModel.searchText)
```

**Conceptos:**
- `$viewModel.searchText`: Binding bidireccional
- Cada tecla actualiza el ViewModel
- El ViewModel filtra automáticamente
- SwiftUI actualiza la lista en tiempo real

### 3. Filtrado por Género

```swift
Picker("Género", selection: $viewModel.selectedGenre) {
    ForEach(genres, id: \.self) { genre in
        Text(genre).tag(genre)
    }
}
```

**Conceptos:**
- `Picker`: Selector de opciones
- `ForEach`: Genera opciones dinámicamente
- Binding actualiza el filtro automáticamente

### 4. Persistencia de Datos

```swift
// Guardar
let encoder = JSONEncoder()
let data = try encoder.encode(books)
UserDefaults.standard.set(data, forKey: "SavedBooks")

// Cargar
let decoder = JSONDecoder()
books = try decoder.decode([Book].self, from: data)
```

**Conceptos:**
- `Codable`: Protocolo para serialización
- `UserDefaults`: Almacenamiento simple de datos
- `JSONEncoder/Decoder`: Conversión a/desde JSON

---

## 📊 List vs ScrollView

### ¿Cuándo usar List?

✅ **Usa List cuando:**
- Tienes datos tabulares (filas de información similar)
- Necesitas swipe actions (eliminar, editar)
- Quieres secciones organizadas
- Tienes muchos elementos (100+)
- Necesitas selección de elementos
- Priorizas la performance

**Ventajas de List:**
- ♻️ Reciclaje automático de celdas (como UITableView)
- 🚀 Optimización de memoria y rendimiento
- 👆 Swipe actions nativos
- 📂 Soporte nativo para secciones
- ♿ Mejor accesibilidad por defecto
- 📝 Menos código

### ¿Cuándo usar ScrollView?

✅ **Usa ScrollView cuando:**
- Necesitas layouts complejos o personalizados
- Quieres mezclar diferentes tipos de contenido
- Necesitas control total del scroll
- Tienes pocos elementos (< 50)
- Quieres animaciones personalizadas

**Ejemplo de esta app con ScrollView:**

```swift
// ❌ Menos eficiente para listas grandes
ScrollView {
    LazyVStack {
        ForEach(books) { book in
            BookRowView(book: book)
                .swipeActions { /* No es nativo */ }
        }
    }
}

// ✅ Mejor opción: List
List {
    ForEach(books) { book in
        BookRowView(book: book)
    }
    .onDelete { indexSet in /* Swipe nativo */ }
}
```

### Comparación Técnica

| Característica        | List                  | ScrollView + LazyVStack |
|-----------------------|-----------------------|-------------------------|
| Reciclaje de celdas   | ✅ Automático         | ❌ Manual               |
| Swipe actions         | ✅ Nativo             | ⚠️ Personalizado        |
| Secciones             | ✅ Nativo             | ⚠️ Personalizado        |
| Performance (1000+)   | ✅ Excelente          | ⚠️ Requiere optimización|
| Layouts complejos     | ⚠️ Limitado           | ✅ Totalmente flexible  |
| Código necesario      | ✅ Mínimo             | ⚠️ Más verboso          |

---

## 🚀 Cómo Ejecutar

### Requisitos

- macOS Sonoma 14.0 o superior
- Xcode 15.0 o superior
- iOS 17.0+ (simulador o dispositivo)

### Pasos

1. **Clonar/Abrir el proyecto:**
   ```bash
   cd /ruta/al/proyecto
   open Tema11Swift.xcodeproj
   ```

2. **Seleccionar el target:**
   - En Xcode, selecciona el simulador o dispositivo
   - Recomendado: iPhone 15 Pro (simulador)

3. **Compilar y ejecutar:**
   - Presiona `Cmd + R`
   - O haz clic en el botón ▶️ de Xcode

4. **Probar la app:**
   - La app carga con 10 libros de ejemplo
   - Prueba agregar, eliminar, buscar y filtrar libros
   - Cierra y vuelve a abrir: los datos persisten

---

## 💎 Buenas Prácticas Aplicadas

### 1. Separación de Responsabilidades

```
✅ Model: Solo datos (struct Book)
✅ ViewModel: Solo lógica (class BookViewModel)
✅ View: Solo presentación (BookListView, etc.)
```

### 2. Nombres Descriptivos

```swift
// ❌ Mal
var items: [Book]
func add(_ b: Book)
var txt: String

// ✅ Bien
var books: [Book]
func addBook(title: String, author: String, ...)
var searchText: String
```

### 3. Encapsulación

```swift
// ✅ private cuando solo la clase necesita acceso
private let booksKey = "SavedBooks"
private func validateForm() -> Bool

// ✅ public para API expuesta
func addBook(title: String, ...)
func deleteBook(at: IndexSet)
```

### 4. Comentarios Educativos

```swift
/// Guarda los libros en UserDefaults
///
/// **¿Por qué UserDefaults?**
/// - Simple para datos pequeños
/// - No requiere configuración adicional
/// - Perfecto para aprendizaje
func saveBooks() { ... }
```

### 5. Organización con MARK

```swift
// MARK: - Properties
// MARK: - Initializer
// MARK: - CRUD Operations
// MARK: - Helper Methods
```

### 6. Protocol-Oriented Programming

```swift
// Book conforma a Identifiable y Codable
struct Book: Identifiable, Codable {
    // Identifiable: Requerido por List/ForEach
    // Codable: Permite serialización JSON
}
```

### 7. Inmutabilidad Donde Sea Posible

```swift
// ✅ let para referencias que no cambian
let book: Book
let viewModel: BookViewModel

// ✅ var solo cuando necesitamos mutabilidad
@Published var books: [Book]
@State private var searchText: String
```

---

## 🔧 Cómo Extender la Aplicación

### Ideas para Practicar

#### Nivel Básico 🟢

1. **Agregar más campos al Book:**
   ```swift
   // En Book.swift
   var publishYear: Int
   var pageCount: Int
   var isRead: Bool
   ```

2. **Agregar ordenamiento:**
   ```swift
   // En BookViewModel.swift
   func sortedBooks(by: SortOption) -> [Book] {
       // Por título, autor, rating, etc.
   }
   ```

3. **Agregar más géneros:**
   ```swift
   case fantasy = "Fantasy"
   case horror = "Horror"
   case nonFiction = "Non-Fiction"
   ```

#### Nivel Intermedio 🟡

4. **Editar libros existentes:**
   ```swift
   // Nueva vista: EditBookView
   // Modificar BookViewModel para actualizar
   ```

5. **Agregar imágenes de portada:**
   ```swift
   // Usar PhotosPicker de SwiftUI
   // Guardar imágenes en Documents
   ```

6. **Estadísticas:**
   ```swift
   // Nueva vista: StatsView
   // Mostrar promedio de rating, género más leído, etc.
   ```

#### Nivel Avanzado 🔴

7. **Migrar a SwiftData:**
   ```swift
   // Reemplazar UserDefaults con SwiftData
   // Persistencia más robusta
   ```

8. **Sync con iCloud:**
   ```swift
   // Usar CloudKit para sincronizar entre dispositivos
   ```

9. **Búsqueda avanzada con filtros combinados:**
   ```swift
   // Filtrar por rating, año, género simultáneamente
   ```

### Ejemplo: Agregar Función de Favoritos

**Paso 1: Actualizar Model**
```swift
// Book.swift
struct Book: Identifiable, Codable {
    // ...existing code...
    var isFavorite: Bool = false
}
```

**Paso 2: Actualizar ViewModel**
```swift
// BookViewModel.swift
func toggleFavorite(for bookId: UUID) {
    if let index = books.firstIndex(where: { $0.id == bookId }) {
        books[index].isFavorite.toggle()
        saveBooks()
    }
}
```

**Paso 3: Actualizar Vista**
```swift
// BookRowView.swift
Button {
    viewModel.toggleFavorite(for: book.id)
} label: {
    Image(systemName: book.isFavorite ? "star.fill" : "star")
}
```

---

## 📚 Referencias

### Documentación Oficial de Apple

- [SwiftUI Documentation](https://developer.apple.com/documentation/swiftui/)
- [List in SwiftUI](https://developer.apple.com/documentation/swiftui/list)
- [ForEach in SwiftUI](https://developer.apple.com/documentation/swiftui/foreach)
- [MVVM Pattern](https://developer.apple.com/forums/tags/mvvm)
- [Property Wrappers](https://docs.swift.org/swift-book/LanguageGuide/Properties.html)
- [Codable Protocol](https://developer.apple.com/documentation/swift/codable)

### Tutoriales Recomendados

- [Stanford CS193p - SwiftUI](https://cs193p.sites.stanford.edu/)
- [Apple SwiftUI Tutorials](https://developer.apple.com/tutorials/swiftui)
- [Hacking with Swift - SwiftUI](https://www.hackingwithswift.com/quick-start/swiftui)

### Libros

- "SwiftUI by Tutorials" - Ray Wenderlich
- "Thinking in SwiftUI" - Chris Eidhof & Florian Kugler
- "Swift Programming: The Big Nerd Ranch Guide"

---

## 👨‍💻 Autor

**Profesor:** JESUS GARZA  
**Curso:** Tema 11 - Tablas I (MVVM, List, ForEach)  
**Fecha:** Noviembre 2025

---

## 📝 Licencia

Este proyecto es con fines **educativos**. Siéntete libre de usar, modificar y compartir con estudiantes.

---

## ❓ Preguntas Frecuentes

### ¿Por qué usar MVVM en lugar de MVC?

**MVC (Model-View-Controller)** tiende a crear "Massive View Controllers" con demasiada lógica. **MVVM** separa mejor las responsabilidades:
- ✅ ViewModel testeable sin UI
- ✅ Vista más simple (solo presenta)
- ✅ Mejor para SwiftUI con @Published

### ¿Por qué UserDefaults y no CoreData?

Para una app educativa simple, UserDefaults es suficiente:
- ✅ Más fácil de entender para principiantes
- ✅ Menos código boilerplate
- ✅ Adecuado para < 1MB de datos

Para apps reales con muchos datos, usa CoreData o SwiftData.

### ¿Por qué struct en lugar de class para Book?

Los `struct` son preferidos en Swift porque:
- ✅ **Value types**: Copias en lugar de referencias
- ✅ **Thread-safe**: Sin problemas de concurrencia
- ✅ **Performance**: Más rápidos para tipos pequeños
- ✅ **Simplicidad**: No hay herencia, más predecibles

### ¿Cómo debuggear el ViewModel?

```swift
// Agregar prints en el ViewModel
func addBook(...) {
    print("📚 Agregando libro: \(title)")
    // ...
    print("✅ Total de libros: \(books.count)")
}

// O usar breakpoints en Xcode (Cmd + \)
```

---

## 🎓 Objetivos de Aprendizaje Cumplidos

Al completar esta app, los estudiantes habrán aprendido:

- ✅ Implementar arquitectura MVVM en SwiftUI
- ✅ Usar List con secciones y swipe actions
- ✅ Entender la diferencia entre List y ScrollView
- ✅ Usar ForEach para generar vistas dinámicamente
- ✅ Manejar estado con @State, @Published, @StateObject
- ✅ Persistir datos con UserDefaults y Codable
- ✅ Aplicar buenas prácticas de código
- ✅ Organizar proyectos con separación de responsabilidades
- ✅ Crear interfaces limpias y funcionales

---

**¡Feliz aprendizaje! 🚀📱**
