/// Categoría de negocio. Es un catálogo fijo: se guarda también en la base de
/// datos (tabla `categorias`) para que los negocios la referencien con una
/// llave foránea.
class Categoria {
  final String id;
  final String nombre;
  final String emoji;

  const Categoria({required this.id, required this.nombre, required this.emoji});

  /// Id especial que significa "sin filtrar por categoría" (no va en la BD).
  static const String idTodos = 'todos';

  static const List<Categoria> _datos = [
    Categoria(id: idTodos, nombre: "Todos", emoji: "🏪"),
    Categoria(id: "comida", nombre: "Comida", emoji: "🍽️"),
    Categoria(id: "ropa", nombre: "Ropa", emoji: "👕"),
    Categoria(id: "abarrotes", nombre: "Abarrotes", emoji: "🛒"),
    Categoria(id: "farmacia", nombre: "Farmacia", emoji: "💊"),
    Categoria(id: "servicios", nombre: "Servicios", emoji: "🔧"),
    Categoria(id: "tecnologia", nombre: "Tecnología", emoji: "📱"),
  ];

  static List<Categoria> all() => _datos;

  /// Categorías reales (sin "Todos"), las que se guardan en la BD.
  static List<Categoria> reales() => _datos.where((c) => c.id != idTodos).toList();

  static Categoria porId(String id) {
    return _datos.firstWhere((c) => c.id == id, orElse: () => _datos.first);
  }

  Map<String, Object?> toMap() => {'id': id, 'nombre': nombre, 'emoji': emoji};
}
