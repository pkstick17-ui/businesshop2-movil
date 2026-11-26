/// Pasa el texto a minúsculas y le quita los acentos para comparar búsquedas.
/// Así, escribir "cristobal" encuentra "San Cristóbal".
String normalizar(String texto) {
  const conAcento = 'áéíóúüñ';
  const sinAcento = 'aeiouun';

  String resultado = texto.toLowerCase().trim();
  for (int i = 0; i < conAcento.length; i++) {
    resultado = resultado.replaceAll(conAcento[i], sinAcento[i]);
  }
  return resultado;
}

/// 25.5 -> "$25.50"
String formatoPrecio(double precio) {
  return '\$${precio.toStringAsFixed(2)}';
}
