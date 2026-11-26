import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../datos/repositorio.dart';
import '../estado/app_estado.dart';
import '../modelos/contacto_emergencia.dart';
import '../modelos/municipio.dart';
import '../servicios/llamadas.dart';
import '../servicios/sonidos.dart';
import '../tema/colores.dart';
import '../tema/tipografia.dart';
import 'view_seleccionar_municipio.dart';
import 'widgets/boton_principal.dart';
import 'widgets/encabezado_seccion.dart';
import 'widgets/estado_vacio.dart';
import 'widgets/hoja_telefono.dart';
import 'widgets/item_contacto.dart';

/// Pestaña Emergencias y Directorio.
///
/// Sensor acelerómetro: mientras esta pestaña está abierta, si el usuario
/// sacude el celular suena una alerta y se ofrece llamar al 911.
class ViewEmergencias extends StatefulWidget {
  const ViewEmergencias({super.key});

  @override
  State<ViewEmergencias> createState() => _ViewEmergenciasState();
}

class _ViewEmergenciasState extends State<ViewEmergencias> {
  /// Aceleración (m/s², ya sin la gravedad) que cuenta como sacudida.
  static const double _umbralSacudida = 18;

  /// Tiempo mínimo entre dos sacudidas, para no abrir varios avisos.
  static const Duration _esperaEntreSacudidas = Duration(seconds: 3);

  StreamSubscription<UserAccelerometerEvent>? _acelerometro;
  DateTime _ultimaSacudida = DateTime.fromMillisecondsSinceEpoch(0);
  bool _avisoAbierto = false;
  bool _sinAcelerometro = false;

  // Consulta de contactos del municipio (se repite solo si cambia el municipio).
  Future<List<ContactoEmergencia>>? _contactos;
  int? _municipioConsultado;

  @override
  void initState() {
    super.initState();
    _acelerometro = userAccelerometerEventStream(
      samplingPeriod: SensorInterval.uiInterval,
    ).listen(
      _alMoverse,
      onError: (Object error) {
        // El celular no tiene acelerómetro: la pantalla funciona igual.
        if (mounted) setState(() => _sinAcelerometro = true);
      },
      cancelOnError: true,
    );
  }

  @override
  void dispose() {
    // Se apaga el sensor al salir de la pestaña (ahorra batería).
    _acelerometro?.cancel();
    super.dispose();
  }

  void _alMoverse(UserAccelerometerEvent evento) {
    final double fuerza = math.sqrt(
      evento.x * evento.x + evento.y * evento.y + evento.z * evento.z,
    );
    if (fuerza < _umbralSacudida || !mounted) return;

    final DateTime ahora = DateTime.now();
    if (ahora.difference(_ultimaSacudida) < _esperaEntreSacudidas) return;
    _ultimaSacudida = ahora;

    // Solo si esta pantalla está al frente y no hay otro aviso abierto.
    if (_avisoAbierto || ModalRoute.isCurrentOf(context) == false) return;
    _confirmar911(porSacudida: true);
  }

  /// Aviso "¿Llamar al 911?". La app no llama sola: abre el marcador.
  Future<void> _confirmar911({bool porSacudida = false}) async {
    _avisoAbierto = true;
    if (porSacudida) unawaited(Sonidos.alerta());

    final bool? llamar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColores.white,
          icon: const Text('🚨', style: TextStyle(fontSize: 40)),
          title: const Text('¿Llamar al 911?', textAlign: TextAlign.center, style: AppTexto.h3),
          content: Text(
            porSacudida
                ? 'Detectamos que sacudiste el celular. Se abrirá el marcador con el 911 y tú confirmas la llamada.'
                : 'Se abrirá el marcador con el 911 y tú confirmas la llamada.',
            textAlign: TextAlign.center,
            style: AppTexto.cuerpo,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text('Cancelar', style: AppTexto.boton.copyWith(color: AppColores.muted)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text('Llamar', style: AppTexto.boton.copyWith(color: AppColores.alerta)),
            ),
          ],
        );
      },
    );

    _avisoAbierto = false;
    if (llamar != true || !mounted) return;
    final ScaffoldMessengerState mensajero = ScaffoldMessenger.of(context);
    final bool abrio = await Llamadas.llamar(ContactoEmergencia.numero911.telefono);
    if (!abrio) {
      mensajero.showSnackBar(
        const SnackBar(content: Text('No se pudo abrir el marcador. Marca 911 directamente.')),
      );
    }
  }

  Future<List<ContactoEmergencia>> _contactosDe(Municipio municipio) {
    if (_contactos == null || _municipioConsultado != municipio.id) {
      _municipioConsultado = municipio.id;
      _contactos = Repositorio.contactos(municipio.id);
    }
    return _contactos!;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Emergencias y Directorio')),
      body: ValueListenableBuilder<Municipio?>(
        valueListenable: AppEstado.municipio,
        builder: (context, municipio, child) {
          if (municipio == null) {
            return EstadoVacio(
              emoji: '📍',
              titulo: 'Selecciona tu municipio',
              mensaje:
                  'Para ver el directorio de emergencias de tu área, primero selecciona tu municipio',
              accion: BotonPrincipal(
                texto: 'Seleccionar municipio',
                anchoCompleto: false,
                onPressed: () => ViewSeleccionarMunicipio.abrir(context),
              ),
            );
          }
          // Consulta a la tabla contactos_emergencia (SELECT ... WHERE municipio_id = ?).
          return FutureBuilder<List<ContactoEmergencia>>(
            future: _contactosDe(municipio),
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return const EstadoVacio(
                  emoji: '⚠️',
                  titulo: 'No se pudo cargar el directorio',
                  mensaje: 'Marca 911 directamente si es una emergencia',
                );
              }
              return _directorio(municipio, snapshot.data ?? const []);
            },
          );
        },
      ),
    );
  }

  Widget _directorio(Municipio municipio, List<ContactoEmergencia> contactos) {
    final List<ContactoEmergencia> emergencias =
        contactos.where((c) => c.esEmergencia).toList();
    final List<ContactoEmergencia> directorio =
        contactos.where((c) => !c.esEmergencia).toList();

    return ListView(
      padding: const EdgeInsets.only(bottom: 56),
      children: [
        // Municipio actual (llamada informativa: Soft blue)
        Container(
          color: AppColores.softBlue,
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
          child: Row(
            children: [
              const Text('📍', style: TextStyle(fontSize: 22)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Mostrando números de', style: AppTexto.meta),
                    Text(
                      municipio.nombre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTexto.cuerpo.copyWith(color: AppColores.navy),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => ViewSeleccionarMunicipio.abrir(context),
                child: Text(
                  'Cambiar',
                  style: AppTexto.boton.copyWith(color: AppColores.blue),
                ),
              ),
            ],
          ),
        ),

        // Tarjeta grande del 911
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: _Tarjeta911(onTap: _confirmar911),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          child: Text(
            _sinAcelerometro
                ? 'Tu celular no tiene acelerómetro: toca la tarjeta para llamar.'
                : '📳 También puedes sacudir el celular para llamar al 911.',
            textAlign: TextAlign.center,
            style: AppTexto.meta,
          ),
        ),

        const EncabezadoSeccion('Emergencias', fondo: AppColores.page),
        _bloque(emergencias),

        const EncabezadoSeccion('Directorio', fondo: AppColores.page),
        _bloque(directorio),

        const Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Text(
            'ℹ️ Toca un número para llamar o copiarlo. Los números locales son de ejemplo: '
            'confirma los oficiales de tu municipio.',
            style: AppTexto.meta,
          ),
        ),
      ],
    );
  }

  /// Agrupa varios contactos en un bloque blanco separado por líneas.
  Widget _bloque(List<ContactoEmergencia> contactos) {
    return Column(
      children: [
        for (int i = 0; i < contactos.length; i++) ...[
          if (i > 0) const Divider(height: 1, indent: 76),
          ItemContacto(
            contacto: contactos[i],
            onTap: () => mostrarOpcionesTelefono(
              context,
              titulo: contactos[i].nombre,
              telefono: contactos[i].telefono,
            ),
          ),
        ],
      ],
    );
  }
}

/// Tarjeta de "Emergencias 911".
/// Es el único componente con rojo: la guía no tiene color de alerta y
/// aquí es importante que se lea como peligro.
class _Tarjeta911 extends StatelessWidget {
  final VoidCallback onTap;

  const _Tarjeta911({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColores.alerta,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              const Text('🚨', style: TextStyle(fontSize: 34)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Emergencias 911',
                      style: AppTexto.h3.copyWith(color: AppColores.white),
                    ),
                    Text(
                      'Policía, ambulancia y bomberos',
                      style: AppTexto.meta.copyWith(color: AppColores.white),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.call_rounded, color: AppColores.white),
            ],
          ),
        ),
      ),
    );
  }
}
