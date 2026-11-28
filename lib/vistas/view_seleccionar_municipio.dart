import 'package:flutter/material.dart';

import '../estado/app_estado.dart';
import '../modelos/municipio.dart';
import '../servicios/ubicacion.dart';
import '../tema/colores.dart';
import '../tema/tipografia.dart';
import 'widgets/boton_principal.dart';
import 'widgets/logo_businesshop.dart';

/// "¿Dónde estás?" — pantalla para elegir el municipio.
///
/// Se usa de dos formas:
///  * Dentro de la pestaña Inicio cuando todavía no hay municipio.
///  * Como pantalla aparte (con flecha de regresar) desde Perfil o
///    Emergencias, usando [ViewSeleccionarMunicipio.abrir].
class ViewSeleccionarMunicipio extends StatefulWidget {
  /// true = al elegir un municipio se cierra la pantalla.
  final bool cerrarAlElegir;

  const ViewSeleccionarMunicipio({super.key, this.cerrarAlElegir = false});

  /// Abre esta pantalla encima de la actual.
  static Future<void> abrir(BuildContext context) {
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ViewSeleccionarMunicipio(cerrarAlElegir: true),
      ),
    );
  }

  @override
  State<ViewSeleccionarMunicipio> createState() => _ViewSeleccionarMunicipioState();
}

class _ViewSeleccionarMunicipioState extends State<ViewSeleccionarMunicipio> {
  final TextEditingController _controlador = TextEditingController();
  List<Municipio> _resultados = [];
  bool _detectando = false;

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  void _buscar(String texto) {
    setState(() {
      _resultados = Municipio.buscar(texto);
    });
  }

  void _elegir(Municipio municipio) {
    FocusScope.of(context).unfocus();
    AppEstado.elegirMunicipio(municipio);
    if (widget.cerrarAlElegir) {
      Navigator.pop(context);
    }
  }

  /// Sensor GPS: pide el permiso de ubicación y sugiere el municipio más cercano.
  Future<void> _detectarUbicacion() async {
    final ScaffoldMessengerState mensajero = ScaffoldMessenger.of(context);
    setState(() => _detectando = true);

    final ResultadoUbicacion resultado = await ServicioUbicacion.municipioMasCercano();
    if (!mounted) return;
    setState(() => _detectando = false);

    final Municipio? cercano = resultado.municipio;
    if (cercano != null) {
      final String km = (resultado.distanciaKm ?? 0).toStringAsFixed(1);
      mensajero.showSnackBar(
        SnackBar(content: Text('📍 Te ubicamos en ${cercano.nombre} (a $km km de la cabecera)')),
      );
      _elegir(cercano);
      return;
    }

    // No se pudo: se explica el motivo y, si aplica, se ofrece abrir ajustes.
    final String mensaje;
    SnackBarAction? accion;
    switch (resultado.problema) {
      case ProblemaUbicacion.gpsApagado:
        mensaje = 'Activa la ubicación del celular para detectarte.';
        accion = SnackBarAction(label: 'Activar', onPressed: ServicioUbicacion.abrirAjustesDeUbicacion);
      case ProblemaUbicacion.permisoNegado:
        mensaje = 'Sin permiso de ubicación. Puedes escribir tu municipio.';
      case ProblemaUbicacion.permisoBloqueado:
        mensaje = 'El permiso de ubicación está bloqueado. Actívalo en Ajustes.';
        accion = SnackBarAction(label: 'Ajustes', onPressed: ServicioUbicacion.abrirAjustesDeLaApp);
      case ProblemaUbicacion.sinSenal:
      case null:
        mensaje = 'No se pudo obtener tu ubicación. Intenta de nuevo o escribe tu municipio.';
    }
    mensajero.hideCurrentSnackBar();
    mensajero.showSnackBar(SnackBar(content: Text(mensaje), action: accion));
  }

  @override
  Widget build(BuildContext context) {
    final Municipio? actual = AppEstado.municipio.value;

    return Scaffold(
      backgroundColor: AppColores.white,
      appBar: AppBar(title: const Text('Seleccionar municipio')),
      body: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 64),
        children: [
          // Recurso multimedia: imagen incluida en assets/images.
          Center(
            child: ClipOval(
              child: Image.asset(
                'assets/images/logo_businesshop.png',
                width: 72,
                height: 72,
                fit: BoxFit.cover,
                semanticLabel: 'Logotipo de BusinessSHOP',
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Center(child: LogoBusinessShop(tamano: 22)),
          const SizedBox(height: 16),
          // H2: título principal de la pantalla
          const Text('¿Dónde estás?', textAlign: TextAlign.center, style: AppTexto.h2),
          const SizedBox(height: 6),
          Text(
            'Elige tu municipio para ver lo que hay cerca',
            textAlign: TextAlign.center,
            style: AppTexto.cuerpo.copyWith(fontSize: 17, color: AppColores.muted),
          ),
          if (actual != null) ...[
            const SizedBox(height: 8),
            Text(
              'Actual: ${actual.nombre}',
              textAlign: TextAlign.center,
              style: AppTexto.meta.copyWith(color: AppColores.blue),
            ),
          ],
          const SizedBox(height: 24),
          _campoBusqueda(),
          if (_controlador.text.trim().isNotEmpty) _listaResultados(actual),
          const SizedBox(height: 18),
          BotonPrincipal(
            texto: _detectando ? 'Detectando...' : 'Detectar mi ubicación',
            icono: Icons.gps_fixed_rounded,
            cargando: _detectando,
            onPressed: _detectarUbicacion,
          ),
          const SizedBox(height: 16),
          const Text(
            'No guardamos tu ubicación. Solo la usamos para sugerirte el municipio más cercano.',
            textAlign: TextAlign.center,
            style: AppTexto.meta,
          ),
        ],
      ),
    );
  }

  /// Campo de formulario: White con borde Border; al enfocarlo, borde Blue (foco).
  Widget _campoBusqueda() {
    return TextField(
      controller: _controlador,
      onChanged: _buscar,
      textInputAction: TextInputAction.search,
      style: AppTexto.cuerpo,
      decoration: InputDecoration(
        hintText: 'Buscar municipio...',
        hintStyle: AppTexto.cuerpo.copyWith(color: AppColores.muted),
        prefixIcon: const Icon(Icons.search_rounded, size: 24, color: AppColores.muted),
        suffixIcon: _controlador.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close_rounded, color: AppColores.muted),
                onPressed: () {
                  _controlador.clear();
                  _buscar('');
                },
              ),
        filled: true,
        fillColor: AppColores.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        enabledBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          borderSide: BorderSide(color: AppColores.border),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          borderSide: BorderSide(color: AppColores.blue, width: 2),
        ),
      ),
    );
  }

  Widget _listaResultados(Municipio? actual) {
    if (_resultados.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Text(
          'No encontramos ese municipio 😕',
          textAlign: TextAlign.center,
          style: AppTexto.cuerpo.copyWith(color: AppColores.muted),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Material(
        color: AppColores.pale,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          side: BorderSide(color: AppColores.border),
        ),
        child: Column(
          children: [
            for (int i = 0; i < _resultados.length; i++) ...[
              if (i > 0) const Divider(height: 1),
              ListTile(
                leading: const Text('📍', style: TextStyle(fontSize: 22)),
                title: Text(
                  _resultados[i].nombre,
                  style: AppTexto.cuerpo.copyWith(fontSize: 17),
                ),
                subtitle: Text(_resultados[i].estado, style: AppTexto.meta),
                trailing: _resultados[i].id == actual?.id
                    ? const Icon(Icons.check_circle_rounded, color: AppColores.blue)
                    : const Icon(Icons.chevron_right_rounded, color: AppColores.muted),
                onTap: () => _elegir(_resultados[i]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
