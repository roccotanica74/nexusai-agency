#!/usr/bin/env bash
# pod_setup.sh - prepara un pod Vast per il lavoro HistoriaKids:
#   Godot 4.8 + export templates + JDK 17 + Android SDK + keystore debug
#   Blender 4.5.9 LTS (con le librerie di sistema che gli mancano)
#   python3 + venv (per i validatori GLB)
#
# Idempotente: si puo' rilanciare; salta cio' che trova gia' installato.
# Log: /var/log/pod_setup.log
# Al termine stampa "=== PRONTO ===" e il report delle versioni.
set -uo pipefail
LOG=/var/log/pod_setup.log
exec >> "$LOG" 2>&1
echo "=== START $(date) ==="

export DEBIAN_FRONTEND=noninteractive
export ANDROID_HOME=/opt/android
export ANDROID_SDK_ROOT=/opt/android

# ---------------------------------------------------------------- 1. sistema
echo "--- pacchetti di sistema ---"
apt-get update -qq
apt-get install -y -qq \
  curl unzip xz-utils git ffmpeg ca-certificates \
  python3 python3-venv python3-pip \
  openjdk-17-jdk-headless \
  xvfb libgl1-mesa-dri \
  libgl1 libglib2.0-0 libsm6 libxrender1 libxext6 libxi6 libxfixes3 \
  libxxf86vm1 libxkbcommon0 libgomp1 >/dev/null 2>&1
echo "jdk: $(java -version 2>&1 | head -1)"

# ---------------------------------------------------------------- 2. Blender
BLENDER_DIR=/opt/blender-4.5.9-linux-x64
if [ ! -x "$BLENDER_DIR/blender" ]; then
  echo "--- scarico Blender 4.5.9 LTS ---"
  curl -sL -o /tmp/blender.tar.xz https://download.blender.org/release/Blender4.5/blender-4.5.9-linux-x64.tar.xz
  tar xf /tmp/blender.tar.xz -C /opt && rm -f /tmp/blender.tar.xz
fi
ln -sf "$BLENDER_DIR/blender" /usr/local/bin/blender
blender --version | head -1

# ---------------------------------------------------------------- 3. Godot
GODOT_BIN=/opt/godot/Godot_v4.8-stable_linux.x86_64
if [ ! -x "$GODOT_BIN" ]; then
  echo "--- scarico Godot 4.8 ---"
  mkdir -p /opt/godot
  curl -sL -o /tmp/godot.zip https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_linux.x86_64.zip
  unzip -oq /tmp/godot.zip -d /opt/godot && rm -f /tmp/godot.zip
  chmod +x "$GODOT_BIN"
fi
ln -sf "$GODOT_BIN" /usr/local/bin/godot
godot --version

TPL="$HOME/.local/share/godot/export_templates/4.8.stable"
if [ ! -f "$TPL/android_debug.apk" ] && [ ! -f "$TPL/android_release.apk" ]; then
  echo "--- scarico export templates 4.8 ---"
  mkdir -p "$TPL"
  curl -sL -o /tmp/templates.tpz https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_export_templates.tpz
  rm -rf /tmp/tpl && mkdir -p /tmp/tpl
  unzip -oq /tmp/templates.tpz -d /tmp/tpl && rm -f /tmp/templates.tpz
  mv /tmp/tpl/templates/* "$TPL"/
fi
echo "templates: $(ls "$TPL" | wc -l) file (android_release presente: $(test -f "$TPL/android_release.apk" && echo si || echo NO))"

# ---------------------------------------------------------------- 4. Android SDK
if [ ! -x /opt/android/cmdline-tools/latest/bin/sdkmanager ]; then
  echo "--- scarico Android cmdline-tools ---"
  mkdir -p /opt/android/cmdline-tools
  curl -sL -o /tmp/cmdline.zip https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip
  unzip -oq /tmp/cmdline.zip -d /tmp/cmdl && rm -f /tmp/cmdline.zip
  mv /tmp/cmdl/cmdline-tools /opt/android/cmdline-tools/latest
  rm -rf /tmp/cmdl
fi
export PATH=/opt/android/cmdline-tools/latest/bin:$PATH
if [ ! -d /opt/android/build-tools/36.1.0 ] || [ ! -d /opt/android/platforms/android-36 ]; then
  echo "--- installo build-tools 36.1.0 e android-36 ---"
  yes | sdkmanager --sdk_root=/opt/android --licenses >/dev/null 2>&1
  sdkmanager --sdk_root=/opt/android "platform-tools" "build-tools;36.1.0" "platforms;android-36" >/dev/null 2>&1
fi
echo "sdk: build-tools $(ls /opt/android/build-tools 2>/dev/null | tr '\n' ' ') piattaforme $(ls /opt/android/platforms 2>/dev/null | tr '\n' ' ')"

# keystore debug (quello che usa export_presets.cfg)
if [ ! -f /root/debug.keystore ]; then
  echo "--- creo keystore debug ---"
  keytool -genkeypair -v -keystore /root/debug.keystore -storepass android -alias androiddebugkey \
    -keypass android -keyalg RSA -keysize 2048 -validity 10000 \
    -dname "CN=Android Debug,O=Android,C=US" >/dev/null 2>&1
fi
ls -l /root/debug.keystore

# ------------------------------------------------- 5. impostazioni editor Godot
# Servono a far trovare a Godot (headless) SDK, JDK e keystore.
SETTINGS="$HOME/.config/godot/editor_settings-4.tres"
mkdir -p "$HOME/.config/godot"
JAVA_PATH=$(readlink -f "$(which java)" | sed 's:/bin/java::')
cat > "$SETTINGS" <<EOF
[gd_resource type="EditorSettings" format=3]

[resource]
export/android/android_sdk_path = "/opt/android"
export/android/java_sdk_path = "$JAVA_PATH"
export/android/debug_keystore = "/root/debug.keystore"
export/android/debug_keystore_user = "androiddebugkey"
export/android/debug_keystore_pass = "android"
EOF
echo "editor settings: $SETTINGS (jdk: $JAVA_PATH)"

# ---------------------------------------------------------------- 6. cartelle
mkdir -p /work/project /work/build /work/render /work/assets

# ---------------------------------------------------------------- 7. report
echo "=== VERSIONI ==="
echo "blender : $(blender --version | head -1)"
echo "godot   : $(godot --version)"
echo "java    : $(java -version 2>&1 | head -1)"
echo "sdk     : $ANDROID_HOME"
echo "templates: $TPL"
df -h / | tail -1
echo "=== PRONTO $(date) ==="
