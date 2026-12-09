# Mornye Absolute Red

Versión modificada y **no oficial** de [Mornye](https://github.com/mornyeapp/Mornye) 5.5.0 (+181),
con la identidad visual de xB-IOs Terminal: negro dominante, rojo `#E01B1B`, texto hueso,
Orbitron, Cutive Mono y Quantico (letras de canciones en Geist Pixel), y el logo xB rojo como
icono. Se compila para Android (ARM64) y Windows (x64).

Base exacta del código: commit `4907776908cbcc88063a94336c9ebc0bf5d05a0a`.

---

## 1. Qué cambia (solo lo visual)

- **Tres temas** en Ajustes → Apariencia (reemplazan al selector Claro/Oscuro/Sistema; todos son
  oscuros): **xB** (la terminal negra y roja), **Mely** y **Personalizado**. Ver la sección 1.1.
- Botones, listas, ajustes, cabeceras, menú inferior y mini reproductor rediseñados.
- Reproductor completo: portada enmarcada con esquinas rojas, glitch al cambiar de tema,
  barra de progreso roja propia y fondo con cuadrícula.
- Karaoke: lo cantado en gris, la palabra actual en el color del tema (rojo en xB) y lo que
  falta en el color de texto. Funciona en los tres temas y usa la misma sincronización palabra
  por palabra de Mornye.
- Secuencia de arranque breve (se salta tocando la pantalla), líneas de barrido, grano y viñeta.
- Icono, icono de notificación y pantalla de arranque nativa en negro y rojo. Los widgets del
  escritorio (estilo "Oscuro"/terminal) toman los colores del tema elegido.
- Barras deslizables propias: **bloques** para el progreso de la canción y **regla** para volumen,
  ajustes y ecualizador.
- Botones seleccionados con aro rojo, brillo y barrita; historial, etiquetas y "Audio info" en rojo.
- Traducción completa a **Español (Latinoamérica)**: se elige en Ajustes → Idioma.
- Windows: nombre, icono, barra de título oscura e instalador en español.

No se tocaron: backend Rust, bases de datos, descargas, proveedores de letras, extensiones,
permisos de Android ni el identificador `com.zarz.mornye`. No se agregaron dependencias.

### Cambios de comportamiento

- La búsqueda automática de actualizaciones viene **apagada** y **nunca es obligatoria**.
  La app oficial puede forzar la actualización y eso te dejaría bloqueado en esta versión.
- En el widget del reproductor, el estilo "Oscuro" ahora es el terminal y es el predeterminado.
  "Portada" y "Claro" siguen como antes.
- El widget del reproductor suma el estilo **"Cristal"** (en inglés, "Glass"), con cualquier tema.
  Se elige al poner el widget, o después manteniéndolo apretado → configurar. Es un panel gris
  translúcido con la portada, el título y el artista, y una barra de progreso con el tiempo
  transcurrido y el que falta. Abajo van favorito, anterior, reproducir/pausar, siguiente y salida
  de audio.
  - La estrella marca o desmarca la canción en favoritos, igual que la de la notificación.
  - Los auriculares abren el selector de salida de audio del sistema en Android 14 o más nuevo; en
    versiones anteriores abren los ajustes de Bluetooth.
  - Android no deja desenfocar el fondo de pantalla detrás de un widget: se ve a través, sin
    desenfoque. Sobre fondos de pantalla muy claros el texto blanco se lee peor.
  - La barra se mueve una vez por segundo solo mientras suena algo, hay un widget Cristal y la
    pantalla está encendida.
  - En widgets chicos se ocultan la barra (poca altura) o favorito, salida y ecualizador (poco
    ancho).
- Al abrir las **letras** de una canción que no tiene, se buscan solas en internet, sin tocar
  "Buscar en línea": una vez por canción y solo si el archivo ya se leyó y no tiene letras
  propias. Si no se encuentran o no hay conexión, queda el botón para reintentar.
- Una sola vez (al instalar o actualizar) la app pone: historial **en lista**, etiquetas de
  calidad **con bits y kbps** y **formato visible** en las canciones de un álbum. Después podés
  cambiarlos en Ajustes y no se vuelven a pisar.

### 1.1 Los temas

| | xB | Mely | Personalizado |
|---|---|---|---|
| Fondo | negro `#0A0A0A` | azul muy oscuro, casi negro | negro con un velo del color elegido |
| Color principal | rojo `#E01B1B` | azul `#020181` | el que elijas en el selector |
| Estilo | terminal (aros, brillo, bloques) | componentes originales de Mornye, ambiente calmado | componentes originales de Mornye |
| Títulos | Orbitron | Barlow | Dosis |
| Texto | Quantico / Cutive Mono | Fredoka | Space Grotesk |
| Letras | Geist Pixel | Caveat | Alexandria |

- El `#020181` sobre un fondo casi negro casi no se lee como **texto**, por eso Mely lo usa para
  rellenos (botones, selección, indicadores) y una versión más clara del mismo azul para texto,
  íconos y barras activas.
- **Opciones de cada tema** (Apariencia → Opciones del tema; se guardan por tema y hay un botón
  para restablecerlas): botones cuadrados, animaciones suaves, modo ligero, efectos de pantalla,
  animación de arranque, títulos en mayúsculas, tipografías del tema, tipografía del tema en las
  letras y fondo negro puro.
- **Modo ligero**: sin ondas ni transiciones, sin efectos de pantalla ni animación de arranque.
  Pensado para teléfonos lentos.
- Si elegís una fuente propia o la del sistema (Apariencia), esa fuente manda sobre las del tema.
- El tema elegido y sus opciones se guardan aparte y **no** entran en la copia de seguridad de la app.
- El icono de la app, el de notificaciones y la pantalla de arranque nativa son recursos fijos de
  Android y **siguen en rojo** con cualquier tema.
- Los **widgets del escritorio** (reproductor con estilo "Oscuro" y descargas) se redibujan con
  los colores del tema elegido cada vez que lo cambiás. Hasta abrir la app por primera vez después
  de instalar, se ven en rojo.

---

## 2. Compilar el APK con GitHub Actions

### 2.1 Subir el código

1. En GitHub, hacé un **fork** de `mornyeapp/Mornye`.
2. En tu PC:

   ```bash
   git clone https://github.com/TU_USUARIO/Mornye.git
   cd Mornye
   git checkout -b absolute-red 4907776908cbcc88063a94336c9ebc0bf5d05a0a
   ```

3. Copiá encima los archivos entregados, **respetando las carpetas**.

Todavía no hagas `push`: primero cargá la firma (2.2 y 2.3).

### 2.2 Crear tu clave de firma (una sola vez)

Necesitás un JDK, que trae `keytool`. Si no lo tenés, en Windows instalalo desde PowerShell con
`winget install EclipseAdoptium.Temurin.25.JDK` y después abrí una ventana nueva.

```bash
keytool -genkeypair -v -keystore mornye-ar.jks -alias mornye-ar -keyalg RSA -keysize 4096 -validity 10000
```

Pasá el archivo a base64 (PowerShell, copia el resultado al portapapeles):

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("$PWD\mornye-ar.jks")) | Set-Clipboard
```

> **Guardá `mornye-ar.jks` y su contraseña en un lugar seguro y fuera del repositorio.**
> Si los perdés, no vas a poder actualizar la app sin desinstalarla.
> No se los pases a nadie.

### 2.3 Cargar los secretos

En tu fork: **Settings → Secrets and variables → Actions → New repository secret**.

| Secreto | Contenido |
|---|---|
| `KEYSTORE_BASE64` | el texto base64 copiado |
| `KEY_ALIAS` | `mornye-ar` |
| `KEYSTORE_PASSWORD` | la contraseña que elegiste |
| `KEY_PASSWORD` | opcional, solo si la clave tiene otra contraseña |
| `LASTFM_API_KEY`, `LASTFM_API_SECRET` | opcionales, para Last.fm |

Después entrá a la pestaña **Actions** y habilitá los workflows (GitHub los trae apagados en los forks).

### 2.4 Compilar

```bash
git add -A
git commit -m "Mornye Absolute Red"
git push -u origin absolute-red
```

El workflow **Mornye Absolute Red** arranca solo. Puede tardar bastante la primera vez.

- Job **Compilar APK Android**: si queda en verde, al pie de la ejecución aparece el artefacto
  `Mornye-Absolute-Red-android`. Es un `.zip` (hay que descomprimirlo antes de instalar) con:
  - `Mornye-Absolute-Red-arm64.apk`: teléfonos de 64 bits (Moto G72, Samsung A56, la mayoría).
  - `Mornye-Absolute-Red-arm32.apk`: teléfonos con Android de 32 bits (Redmi A3 y similares).
    Si Android dice que la app "no es compatible", es este.
  - `Mornye-Absolute-Red-universal.apk`: trae las dos; sirve en cualquiera pero pesa más. Es el
    que conviene pasar a alguien que no sabe qué teléfono tiene.
  - `SHA256SUMS.txt`.
- Job **Compilar Windows x64**: artefacto `Mornye-Absolute-Red-windows-x64`, con el instalador
  (`...-setup.exe`), la versión portable (`...-portable.zip`) y `SHA256SUMS-windows.txt`.
- Job **Analizar y testear**: si queda en rojo, no des la versión por buena. Copiá el registro
  del error para corregirlo.

Si algo falla, pasame el texto del paso en rojo.

Consejo opcional: para comprobar que la cadena de compilación funciona sin mis cambios,
subí primero solo `.github/workflows/absolute-red.yml` y mirá que compile el original.

---

## 3. Instalar en el Moto G72 (Android 13)

Usa el mismo identificador que Mornye original, con otra firma. **Hay que desinstalar el original**,
y al hacerlo se borran sus datos.

1. En el Mornye original: **Ajustes → Copia de seguridad y Restauración → Crear archivo de copia
   de seguridad**. Guardá el archivo (`.sflb`) fuera de la app: Descargas, Drive o la PC.
2. Comprobá que el archivo exista antes de seguir.
3. Anotá tu carpeta de descargas. Si tenés música guardada en una carpeta interna de la app,
   copiala a otro lado.
4. Desinstalá Mornye.
5. Pasá `Mornye-Absolute-Red-arm64.apk` (o el universal) al teléfono y abrilo. Android te va a
   pedir permitir "instalar apps desconocidas" para el explorador de archivos que uses.
6. Abrí la app, completá el inicio, restaurá la copia y volvé a elegir las carpetas si te lo pide.
7. Después de restaurar, revisá que **buscar actualizaciones** siga apagado: la copia puede
   traer el valor del original.

La copia no incluye tus archivos de música. Si tu Mornye original es más nuevo que 5.5.0,
la restauración podría no ser compatible: no borres la copia ni el APK original.

---

### Actualizar una Absolute Red ya instalada

Si ya tenés una versión anterior de Absolute Red firmada con la misma clave, instalá el APK nuevo
encima: no hay que desinstalar y se conservan los datos.

### Si Android no deja instalar

- **"La app no es compatible con tu teléfono"**: el teléfono tiene Android de 32 bits (pasa en el
  Redmi A3 y otros económicos). Usá `Mornye-Absolute-Red-arm32.apk` o el universal.
- **"No se instaló la app"** (a veces dice "conflicto con un paquete existente"; en Samsung suele
  aparecer sin explicar por qué). El espacio libre casi nunca es la causa, y si el mismo APK se
  instala en otro teléfono, el archivo está bien. Revisá en este orden:
  1. **Hay otro Mornye en el teléfono.** Absolute Red usa el mismo identificador que el Mornye
     oficial (`com.zarz.mornye`) con otra firma, así que no pueden estar instaladas las dos. En
     *Ajustes → Aplicaciones* buscá "Mornye": si aparece el oficial (de GitHub, F-Droid o la
     tienda) o una Absolute Red firmada con otra clave, hacé la copia de seguridad y desinstalalo
     (ver arriba). Si usás la **Carpeta segura** de Samsung o un perfil de trabajo, buscalo también
     ahí: una copia instalada ahí bloquea igual.
  2. **El archivo está incompleto.** Volvé a descargarlo y fijate que pese lo mismo que en GitHub.
     Si es el `.zip` de GitHub, descomprimilo y abrí el `.apk`. Si vino por Drive, WhatsApp o
     Telegram, descargalo y abrilo desde *Mis archivos → Descargas*, no desde la vista previa.
  3. **Play Protect.** Si ofrece "Analizar app", aceptá y esperá. Si dice que la bloqueó: "Más
     detalles → Instalar de todas formas". Si falla sin ningún aviso: *Play Store → tu foto →
     Play Protect → ⚙ → apagá "Analizar apps con Play Protect"*, instalá y volvé a prenderlo.
  4. **Bloqueador automático (Samsung).** En *Ajustes → Seguridad y privacidad → Bloqueador
     automático* (Auto Blocker) tiene que estar apagado para instalar APK de fuera de Galaxy Store
     o Play Store. También hay que permitir "Instalar apps desconocidas" para la app desde la que
     se abre el APK (Mis archivos, Chrome, WhatsApp...).
- **Ver el motivo exacto** (con una PC): activá la depuración USB en el teléfono, conectalo y
  corré `adb install Mornye-Absolute-Red-arm64.apk`. El error dice qué pasa:

  | Error | Causa |
  |---|---|
  | `INSTALL_FAILED_UPDATE_INCOMPATIBLE` o `signatures do not match` | otro Mornye con otra firma (punto 1) |
  | `INSTALL_PARSE_FAILED_...` o `INSTALL_FAILED_INVALID_APK` | archivo roto o incompleto (punto 2) |
  | `INSTALL_FAILED_VERIFICATION_FAILURE` | Play Protect (punto 3) |
  | `INSTALL_FAILED_NO_MATCHING_ABIS` | APK de otra arquitectura: usá el universal |
  | `INSTALL_FAILED_INSUFFICIENT_STORAGE` | falta espacio |

  Con `adb shell "pm list packages -u | grep mornye"` se ve si queda algún Mornye instalado,
  también en la Carpeta segura o en otro perfil.

### Instalar en Windows 10/11 (64 bits)

- **Instalador:** abrí `Mornye-Absolute-Red-windows-x64-setup.exe`. Como no tiene firma digital,
  Windows puede mostrar "Windows protegió su PC": **Más información → Ejecutar de todas formas**.
  Se instala solo para tu usuario, sin permisos de administrador.
- **Portable:** descomprimí el `.zip` en una carpeta y abrí `mornye.exe`.
- Si ya tenías el Mornye oficial en la PC, el instalador lo **reemplaza** y usa los mismos datos.
  Hacé antes una copia de seguridad desde la app.

---

## 4. Lista de prueba en el teléfono

- [ ] Arranque, navegación entre pestañas y botón atrás.
- [ ] Reproducir MP3, FLAC y otro formato que uses; pausa, salto, barra de progreso.
- [ ] Reproducción en segundo plano, notificación y controles en pantalla bloqueada.
- [ ] Mini reproductor, reproductor completo, cola (reordenar y quitar).
- [ ] Letras: karaoke, seguimiento automático, desplazamiento manual, traducción si la usás.
- [ ] Biblioteca: escaneo, álbumes, artistas, listas, favoritos.
- [ ] Búsqueda y descarga de un tema; pantalla de descargas.
- [ ] Extensiones: instalar, activar, configurar.
- [ ] Ecualizador y ajustes.
- [ ] Widgets en el escritorio: cambiar de tema con la app abierta y ver que el widget del
      reproductor (estilo "Oscuro") y el de descargas cambian de color.
- [ ] Buscar letras en internet con una canción sonando: tienen que aparecer sin cortar la
      canción; al pasar a la siguiente (unos 15 s después) quedan guardadas en el archivo.
- [ ] Abrir las letras de una canción sin letras: se buscan solas, sin tocar "Buscar en línea".
- [ ] Widget "Cristal": ponerlo (o configurarlo) con el estilo Glass; ver que la barra y los
      tiempos avanzan, que saltar en la canción desde la app mueve la barra, y probar la estrella,
      anterior, pausa, siguiente y los auriculares. Achicarlo y agrandarlo.
- [ ] Texto grande del sistema y pantalla horizontal.
- [ ] Apariencia: cambiar entre xB, Mely y Personalizado; mover el selector de color; activar y
      desactivar cada opción; "Restablecer opciones de este tema".
- [ ] Mely y Personalizado: letras de canciones, reproductor completo, menús y diálogos legibles.

---

## 5. Límites de esta compilación

- En Android es la variante **lite**: sin estado en Discord (requiere el Discord SDK).
- La versión de Windows es solo x64 y sale sin firma digital.
- Last.fm necesita tus propias claves de API.
- El buscador de actualizaciones apunta a los lanzamientos **oficiales** de Mornye. Esos APK
  tienen otra firma y no se instalan sobre esta versión.
- Los efectos exclusivos del estilo "Mornye" original (vidrio líquido, desenfoque de letras)
  no se aplican.

---

## 6. Licencias

- Mornye es **LGPL-3.0-only** (ver `LICENSE`, `COPYING` y `NOTICE`). Se conservan todos los avisos.
- Si **compartís el APK** con otras personas: publicá también el código modificado (por ejemplo,
  tu fork con la rama `absolute-red`), mantené los avisos y las licencias, y aclará que es una
  versión no oficial.
- Orbitron, Cutive Mono, Quantico, Geist Pixel, Barlow, Fredoka, Caveat, Dosis, Space Grotesk y
  Alexandria: SIL Open Font License 1.1
  (`assets/fonts/*-LICENSE.txt`).
- El logo xB es de BRUCA.

Esto es una orientación, no asesoramiento legal.
