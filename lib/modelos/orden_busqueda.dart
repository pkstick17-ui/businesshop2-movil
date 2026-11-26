/// Formas de ordenar los resultados de búsqueda (se eligen en "Filtros").
/// [sql] es la cláusula ORDER BY que usa el Repositorio.
enum OrdenBusqueda {
  relevancia('Relevancia', 'p.id'),
  precioMenor('Precio: menor a mayor', 'p.precio ASC'),
  precioMayor('Precio: mayor a menor', 'p.precio DESC'),
  nombre('Nombre (A-Z)', 'p.nombre_busqueda ASC');

  const OrdenBusqueda(this.etiqueta, this.sql);
  final String etiqueta;
  final String sql;
}
