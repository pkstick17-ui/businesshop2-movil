#!/usr/bin/env bash
# ============================================================
#  Abre el proyecto BusinessSHOP en Android Studio (Linux / macOS).
#  Uso:  ./abrir_en_android_studio.sh
# ============================================================
cd "$(dirname "$0")" || exit 1

if command -v flutter >/dev/null 2>&1; then
  echo "Preparando el proyecto con Flutter..."
  flutter create --platforms=android --project-name businesshop --org com.example .
  flutter pub get
else
  echo "[Aviso] No encontré el comando 'flutter' en el PATH."
  echo "Android Studio te pedirá configurar la ruta de Flutter al abrir."
fi

abrir() {
  echo "Abriendo Android Studio..."
  nohup "$1" "$PWD" >/dev/null 2>&1 &
  exit 0
}

# macOS
if [[ "$OSTYPE" == darwin* ]]; then
  open -a "Android Studio" "$PWD" && exit 0
fi

# Comandos instalados (AUR, snap, Toolbox, etc.)
for cmd in android-studio studio studio.sh; do
  if command -v "$cmd" >/dev/null 2>&1; then abrir "$cmd"; fi
done

# Rutas comunes
for f in /opt/android-studio/bin/studio.sh \
         /usr/local/android-studio/bin/studio.sh \
         "$HOME/android-studio/bin/studio.sh" \
         "$HOME/.local/share/JetBrains/Toolbox/apps/android-studio/bin/studio.sh" \
         /snap/bin/android-studio; do
  if [ -x "$f" ]; then abrir "$f"; fi
done

echo
echo "No encontré Android Studio."
echo "Ábrelo tú mismo y usa: File > Open > $PWD"
exit 1
