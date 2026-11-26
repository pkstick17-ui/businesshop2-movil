# MerkaLocal — proyecto Flutter para Android

Proyecto completo (igual al que crea `flutter create`), listo para abrir en
**Android Studio** y correr en tu **celular Android** o en el emulador.

## Lo que necesitas (una sola vez)

1. **Flutter** instalado (versión 3.35 o más nueva) y en el PATH.
2. **Android Studio** con los plugins **Flutter** y **Dart**
   (*Settings → Plugins → Marketplace → "Flutter"*; instala Dart solo).
3. Corre `flutter doctor` y revisa que "Android toolchain" salga con ✓.
   Si pide licencias: `flutter doctor --android-licenses` y acepta todo con `y`.

## Abrir en Android Studio

**Opción rápida:** descomprime el zip y da doble clic a

- Windows: `abrir_en_android_studio.bat`
- Linux / macOS: `./abrir_en_android_studio.sh`

El script prepara el proyecto con tu Flutter (`flutter create .` solo agrega
lo que falte, no borra nada; luego `flutter pub get`) y abre Android Studio.

**Opción manual:** en Android Studio → *File → Open* → elige la carpeta
`merkalocal` (la que tiene `pubspec.yaml`). Si sale el aviso
*"Pub get has not been run"*, da clic en **Get dependencies**.

> La primera vez que corras la app, Gradle descarga cosas (≈ 5–10 min con
> buena conexión). Las siguientes veces es rápido.

> **Importante (versión 1.1):** la app ahora usa paquetes de pub.dev (SQLite,
> GPS, cámara, acelerómetro…). Si ya tenías el proyecto abierto, corre
> `flutter pub get` y luego **desinstala la versión anterior del celular**
> antes de correrla, para que se cree la base de datos desde cero.

## Correrla en tu celular

1. En el celular: *Ajustes → Acerca del teléfono* → toca **7 veces**
   "Número de compilación" para activar las *Opciones de desarrollador*.
2. *Ajustes → Sistema → Opciones de desarrollador* → activa **Depuración USB**.
3. Conecta el celular con cable USB y acepta el mensaje
   **"¿Permitir depuración USB?"** en la pantalla del celular.
4. En Android Studio, arriba, elige tu celular en la lista de dispositivos
   y presiona **▶ Run 'main.dart'** (o `Shift + F10`).

Sin cable (Android 11+): *Device Manager → Pair Devices Using Wi-Fi* y escanea
el QR desde *Opciones de desarrollador → Depuración inalámbrica*.

## Instalarla como app (APK)

En Android Studio: *Build → Flutter → Build APK*, o en terminal:

```bash
flutter build apk --release --obfuscate --split-debug-info=build/simbolos
```

`--obfuscate` revuelve los nombres de clases y funciones del código Dart para
que sea más difícil de leer si alguien descompila el APK.
El archivo queda en `build/app/outputs/flutter-apk/app-release.apk`.
Pásalo al celular (WhatsApp, cable, Drive…) y ábrelo para instalarlo
(Android pedirá permitir "instalar apps de origen desconocido").

## Si algo falla

| Problema | Solución |
|---|---|
| `flutter.sdk not set in local.properties` | Corre `flutter pub get` en la carpeta del proyecto (o el script). |
| "Dart SDK is not configured" / no aparece ▶ | *Settings → Languages & Frameworks → Flutter* → pon la ruta de tu Flutter SDK. |
| El celular no aparece | Cambia el modo USB a "Transferencia de archivos", revisa `flutter devices`; en Windows instala el driver USB de tu marca. |
| Avisos amarillos de Gradle/Kotlin "will soon be dropped" | Son solo avisos; la app compila igual. |
| `MissingPluginException` al probar GPS, cámara o sonido | Detén la app y córrela de nuevo con ▶ (el *hot reload* no instala paquetes nuevos). |
| "Detectar mi ubicación" tarda o falla | Activa la ubicación del celular y pruébalo cerca de una ventana o al aire libre. |

Versiones de Android usadas (probadas por Flutter en su plantilla 3.41):
Gradle 8.14 · Android Gradle Plugin 8.11.1 · Kotlin 2.2.20 · minSdk 24
(Android 7.0 o más nuevo). Funcionan con Flutter 3.35 hasta 3.47.

## Estructura

```
merkalocal/
├── abrir_en_android_studio.bat / .sh   abre el proyecto en Android Studio
├── pubspec.yaml                         nombre, versión, dependencias, assets y fuente Poppins
├── assets/fonts/                        Poppins 400 / 600 / 700 + licencia OFL
├── assets/images/logo_merkalocal.png    logotipo (pantalla "¿Dónde estás?")
├── assets/audio/alerta.wav              sonido de alerta (sacudir en Emergencias)
├── android/                             proyecto Android (permisos y seguridad en AndroidManifest.xml)
├── test/widget_test.dart                pruebas (flutter test)
└── lib/
    ├── main.dart                        abre la BD y la sesión, luego MyApp
    ├── datos/base_datos.dart            SQLite: CREATE TABLE, índices, datos iniciales
    ├── datos/repositorio.dart           consultas (SELECT/INSERT/DELETE con parámetros "?")
    ├── datos/semillas.dart              datos iniciales (municipios, negocios, productos, contactos)
    ├── servicios/ubicacion.dart         sensor GPS (geolocator)
    ├── servicios/fotos.dart             cámara y galería (image_picker)
    ├── servicios/sonidos.dart           audio + vibración (audioplayers)
    ├── servicios/llamadas.dart          marcador del teléfono (url_launcher)
    ├── servicios/sesion.dart            sesión cifrada (flutter_secure_storage)
    ├── tema/                            colores, tipografía y ThemeData
    ├── estado/app_estado.dart           municipio elegido (ValueNotifier)
    ├── utilidades/texto.dart            búsqueda sin acentos, precios
    ├── modelos/                         clases con fromMap / toMap
    └── vistas/                          pantallas + widgets/
```

## Guía de estilo aplicada

**Colores** (`lib/tema/colores.dart`, mismos nombres que la guía):

| Token | HEX | Dónde se usa en la app |
|---|---|---|
| Navy | `#0B1B50` | Títulos (barra superior, H2/H3), etiqueta "Recomendado", texto de botones secundarios |
| Blue | `#2878F5` | Botones principales, botón "+", pestaña y chip activos, foco de campos, teléfonos |
| Dark blue | `#1467E8` | Precios, "Abierto", frase ⚡, efecto al presionar botones |
| Ink | `#17203C` | Texto principal |
| Muted | `#667085` | Texto secundario, metadatos, pestañas inactivas, íconos de ayuda |
| Page | `#EDF4FD` | Fondo general |
| Soft blue | `#EAF3FF` | Chip "Filtros", avatares, botón de municipio, "¿Necesitas ayuda?", botón "Continuar con celular" |
| Pale | `#F8FBFF` | Lista de resultados de municipios, avatares del directorio |
| White | `#FFFFFF` | Tarjetas, barra superior e inferior, campos de búsqueda |
| Border | `#E1E8F2` | Bordes, divisores, estado "Cerrado" |

Excepciones (comentadas en el código): el logotipo **MerkaLocal** y el ícono de
la app conservan su verde y naranja (la *regla de origen* dice que los colores
de logos no son parte de la paleta), la "G" de Google conserva su azul, y la
tarjeta **911**, los mensajes de error y el botón "Eliminar" usan rojo porque la
guía no tiene color de alerta.

**Tipografía** (`lib/tema/tipografia.dart`): familia **PoppinsLocal** (Poppins
incluida en la app) con respaldo Poppins, "Segoe UI", Arial, sans-serif; solo
pesos 400, 600 y 700.

| Nivel | Tamaño · peso | Dónde se usa en la app |
|---|---|---|
| H1 | 48 · 700 | Definido; en celular no cabe, se reserva para tablet/web |
| H2 | 30 · 700 | Título principal: "¿Dónde estás?", "Bienvenido a MerkaLocal", nombre en el detalle |
| H3 | 21 · 700 | Barra superior, tarjetas de negocio/producto, mensajes vacíos, 911 |
| Cuerpo | 16–17 · 400 | Descripciones, campos de texto, opciones del menú |
| Meta | 12–13 · 600 | Encabezados de sección, categorías, horarios, notas de ayuda |
| Botón / nav | 13–15 · 700 | Botones, pestañas, chips, barra inferior |

## Qué hace cada función nueva (v1.1)

| Función | Dónde probarla | Paquete |
|---|---|---|
| Base de datos SQLite | Buscar (filtros y orden), publicar y eliminar productos | `sqflite` |
| GPS | Inicio → "Detectar mi ubicación" (pide permiso) | `geolocator` |
| Cámara / galería | Botón "+" → iniciar sesión → Publicar producto | `image_picker` |
| Acelerómetro | Emergencias → sacude el celular → "¿Llamar al 911?" con sonido | `sensors_plus`, `audioplayers` |
| Llamar | Emergencias o detalle de negocio → toca un número → Llamar | `url_launcher` |
| Sesión segura | Perfil → "Continuar con celular" (código en modo demostración) | `flutter_secure_storage` |

## Lo que sigue simulado

| Qué | Ahora | Para hacerlo real |
|---|---|---|
| Código por SMS | Se muestra en pantalla ("modo demostración") | servicio de SMS / `firebase_auth` |
| Continuar con Google | Muestra "Próximamente" | `firebase_auth` + `google_sign_in` |
| ¿Necesitas ayuda? (WhatsApp) | Muestra "Próximamente" | `url_launcher` con un número real |
| Datos compartidos entre celulares | Cada celular tiene su propia BD | API (PHP/MySQL, Firebase…) |

**Ojo:** en `datos/semillas.dart`, 911, 089 y 071 son números nacionales
reales; los que empiezan con `919 000` son de ejemplo.
