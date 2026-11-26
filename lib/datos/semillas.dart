import '../modelos/contacto_emergencia.dart';
import '../modelos/municipio.dart';
import '../modelos/negocio.dart';
import '../modelos/producto.dart';

/// Datos iniciales que se insertan en la base de datos la primera vez que se
/// abre la app (onCreate). Los negocios son ficticios.
class Semillas {
  /// Coordenadas aproximadas de la cabecera de cada municipio.
  static const List<Municipio> municipios = [
    Municipio(id: 1, nombre: "Ocosingo", estado: "Chiapas", latitud: 16.9069, longitud: -92.0942),
    Municipio(id: 2, nombre: "Palenque", estado: "Chiapas", latitud: 17.5097, longitud: -91.9819),
    Municipio(id: 3, nombre: "San Cristóbal de las Casas", estado: "Chiapas", latitud: 16.7370, longitud: -92.6376),
    Municipio(id: 4, nombre: "Comitán de Domínguez", estado: "Chiapas", latitud: 16.2510, longitud: -92.1342),
    Municipio(id: 5, nombre: "Tuxtla Gutiérrez", estado: "Chiapas", latitud: 16.7528, longitud: -93.1152),
    Municipio(id: 6, nombre: "Altamirano", estado: "Chiapas", latitud: 16.7386, longitud: -92.0386),
    Municipio(id: 7, nombre: "Chilón", estado: "Chiapas", latitud: 17.1183, longitud: -92.2747),
    Municipio(id: 8, nombre: "Yajalón", estado: "Chiapas", latitud: 17.1733, longitud: -92.3333),
    Municipio(id: 9, nombre: "Oxchuc", estado: "Chiapas", latitud: 16.7856, longitud: -92.3436),
    Municipio(id: 10, nombre: "Las Margaritas", estado: "Chiapas", latitud: 16.3125, longitud: -91.9811),
  ];

  // Solo Ocosingo, Palenque y San Cristóbal tienen negocios; los demás
  // municipios salen vacíos para que se vea la pantalla "Todavía no hay...".
  static const List<Negocio> negocios = [
    // ---- Ocosingo (municipioId: 1) ----
    Negocio(
      id: 1,
      municipioId: 1,
      nombre: "Tortillería La Selva",
      categoriaId: "comida",
      emoji: "🌽",
      descripcion: "Tortillas de maíz recién hechas todos los días y pozol.",
      direccion: "Av. Central s/n, Centro",
      horario: "6:00 – 14:00",
      abierto: true,
      telefono: "919 000 0101",
    ),
    Negocio(
      id: 2,
      municipioId: 1,
      nombre: "Cocina Doña Mari",
      categoriaId: "comida",
      emoji: "🍲",
      descripcion: "Comida corrida, caldos y antojitos chiapanecos.",
      direccion: "1a Calle Norte, Centro",
      horario: "8:00 – 17:00",
      abierto: true,
      telefono: "919 000 0102",
    ),
    Negocio(
      id: 3,
      municipioId: 1,
      nombre: "Abarrotes El Güero",
      categoriaId: "abarrotes",
      emoji: "🛒",
      descripcion: "Todo para tu despensa: abarrotes, refrescos y botanas.",
      direccion: "2a Av. Sur, Centro",
      horario: "7:00 – 22:00",
      abierto: true,
      telefono: "919 000 0103",
    ),
    Negocio(
      id: 4,
      municipioId: 1,
      nombre: "Boutique Lupita",
      categoriaId: "ropa",
      emoji: "👗",
      descripcion: "Ropa para dama y niña, blusas bordadas de la región.",
      direccion: "Calle Central, Centro",
      horario: "10:00 – 20:00",
      abierto: false,
      telefono: "919 000 0104",
    ),
    Negocio(
      id: 5,
      municipioId: 1,
      nombre: "Farmacia Salud Selva",
      categoriaId: "farmacia",
      emoji: "💊",
      descripcion: "Medicamentos, material de curación e higiene personal.",
      direccion: "Av. Central Norte",
      horario: "Abierto 24 horas",
      abierto: true,
      telefono: "919 000 0105",
    ),
    Negocio(
      id: 6,
      municipioId: 1,
      nombre: "Taller Hermanos Gómez",
      categoriaId: "servicios",
      emoji: "🔧",
      descripcion: "Reparación de motos y bicicletas, ponchaduras.",
      direccion: "Salida a Palenque km 1",
      horario: "9:00 – 18:00",
      abierto: false,
      telefono: "919 000 0106",
    ),
    Negocio(
      id: 7,
      municipioId: 1,
      nombre: "CeluFix",
      categoriaId: "tecnologia",
      emoji: "📱",
      descripcion: "Accesorios y reparación de celulares.",
      direccion: "2a Calle Oriente, Centro",
      horario: "9:00 – 20:00",
      abierto: true,
      telefono: "919 000 0107",
    ),

    // ---- Palenque (municipioId: 2) ----
    Negocio(
      id: 8,
      municipioId: 2,
      nombre: "Café del Mirador",
      categoriaId: "comida",
      emoji: "☕",
      descripcion: "Café de Chiapas, pan dulce y desayunos.",
      direccion: "Av. Juárez, Centro",
      horario: "7:00 – 21:00",
      abierto: true,
      telefono: "916 000 0108",
    ),
    Negocio(
      id: 9,
      municipioId: 2,
      nombre: "Artesanías Ceiba",
      categoriaId: "ropa",
      emoji: "🧶",
      descripcion: "Blusas bordadas a mano, bolsas tejidas y artesanías.",
      direccion: "Calle 5 de Mayo",
      horario: "9:00 – 19:00",
      abierto: true,
      telefono: "916 000 0109",
    ),

    // ---- San Cristóbal (municipioId: 3) ----
    Negocio(
      id: 10,
      municipioId: 3,
      nombre: "Panadería Los Altos",
      categoriaId: "comida",
      emoji: "🥖",
      descripcion: "Pan de yema, galletas y pan dulce tradicional.",
      direccion: "Calle Real de Guadalupe",
      horario: "6:30 – 21:00",
      abierto: true,
      telefono: "967 000 0110",
    ),
    Negocio(
      id: 11,
      municipioId: 3,
      nombre: "Miscelánea Doña Tere",
      categoriaId: "abarrotes",
      emoji: "🏪",
      descripcion: "Abarrotes, lácteos y productos de limpieza.",
      direccion: "Barrio de Mexicanos",
      horario: "7:00 – 22:00",
      abierto: false,
      telefono: "967 000 0111",
    ),
  ];

  static const List<Producto> productos = [
    // Tortillería La Selva
    Producto(id: 1, negocioId: 1, nombre: "Tortillas de maíz", emoji: "🌽", precio: 24, unidad: "kg"),
    Producto(id: 2, negocioId: 1, nombre: "Pozol de cacao", emoji: "🥤", precio: 20, unidad: "litro"),
    // Cocina Doña Mari
    Producto(id: 3, negocioId: 2, nombre: "Comida corrida", emoji: "🍲", precio: 75, unidad: "plato"),
    Producto(id: 4, negocioId: 2, nombre: "Tamal de chipilín", emoji: "🌿", precio: 15, unidad: "pieza"),
    Producto(id: 5, negocioId: 2, nombre: "Caldo de res", emoji: "🥣", precio: 90, unidad: "plato"),
    // Abarrotes El Güero
    Producto(id: 6, negocioId: 3, nombre: "Frijol negro", emoji: "🥫", precio: 38, unidad: "kg"),
    Producto(id: 7, negocioId: 3, nombre: "Café de Chiapas 500 g", emoji: "☕", precio: 120, unidad: "bolsa"),
    Producto(id: 8, negocioId: 3, nombre: "Huevo", emoji: "🥚", precio: 45, unidad: "kg"),
    Producto(id: 9, negocioId: 3, nombre: "Refresco 2 L", emoji: "🥤", precio: 40, unidad: "pieza"),
    // Boutique Lupita
    Producto(id: 10, negocioId: 4, nombre: "Blusa bordada", emoji: "👚", precio: 350, unidad: "pieza"),
    Producto(id: 11, negocioId: 4, nombre: "Vestido casual", emoji: "👗", precio: 420, unidad: "pieza"),
    // Farmacia Salud Selva
    Producto(id: 12, negocioId: 5, nombre: "Paracetamol 500 mg", emoji: "💊", precio: 35, unidad: "caja"),
    Producto(id: 13, negocioId: 5, nombre: "Gel antibacterial", emoji: "🧴", precio: 45, unidad: "pieza"),
    Producto(id: 14, negocioId: 5, nombre: "Suero oral", emoji: "💧", precio: 25, unidad: "pieza"),
    // Taller Hermanos Gómez
    Producto(id: 15, negocioId: 6, nombre: "Afinación de moto", emoji: "🏍️", precio: 450, unidad: "servicio"),
    Producto(id: 16, negocioId: 6, nombre: "Reparar ponchadura", emoji: "🔧", precio: 60, unidad: "servicio"),
    // CeluFix
    Producto(id: 17, negocioId: 7, nombre: "Mica de cristal", emoji: "📱", precio: 80, unidad: "pieza"),
    Producto(id: 18, negocioId: 7, nombre: "Cargador tipo C", emoji: "🔌", precio: 150, unidad: "pieza"),
    // Café del Mirador (Palenque)
    Producto(id: 19, negocioId: 8, nombre: "Café americano", emoji: "☕", precio: 35, unidad: "taza"),
    Producto(id: 20, negocioId: 8, nombre: "Pan dulce", emoji: "🥐", precio: 12, unidad: "pieza"),
    // Artesanías Ceiba (Palenque)
    Producto(id: 21, negocioId: 9, nombre: "Blusa bordada a mano", emoji: "👚", precio: 480, unidad: "pieza"),
    Producto(id: 22, negocioId: 9, nombre: "Bolsa tejida", emoji: "👜", precio: 250, unidad: "pieza"),
    // Panadería Los Altos (San Cristóbal)
    Producto(id: 23, negocioId: 10, nombre: "Pan de yema", emoji: "🍞", precio: 15, unidad: "pieza"),
    Producto(id: 24, negocioId: 10, nombre: "Galletas de nata", emoji: "🍪", precio: 8, unidad: "pieza"),
    // Miscelánea Doña Tere (San Cristóbal)
    Producto(id: 25, negocioId: 11, nombre: "Leche 1 L", emoji: "🥛", precio: 28, unidad: "pieza"),
    Producto(id: 26, negocioId: 11, nombre: "Arroz", emoji: "🍚", precio: 32, unidad: "kg"),
  ];

  /// Números nacionales (municipioId = null). 089 y 071 son reales.
  static const List<ContactoEmergencia> nacionales = [
    ContactoEmergencia(nombre: "Denuncia anónima", descripcion: "Línea nacional", telefono: "089", emoji: "🕵️", esEmergencia: true, orden: 9),
    ContactoEmergencia(nombre: "CFE", descripcion: "Reportes de luz (nacional)", telefono: "071", emoji: "⚡", esEmergencia: false, orden: 3),
  ];

  /// Números locales de un municipio.
  /// IMPORTANTE: los números "919 000 ...." son DE EJEMPLO; hay que cambiarlos
  /// por los oficiales de cada municipio.
  static List<ContactoEmergencia> locales(Municipio m) {
    return [
      ContactoEmergencia(municipioId: m.id, nombre: "Cruz Roja", descripcion: "Ambulancias · ${m.nombre}", telefono: "919 000 0001", emoji: "🚑", esEmergencia: true, orden: 1),
      ContactoEmergencia(municipioId: m.id, nombre: "Bomberos", descripcion: "Incendios y rescate", telefono: "919 000 0002", emoji: "🚒", esEmergencia: true, orden: 2),
      ContactoEmergencia(municipioId: m.id, nombre: "Protección Civil", descripcion: "Desastres, inundaciones y riesgos", telefono: "919 000 0003", emoji: "🛡️", esEmergencia: true, orden: 3),
      ContactoEmergencia(municipioId: m.id, nombre: "Seguridad Pública", descripcion: "Policía municipal", telefono: "919 000 0004", emoji: "👮", esEmergencia: true, orden: 4),
      ContactoEmergencia(municipioId: m.id, nombre: "Hospital / Centro de Salud", descripcion: "Atención médica", telefono: "919 000 0005", emoji: "🏥", esEmergencia: false, orden: 1),
      ContactoEmergencia(municipioId: m.id, nombre: "Agua potable", descripcion: "Fugas y reportes", telefono: "919 000 0006", emoji: "💧", esEmergencia: false, orden: 2),
      ContactoEmergencia(municipioId: m.id, nombre: "Presidencia Municipal", descripcion: "Atención ciudadana · ${m.nombre}", telefono: "919 000 0007", emoji: "🏛️", esEmergencia: false, orden: 4),
    ];
  }

  /// Todos los contactos de un municipio (locales + nacionales), sin BD.
  static List<ContactoEmergencia> contactosDe(int municipioId) {
    final List<ContactoEmergencia> lista = [];
    for (final Municipio m in municipios) {
      if (m.id == municipioId) lista.addAll(locales(m));
    }
    lista.addAll(nacionales);
    lista.sort((a, b) {
      if (a.esEmergencia != b.esEmergencia) return a.esEmergencia ? -1 : 1;
      return a.orden.compareTo(b.orden);
    });
    return lista;
  }
}
