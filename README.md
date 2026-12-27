![MiLector: lectura, biblioteca y ajustes de tipografía](docs/portada.jpg)

# MiLector

Lector de libros para Android hecho en Flutter. Encuentra los libros que ya tienes en el teléfono, te deja ajustar la lectura a tu gusto, lleva tu historial y traduce libros completos al español con IA.

Funciona sin cuenta. Iniciar sesión solo hace falta para sincronizar entre dispositivos y para traducir.

[Demo](#demo) · [Qué puedes hacer](#qué-puedes-hacer) · [Traductor](#traducir-un-libro-completo) · [Arquitectura](#arquitectura) · [Ejecutar el proyecto](#ejecutar-el-proyecto)

## Demo

<p align="center">
  <img src="docs/demo.gif" width="300" alt="Recorrido por MiLector: abrir un libro, cambiar el tema y la fuente, y ver las estadísticas">
</p>

Grabada en un emulador con libros de dominio público.

## Qué puedes hacer

| Biblioteca | Lectura | Tipografía | Estadísticas |
|:---:|:---:|:---:|:---:|
| <img src="docs/biblioteca.png" width="200" alt="Biblioteca con portadas en cuadrícula"> | <img src="docs/lectura.png" width="200" alt="Página de un libro con tema oscuro"> | <img src="docs/ajustes.png" width="200" alt="Panel con tema, brillo, fuente, tamaño e interlineado"> | <img src="docs/estadisticas.png" width="200" alt="Estadísticas con meta anual y resumen"> |

**Organizar tus libros**
- Escanea el almacenamiento en segundo plano y detecta duplicados.
- Filtra por formato y fecha, busca sin preocuparte por los acentos y agrupa en colecciones.
- Completa portadas y categorías con Open Library, Google Books y Wikidata.

**Leer con comodidad**
- Temas claro, sepia, oscuro, negro o con tus propios colores, además de brillo y luz cálida.
- Incluye Atkinson Hyperlegible, pensada para baja visión, y OpenDyslexic, para lectores con dislexia. También puedes cargar tus propias fuentes.
- Marcadores, subrayados y notas, que se exportan en Markdown o texto.
- Búsqueda dentro del libro, índice y cambio de página con los botones de volumen.

**Seguir tu lectura**
- Meta anual, rachas, tiempo de lectura, puntajes, autores y categorías más leídos.
- Historial con relecturas.
- Copia de seguridad en un archivo JSON y sincronización opcional con tu cuenta de Google.

### Formatos

| Formato | En la biblioteca | Se puede leer |
|---|:---:|:---:|
| EPUB, PDF, MOBI, AZW3, FB2 | Sí | Sí |
| TXT, DOC, DOCX, ODT, CHM, CBZ, CBR | Sí | Todavía no |

Los libros con DRM no se pueden abrir.

## Traducir un libro completo

Desde la ficha de un EPUB en inglés, **Traducir al español** crea un libro nuevo y deja el original intacto. La traducción conserva el formato, el índice, las imágenes y los enlaces.

| Original | Traducción |
|---|---|
| **Down the Rabbit-Hole**<br>Alice was beginning to get very tired of sitting by her sister on the bank, and of having nothing to do… | **Por la madriguera del conejo**<br>Alice empezaba a cansarse de estar sentada junto a su hermana en la orilla, sin tener nada que hacer… |

La app muestra el costo estimado antes de empezar. Después puedes cerrarla: el trabajo sigue en el servidor y el libro aparece en tu biblioteca al volver.

```mermaid
sequenceDiagram
    actor Lector as Quien lee
    participant App as MiLector
    participant FB as Firebase
    participant API as API en Cloud Run
    participant IA as Google Translate y Claude

    Lector->>App: Traducir al español
    App->>FB: Sube el EPUB
    App->>API: Pide la estimación
    API-->>App: Tamaño, motor y costo
    Lector->>App: Confirma
    App->>API: Crea el trabajo
    API->>IA: Traduce y revisa el texto
    API->>FB: Actualiza el avance
    FB-->>App: Avance en tiempo real
    API->>FB: Guarda el EPUB traducido
    App->>FB: Descarga el libro
```

El servidor es un proyecto propio, [`epub-translator-api`](https://github.com/nazarethcr11/epub-translator-api), hecho con Python y FastAPI. Como cada traducción tiene un costo, el servicio publicado solo acepta cuentas autorizadas.

## Arquitectura

El código se organiza por funcionalidades. Cada una separa los datos, las reglas y la interfaz.

```text
lib/
├── core/               Base de datos, navegación, almacenamiento, red y tema
└── features/
    ├── library/        Biblioteca, escáner, ficha del libro y datos en línea
    ├── reader/         Lectores, ajustes de lectura y anotaciones
    ├── seguimiento/    Estados, metas y estadísticas
    ├── respaldo/       Copia de seguridad en JSON
    ├── sincronizacion/ Cuenta de Google y Firestore
    ├── traduccion/     Cliente de la API de traducción
    ├── onboarding/     Bienvenida y permisos
    └── settings/       Ajustes de la app
```

| Área | Tecnología |
|---|---|
| Interfaz y estado | Flutter, Riverpod, go_router, fl_chart |
| Datos locales | SQLite con Drift |
| Lectores | pdfrx para PDF y [foliate-js](https://github.com/johnfactotum/foliate-js) para los demás formatos |
| Nube | Firebase Auth, Firestore y Storage |
| Android | Kotlin para permisos, archivos, brillo y botones de volumen |

### Decisiones técnicas

- **Una interfaz para todos los lectores.** `ReaderEngine` define cómo abrir, buscar y moverse por un libro. Las barras, el índice y la búsqueda son los mismos para todos los formatos.
- **Escaneo fuera del hilo principal.** Un `Isolate` recorre los archivos y omite los que no cambiaron, para no bloquear la interfaz.
- **El libro no accede a internet.** El contenido se carga desde el dispositivo y el visor bloquea los recursos externos.
- **Combinación campo por campo.** Si cambias datos distintos del mismo libro en dos dispositivos, se conservan ambos cambios. Si es el mismo dato, gana el más reciente.
- **Traducciones que se retoman.** Cada trabajo se guarda en el dispositivo antes de mostrarse, así que cerrar la app no lo pierde.

## Ejecutar el proyecto

Necesitas Flutter 3.50 o posterior, un dispositivo o emulador con Android 8.0 (API 26) o superior y un proyecto de [Firebase](https://console.firebase.google.com). La configuración de Firebase no está en el repositorio y la app no compila sin ella, así que debes generar la tuya.

1. Copia `firebase.example.json` como `firebase.json`.

2. Instala las dependencias y genera `google-services.json` y `firebase_options.dart`:

   ```bash
   flutter pub get
   dart pub global activate flutterfire_cli
   flutterfire configure --platforms=android
   ```

3. Inicia la app:

   ```bash
   flutter run
   ```

Con esto funcionan la biblioteca, los lectores, las estadísticas y las copias de seguridad.

<details>
<summary><strong>Activar la sincronización y la traducción</strong></summary>

1. En Firebase, activa **Authentication** con Google, **Firestore** y **Storage**.
2. Registra la huella SHA-1 de tu clave de depuración en la app de Android. Google solo permite iniciar sesión con las firmas registradas. Después, repite `flutterfire configure`.
3. Publica las reglas:

   ```bash
   firebase deploy --only firestore:rules,storage --project TU_PROYECTO
   ```

4. Para traducir, despliega [`epub-translator-api`](https://github.com/nazarethcr11/epub-translator-api) e indica su dirección:

   ```bash
   flutter run --dart-define=URL_TRADUCTOR=https://tu-servicio.run.app
   ```

</details>

### Pruebas

```bash
flutter analyze
flutter test
```

Hay más de 300 pruebas. Cubren las migraciones de la base de datos, el escáner, los filtros, las estadísticas, la sincronización y la traducción. Las de sincronización y traducción usan una nube simulada, así que no se conectan a Firebase, aunque sí necesitas haber generado la configuración.

Si cambias las tablas de la base de datos, vuelve a generar el código:

```bash
dart run build_runner build
```

## Próximos pasos

- Leer cómics en CBZ y CBR.
- Leer documentos TXT, DOCX y ODT.
- Buscar libros en carpetas concretas, sin dar acceso a todos los archivos.
- Seleccionar texto en los PDF.

## Créditos

- [foliate-js](https://github.com/johnfactotum/foliate-js), de John Factotum, con licencia MIT.
- Fuentes [Literata](assets/fuentes/Literata-OFL.txt), [Atkinson Hyperlegible](assets/fuentes/AtkinsonHyperlegible-OFL.txt) y [OpenDyslexic](assets/fuentes/OpenDyslexic-OFL.txt), con licencia SIL Open Font License.
- Datos de libros de Open Library, Google Books y Wikidata.

Hecho por [Silene Casma](https://github.com/nazarethcr11).
