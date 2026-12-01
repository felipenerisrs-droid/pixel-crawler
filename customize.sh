#!/usr/bin/env bash
# Ajusta o projeto Android gerado pelo Capacitor: tela cheia, horizontal, ícone, splash escuro e versão.
# Uso: customize.sh <pasta do projeto android> <appId> <ícone.png> <numero da versão>
set -euo pipefail
ANDROID="$1"; APPID="$2"; ICON="$3"; VER="${4:-1}"
IM=convert; command -v convert >/dev/null 2>&1 || IM="magick"

# 1) Sempre na horizontal (os dois jogos são feitos para isso)
MANIFEST="$ANDROID/app/src/main/AndroidManifest.xml"
sed -i 's#android:name="\.MainActivity"#android:name=".MainActivity"\n            android:screenOrientation="sensorLandscape"#' "$MANIFEST"
grep -q sensorLandscape "$MANIFEST" || { echo "ERRO: não consegui travar a orientação"; exit 1; }

# 2) Tela cheia imersiva, tela sempre ligada e uso da área do entalhe (notch)
DIR="$ANDROID/app/src/main/java/$(echo "$APPID" | tr . /)"
mkdir -p "$DIR"
cat > "$DIR/MainActivity.java" <<JAVA
package $APPID;

import android.os.Build;
import android.os.Bundle;
import android.view.WindowManager;
import androidx.core.view.WindowCompat;
import androidx.core.view.WindowInsetsCompat;
import androidx.core.view.WindowInsetsControllerCompat;
import com.getcapacitor.BridgeActivity;

public class MainActivity extends BridgeActivity {
    @Override
    public void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        if (Build.VERSION.SDK_INT >= 28) {
            WindowManager.LayoutParams lp = getWindow().getAttributes();
            lp.layoutInDisplayCutoutMode = WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES;
            getWindow().setAttributes(lp);
        }
        hideBars();
    }

    @Override
    public void onWindowFocusChanged(boolean hasFocus) {
        super.onWindowFocusChanged(hasFocus);
        if (hasFocus) hideBars();
    }

    private void hideBars() {
        WindowCompat.setDecorFitsSystemWindows(getWindow(), false);
        WindowInsetsControllerCompat c = new WindowInsetsControllerCompat(getWindow(), getWindow().getDecorView());
        c.hide(WindowInsetsCompat.Type.systemBars());
        c.setSystemBarsBehavior(WindowInsetsControllerCompat.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE);
    }
}
JAVA

# 3) Ícone do app (PNG em todas as densidades; remove o ícone adaptativo padrão do Capacitor)
RES="$ANDROID/app/src/main/res"
rm -rf "$RES/mipmap-anydpi-v26"
for pair in mdpi:48 hdpi:72 xhdpi:96 xxhdpi:144 xxxhdpi:192; do
  d="${pair%%:*}"; s="${pair##*:}"; mkdir -p "$RES/mipmap-$d"
  for n in ic_launcher ic_launcher_round ic_launcher_foreground; do
    $IM "$ICON" -resize "${s}x${s}!" "$RES/mipmap-$d/$n.png"
  done
done

# 4) Splash padrão (logo do Capacitor em fundo branco) -> fundo escuro liso, sem piscar branco
while IFS= read -r f; do
  dim="$(identify -format '%wx%h' "$f")"
  $IM -size "$dim" xc:'#0b0e1a' "$f"
done < <(find "$RES" -type f -name 'splash.png')
mkdir -p "$RES/values"
cat > "$RES/values/colors.xml" <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="colorPrimary">#0b0e1a</color>
    <color name="colorPrimaryDark">#0b0e1a</color>
    <color name="colorAccent">#f4b73f</color>
</resources>
XML

# 5) Versão do app (sobe a cada compilação para o Android aceitar como atualização)
G="$ANDROID/app/build.gradle"
sed -i -E "s/versionCode [0-9]+/versionCode $VER/; s/versionName \"[^\"]*\"/versionName \"1.$VER\"/" "$G"
grep -q "versionCode $VER" "$G" || { echo "ERRO: não consegui ajustar a versão"; exit 1; }
echo "customize.sh OK ($APPID, versão 1.$VER)"
