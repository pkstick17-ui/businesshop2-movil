import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../datos/repositorio.dart';
import '../estado/app_estado.dart';
import '../modelos/municipio.dart';
import '../modelos/negocio.dart';
import '../modelos/producto.dart';
import '../servicios/fotos.dart';
import '../tema/colores.dart';
import '../tema/tipografia.dart';
import 'widgets/avatar_emoji.dart';
import 'widgets/boton_principal.dart';
import 'widgets/chip_categoria.dart';
import 'widgets/estado_vacio.dart';

/// Formulario "Publicar producto" (requiere sesión iniciada).
///
/// Usa la cámara o la galería para la foto (image_picker) y guarda el
/// producto en SQLite con un INSERT (Repositorio.insertarProducto).
class ViewPublicarProducto extends StatefulWidget {
  const ViewPublicarProducto({super.key});

  static Future<void> abrir(BuildContext context) {
    return Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ViewPublicarProducto()),
    );
  }

  @override
  State<ViewPublicarProducto> createState() => _ViewPublicarProductoState();
}

class _ViewPublicarProductoState extends State<ViewPublicarProducto> {
  static const List<String> _unidades = ['pieza', 'kg', 'litro', 'paquete', 'servicio'];

  final GlobalKey<FormState> _formulario = GlobalKey<FormState>();
  final TextEditingController _nombre = TextEditingController();
  final TextEditingController _precio = TextEditingController();

  Negocio? _negocio;
  String _unidad = _unidades.first;
  String? _foto;
  bool _guardando = false;
  String? _errorNegocio;

  @override
  void dispose() {
    _nombre.dispose();
    _precio.dispose();
    super.dispose();
  }

  void _aviso(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  /// Cámara o galería. Se usa el intent del sistema, así que la app no
  /// necesita declarar el permiso CAMERA.
  Future<void> _tomarFoto(ImageSource origen) async {
    try {
      final String? ruta = await Fotos.obtener(origen);
      if (ruta == null || !mounted) return; // el usuario canceló
      setState(() => _foto = ruta);
    } catch (_) {
      if (mounted) _aviso('No se pudo abrir la cámara o la galería.');
    }
  }

  Future<void> _elegirNegocio(Municipio municipio) async {
    final List<Negocio> negocios = Negocio.porMunicipio(municipio.id);
    final Negocio? elegido = await showModalBottomSheet<Negocio>(
      context: context,
      backgroundColor: AppColores.white,
      showDragHandle: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.6,
            ),
            child: ListView(
              shrinkWrap: true,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(24, 0, 24, 8),
                  child: Text('¿En qué negocio se vende?', style: AppTexto.h3),
                ),
                for (final Negocio n in negocios)
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                    leading: AvatarEmoji(emoji: n.emoji, tamano: 40),
                    title: Text(n.nombre, style: AppTexto.cuerpo),
                    subtitle: Text(n.categoria.nombre, style: AppTexto.meta),
                    trailing: n.id == _negocio?.id
                        ? const Icon(Icons.check_rounded, color: AppColores.blue)
                        : null,
                    onTap: () => Navigator.pop(context, n),
                  ),
              ],
            ),
          ),
        );
      },
    );
    if (elegido != null && mounted) {
      setState(() {
        _negocio = elegido;
        _errorNegocio = null;
      });
    }
  }

  Future<void> _publicar() async {
    final bool camposOk = _formulario.currentState?.validate() ?? false;
    final Negocio? negocio = _negocio;
    if (negocio == null) {
      setState(() => _errorNegocio = 'Elige el negocio');
    }
    if (!camposOk || negocio == null) return;
    if (!Repositorio.lista) {
      _aviso('La base de datos no está disponible.');
      return;
    }

    setState(() => _guardando = true);
    final ScaffoldMessengerState mensajero = ScaffoldMessenger.of(context);
    final NavigatorState navegador = Navigator.of(context);
    try {
      final Producto nuevo = Producto(
        id: 0, // SQLite asigna el id real (AUTOINCREMENT)
        negocioId: negocio.id,
        nombre: _nombre.text.trim(),
        emoji: negocio.categoria.emoji,
        precio: double.parse(_precio.text),
        unidad: _unidad,
        foto: _foto,
        esPropio: true,
        creadoEn: DateTime.now().toIso8601String(),
      );
      await Repositorio.insertarProducto(nuevo);
      mensajero.showSnackBar(
        SnackBar(content: Text('✅ "${nuevo.nombre}" publicado en ${negocio.nombre}')),
      );
      navegador.pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _guardando = false);
      _aviso('No se pudo guardar el producto. Intenta de nuevo.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final Municipio? municipio = AppEstado.municipio.value;

    return Scaffold(
      backgroundColor: AppColores.white,
      appBar: AppBar(title: const Text('Publicar producto')),
      body: municipio == null
          ? const EstadoVacio(
              emoji: '📍',
              titulo: 'Primero elige tu municipio',
              mensaje: 'Así sabremos en qué negocios puedes publicar',
            )
          : Form(
              key: _formulario,
              child: ListView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 48),
                children: [
                  _seccionFoto(),
                  const SizedBox(height: 22),
                  _etiqueta('Negocio'),
                  _selectorNegocio(municipio),
                  const SizedBox(height: 18),
                  _etiqueta('Nombre del producto'),
                  TextFormField(
                    controller: _nombre,
                    textCapitalization: TextCapitalization.sentences,
                    maxLength: 60,
                    style: AppTexto.cuerpo,
                    decoration: _decoracion('Ej. Tostadas de maíz'),
                    validator: (valor) {
                      final String texto = (valor ?? '').trim();
                      if (texto.length < 3) return 'Escribe al menos 3 letras';
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  _etiqueta('Precio (MXN)'),
                  TextFormField(
                    controller: _precio,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    // Solo números con máximo 2 decimales (ej. 25.50).
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d{0,5}(\.\d{0,2})?')),
                    ],
                    style: AppTexto.cuerpo,
                    decoration: _decoracion('0.00', prefijo: '\$ '),
                    validator: (valor) {
                      final double? precio = double.tryParse(valor ?? '');
                      if (precio == null) return 'Escribe el precio';
                      if (precio <= 0) return 'El precio debe ser mayor a 0';
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),
                  _etiqueta('Se vende por'),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      // Misma altura que los chips de Buscar (42); dentro de un
                      // Wrap el chip no tiene alto propio y se veía aplastado.
                      for (final String u in _unidades)
                        SizedBox(
                          height: 42,
                          child: ChipCategoria(
                            texto: u,
                            seleccionado: u == _unidad,
                            onTap: () => setState(() => _unidad = u),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  BotonPrincipal(
                    texto: 'Publicar',
                    icono: Icons.check_rounded,
                    cargando: _guardando,
                    onPressed: _publicar,
                  ),
                ],
              ),
            ),
    );
  }

  Widget _etiqueta(String texto) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(texto, style: AppTexto.boton.copyWith(color: AppColores.navy)),
    );
  }

  Widget _seccionFoto() {
    final String? ruta = _foto;
    return Column(
      children: [
        Container(
          height: 180,
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColores.pale,
            borderRadius: const BorderRadius.all(Radius.circular(16)),
            border: Border.all(color: AppColores.border),
          ),
          child: ruta == null
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('📷', style: TextStyle(fontSize: 40)),
                    const SizedBox(height: 6),
                    Text(
                      'Agrega una foto (opcional)',
                      style: AppTexto.meta.copyWith(color: AppColores.muted),
                    ),
                  ],
                )
              : Image.file(File(ruta), fit: BoxFit.cover),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: BotonPrincipal(
                texto: 'Cámara',
                icono: Icons.photo_camera_outlined,
                color: AppColores.softBlue,
                colorTexto: AppColores.navy,
                onPressed: () => _tomarFoto(ImageSource.camera),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: BotonPrincipal(
                texto: 'Galería',
                icono: Icons.photo_library_outlined,
                color: AppColores.softBlue,
                colorTexto: AppColores.navy,
                onPressed: () => _tomarFoto(ImageSource.gallery),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _selectorNegocio(Municipio municipio) {
    final Negocio? negocio = _negocio;
    final bool conError = _errorNegocio != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Material(
          color: AppColores.white,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: const BorderRadius.all(Radius.circular(14)),
            side: BorderSide(color: conError ? AppColores.alerta : AppColores.border),
          ),
          child: ListTile(
            leading: negocio == null
                ? const Icon(Icons.storefront_outlined, color: AppColores.muted)
                : AvatarEmoji(emoji: negocio.emoji, tamano: 36),
            title: Text(
              negocio?.nombre ?? 'Elige el negocio',
              style: AppTexto.cuerpo.copyWith(
                color: negocio == null ? AppColores.muted : AppColores.ink,
              ),
            ),
            trailing: const Icon(Icons.expand_more_rounded, color: AppColores.muted),
            onTap: () => _elegirNegocio(municipio),
          ),
        ),
        if (conError)
          Padding(
            padding: const EdgeInsets.only(left: 12, top: 6),
            child: Text(
              _errorNegocio!,
              style: AppTexto.meta.copyWith(color: AppColores.alerta),
            ),
          ),
      ],
    );
  }

  InputDecoration _decoracion(String pista, {String? prefijo}) {
    return InputDecoration(
      hintText: pista,
      hintStyle: AppTexto.cuerpo.copyWith(color: AppColores.muted),
      prefixText: prefijo,
      filled: true,
      fillColor: AppColores.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: AppColores.border),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: AppColores.blue, width: 2),
      ),
      errorBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: AppColores.alerta),
      ),
      focusedErrorBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: AppColores.alerta, width: 2),
      ),
    );
  }
}
