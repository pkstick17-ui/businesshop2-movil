import 'package:flutter/material.dart';

import '../datos/repositorio.dart';
import '../estado/app_estado.dart';
import '../modelos/municipio.dart';
import '../modelos/producto.dart';
import '../servicios/sesion.dart';
import '../tema/colores.dart';
import '../tema/tipografia.dart';
import '../utilidades/texto.dart';
import 'view_iniciar_sesion.dart';
import 'view_publicar_producto.dart';
import 'view_seleccionar_municipio.dart';
import 'view_texto_legal.dart';
import 'widgets/avatar_emoji.dart';
import 'widgets/boton_principal.dart';
import 'widgets/encabezado_seccion.dart';
import 'widgets/fila_opcion.dart';
import 'widgets/item_producto.dart';

/// Pestaña Mi perfil: bienvenida (sin sesión) o "Mis publicaciones" (con sesión).
class ViewPerfil extends StatelessWidget {
  const ViewPerfil({super.key});

  void _aviso(BuildContext context, String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mi perfil')),
      body: ValueListenableBuilder<String?>(
        valueListenable: Sesion.telefono,
        builder: (context, telefono, child) => ListView(
          padding: const EdgeInsets.only(bottom: 48),
          children: [
            const SizedBox(height: 20),
            if (telefono == null)
              _tarjetaBienvenida(context)
            else ...[
              _tarjetaSesion(context, telefono),
              const SizedBox(height: 24),
              const EncabezadoSeccion('Mis publicaciones'),
              _misPublicaciones(context),
            ],
            const SizedBox(height: 24),

            // EXPLORAR
            EncabezadoSeccion(telefono == null ? 'Explorar sin cuenta' : 'Explorar'),
            ValueListenableBuilder<Municipio?>(
              valueListenable: AppEstado.municipio,
              builder: (context, municipio, child) {
                return FilaOpcion(
                  emoji: '🏘️',
                  titulo: 'Cambiar municipio',
                  subtitulo: municipio == null ? null : 'Actual: ${municipio.nombre}',
                  onTap: () => ViewSeleccionarMunicipio.abrir(context),
                );
              },
            ),
            const Divider(height: 1),

            // ¿Necesitas ayuda? (llamada informativa: Soft blue)
            Material(
              color: AppColores.softBlue,
              child: InkWell(
                // Para abrir WhatsApp de verdad se puede usar el paquete "url_launcher".
                onTap: () => _aviso(context, 'Próximamente: ayuda por WhatsApp'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.chat_outlined, size: 24, color: AppColores.navy),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          '¿Necesitas ayuda? Contáctame',
                          style: AppTexto.boton.copyWith(color: AppColores.navy),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Divider(height: 1),

            // SOPORTE
            const EncabezadoSeccion('Soporte'),
            FilaOpcion(
              emoji: '📄',
              titulo: 'Términos y condiciones',
              onTap: () => ViewTextoLegal.abrirTerminos(context),
            ),
            const Divider(height: 1),
            FilaOpcion(
              emoji: '🔒',
              titulo: 'Política de privacidad',
              onTap: () => ViewTextoLegal.abrirPrivacidad(context),
            ),
            const Divider(height: 1),
            if (telefono != null) ...[
              FilaOpcion(
                emoji: '🚪',
                titulo: 'Cerrar sesión',
                onTap: () => _cerrarSesion(context),
              ),
              const Divider(height: 1),
            ],

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'MerkaLocal v1.1.0',
                textAlign: TextAlign.center,
                style: AppTexto.meta,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Con sesión iniciada
  // ---------------------------------------------------------------------------

  Widget _tarjetaSesion(BuildContext context, String telefono) {
    return Container(
      color: AppColores.white,
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
      child: Column(
        children: [
          const AvatarEmoji(emoji: '🙂', tamano: 84, circular: true),
          const SizedBox(height: 16),
          const Text('¡Hola!', textAlign: TextAlign.center, style: AppTexto.h2),
          const SizedBox(height: 4),
          // El número se muestra enmascarado (dato personal).
          Text(
            'Sesión iniciada con ${Sesion.enmascarar(telefono)}',
            textAlign: TextAlign.center,
            style: AppTexto.cuerpo.copyWith(color: AppColores.muted),
          ),
          const SizedBox(height: 22),
          BotonPrincipal(
            texto: 'Publicar producto',
            icono: Icons.add_rounded,
            onPressed: () => ViewPublicarProducto.abrir(context),
          ),
        ],
      ),
    );
  }

  /// Productos publicados desde este celular (es_propio = 1).
  Widget _misPublicaciones(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: Repositorio.cambios,
      builder: (context, version, child) {
        final List<Producto> propios = Producto.propios();
        if (propios.isEmpty) {
          return Container(
            color: AppColores.white,
            padding: const EdgeInsets.all(20),
            child: Text(
              'Aún no publicas productos. Toca "+" para agregar el primero.',
              textAlign: TextAlign.center,
              style: AppTexto.cuerpo.copyWith(color: AppColores.muted),
            ),
          );
        }
        return Material(
          color: AppColores.white,
          child: Column(
            children: [
              for (int i = 0; i < propios.length; i++) ...[
                if (i > 0) const Divider(height: 1, indent: 76),
                ListTile(
                  contentPadding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
                  leading: MiniaturaProducto(producto: propios[i], tamano: 48),
                  title: Text(propios[i].nombre, style: AppTexto.cuerpo),
                  subtitle: Text(
                    '${propios[i].negocio?.nombre ?? ''} · '
                    '${formatoPrecio(propios[i].precio)} por ${propios[i].unidad}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTexto.meta,
                  ),
                  trailing: IconButton(
                    tooltip: 'Eliminar',
                    icon: const Icon(Icons.delete_outline_rounded, color: AppColores.muted),
                    onPressed: () => _eliminar(context, propios[i]),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> _eliminar(BuildContext context, Producto producto) async {
    final ScaffoldMessengerState mensajero = ScaffoldMessenger.of(context);
    final bool ok = await _confirmar(
      context,
      titulo: '¿Eliminar publicación?',
      mensaje: 'Se borrará "${producto.nombre}" y su foto.',
      accion: 'Eliminar',
    );
    if (!ok) return;
    try {
      await Repositorio.eliminarProducto(producto); // DELETE ... WHERE id = ? AND es_propio = 1
      mensajero.showSnackBar(const SnackBar(content: Text('Publicación eliminada')));
    } catch (_) {
      mensajero.showSnackBar(const SnackBar(content: Text('No se pudo eliminar.')));
    }
  }

  Future<void> _cerrarSesion(BuildContext context) async {
    final ScaffoldMessengerState mensajero = ScaffoldMessenger.of(context);
    final bool ok = await _confirmar(
      context,
      titulo: '¿Cerrar sesión?',
      mensaje: 'Se borrará el token de sesión guardado en este celular.',
      accion: 'Cerrar sesión',
    );
    if (!ok) return;
    await Sesion.cerrar();
    mensajero.showSnackBar(const SnackBar(content: Text('Sesión cerrada')));
  }

  Future<bool> _confirmar(
    BuildContext context, {
    required String titulo,
    required String mensaje,
    required String accion,
  }) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColores.white,
        title: Text(titulo, style: AppTexto.h3),
        content: Text(mensaje, style: AppTexto.cuerpo),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancelar', style: AppTexto.boton.copyWith(color: AppColores.muted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(accion, style: AppTexto.boton.copyWith(color: AppColores.alerta)),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  // ---------------------------------------------------------------------------
  // Sin sesión
  // ---------------------------------------------------------------------------

  Widget _tarjetaBienvenida(BuildContext context) {
    return Container(
      color: AppColores.white,
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 32),
      child: Column(
        children: [
          const AvatarEmoji(emoji: '👋', tamano: 84, circular: true),
          const SizedBox(height: 20),
          // H2 en Navy; el nombre conserva los colores del logotipo.
          const Text.rich(
            TextSpan(
              style: AppTexto.h2,
              children: [
                TextSpan(text: 'Bienvenido a '),
                TextSpan(text: 'Merka', style: TextStyle(color: AppColores.logoMerka)),
                TextSpan(text: 'Local', style: TextStyle(color: AppColores.logoLocal)),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Text(
            'Sin contraseñas. Si ya tienes cuenta entras al instante, si no, la creamos en segundos.',
            textAlign: TextAlign.center,
            style: AppTexto.cuerpo.copyWith(fontSize: 17, color: AppColores.muted),
          ),
          const SizedBox(height: 30),

          // Botón Google con la etiqueta "Recomendado"
          // (el inicio de sesión real se conecta después, p. ej. con Firebase Auth).
          _BotonGoogle(
            onPressed: () => _aviso(context, 'Próximamente: entrar con Google'),
          ),
          const SizedBox(height: 12),
          Text(
            '⚡ Más rápido. No pierdes tu cuenta si cambias de celular.',
            textAlign: TextAlign.center,
            style: AppTexto.meta.copyWith(color: AppColores.darkBlue),
          ),
          const SizedBox(height: 24),

          // ——— o ———
          const Row(
            children: [
              Expanded(child: Divider()),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 14),
                child: Text('o', style: AppTexto.meta),
              ),
              Expanded(child: Divider()),
            ],
          ),
          const SizedBox(height: 24),

          // Acción secundaria: Soft blue con texto Navy.
          BotonPrincipal(
            texto: 'Continuar con celular',
            icono: Icons.smartphone_outlined,
            color: AppColores.softBlue,
            colorTexto: AppColores.navy,
            onPressed: () => ViewIniciarSesion.abrir(context),
          ),
          const SizedBox(height: 14),
          const Text(
            'Te enviamos un código de 6 dígitos. Nuevo o ya registrado.',
            textAlign: TextAlign.center,
            style: AppTexto.meta,
          ),
        ],
      ),
    );
  }
}

/// Botón "Continuar con Google" (Blue, acción primaria) con la etiqueta
/// "Recomendado" en Navy (énfasis institucional).
class _BotonGoogle extends StatelessWidget {
  final VoidCallback onPressed;

  const _BotonGoogle({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        BotonPrincipal(
          texto: 'Continuar con Google',
          prefijo: const _LetraG(),
          onPressed: onPressed,
        ),
        Positioned(
          top: -11,
          right: 14,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: BoxDecoration(
              color: AppColores.navy,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColores.white, width: 2),
            ),
            child: Text(
              'Recomendado',
              style: AppTexto.meta.copyWith(fontSize: 12, color: AppColores.white),
            ),
          ),
        ),
      ],
    );
  }
}

/// Cuadrito blanco con la "G" (logo de Google: conserva su azul propio).
class _LetraG extends StatelessWidget {
  const _LetraG();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColores.white,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        'G',
        style: AppTexto.boton.copyWith(color: const Color(0xFF4285F4)),
      ),
    );
  }
}
