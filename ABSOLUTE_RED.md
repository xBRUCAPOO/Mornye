# Mornye Absolute Red

Versión modificada y **no oficial** de [Mornye](https://github.com/mornyeapp/Mornye) 5.5.0 (+181),
con la identidad visual de xB-IOs Terminal: negro dominante, rojo `#E01B1B`, texto hueso,
Orbitron, Cutive Mono e Inter, y el logo xB rojo como icono.

Base exacta del código: commit `4907776908cbcc88063a94336c9ebc0bf5d05a0a`.

---

## 1. Qué cambia (solo lo visual)

- Tema único oscuro "terminal". Las opciones de estilo, color y tema quedan ocultas en Apariencia.
- Botones, listas, ajustes, cabeceras, menú inferior y mini reproductor rediseñados.
- Reproductor completo: portada enmarcada con esquinas rojas, glitch al cambiar de tema,
  barra de progreso roja propia y fondo con cuadrícula.
- Karaoke: lo cantado en gris, la palabra actual en rojo y lo que falta en hueso.
  Usa la misma sincronización palabra por palabra de Mornye.
- Secuencia de arranque breve (se salta tocando la pantalla), líneas de barrido, grano y viñeta.
- Icono, icono de notificación, pantalla de arranque nativa y widgets en negro y rojo.

No se tocaron: backend Rust, bases de datos, descargas, proveedores de letras, extensiones,
permisos de Android ni el identificador `com.zarz.mornye`. No se agregaron dependencias.

### Cambios de comportamiento

- La búsqueda automática de actualizaciones viene **apagada** y **nunca es obligatoria**.
  La app oficial puede forzar la actualización y eso te dejaría bloqueado en esta versión.
- En el widget del reproductor, el estilo "Oscuro" ahora es el terminal y es el predeterminado.
  "Portada" y "Claro" siguen como antes.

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

Necesitás un JDK instalado (`keytool` viene incluido; Android Studio también lo trae).

```bash
keytool -genkeypair -v -keystore mornye-ar.jks -alias mornye-ar -keyalg RSA -keysize 4096 -validity 10000
```

Pasá el archivo a base64 (PowerShell, copia el resultado al portapapeles):

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("mornye-ar.jks")) | Set-Clipboard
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

- Job **Compilar APK ARM64**: si queda en verde, al pie de la ejecución aparece el artefacto
  `Mornye-Absolute-Red-arm64`. Es un `.zip` que contiene `Mornye-Absolute-Red-arm64.apk`
  y `SHA256SUMS.txt`.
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
5. Pasá `Mornye-Absolute-Red-arm64.apk` al teléfono y abrilo. Android te va a pedir permitir
   "instalar apps desconocidas" para el explorador de archivos que uses.
6. Abrí la app, completá el inicio, restaurá la copia y volvé a elegir las carpetas si te lo pide.
7. Después de restaurar, revisá que **buscar actualizaciones** siga apagado: la copia puede
   traer el valor del original.

La copia no incluye tus archivos de música. Si tu Mornye original es más nuevo que 5.5.0,
la restauración podría no ser compatible: no borres la copia ni el APK original.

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
- [ ] Widgets en el escritorio.
- [ ] Texto grande del sistema y pantalla horizontal.

---

## 5. Límites de esta compilación

- Es la variante **lite**: sin estado en Discord (requiere el Discord SDK).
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
- Orbitron y Cutive Mono: SIL Open Font License 1.1 (`assets/fonts/*-LICENSE.txt`).
- El logo xB es de BRUCA.

Esto es una orientación, no asesoramiento legal.
