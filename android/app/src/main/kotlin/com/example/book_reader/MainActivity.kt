package com.example.book_reader

import android.app.Activity
import android.app.SearchManager
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.IntentFilter
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.Uri
import android.os.BatteryManager
import android.os.Build
import android.os.Bundle
import android.provider.DocumentsContract
import android.provider.OpenableColumns
import android.view.KeyEvent
import android.view.WindowManager
import android.webkit.MimeTypeMap
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * Actividad única de MiLector. Además de alojar Flutter, expone por un canal
 * lo que Dart no puede hacer solo: leer el archivo recibido por "Abrir con…"
 * y abrir el selector de carpetas del sistema (SAF).
 */
class MainActivity : FlutterActivity() {
    private var canal: MethodChannel? = null

    /** Archivo con el que se abrió la app; Dart lo recoge una sola vez al arrancar. */
    private var archivoInicial: Map<String, Any?>? = null

    /** Respuesta pendiente mientras el selector de carpetas está abierto. */
    private var resultadoCarpeta: MethodChannel.Result? = null

    /** Respuesta pendiente mientras se elige un archivo de fuente. */
    private var resultadoFuente: MethodChannel.Result? = null

    /** Respuesta pendiente mientras se elige dónde guardar o qué abrir. */
    private var resultadoDocumento: MethodChannel.Result? = null

    /** Archivo que se copiará al documento que elija el usuario. */
    private var rutaPorGuardar: String? = null

    /** El lector está abierto y quiere los botones de volumen. */
    private var capturarVolumen = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        archivoInicial = leerArchivo(intent)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val nuevoCanal = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CANAL)
        nuevoCanal.setMethodCallHandler { llamada, resultado ->
            when (llamada.method) {
                "sdkInt" -> resultado.success(Build.VERSION.SDK_INT)
                "archivoInicial" -> {
                    resultado.success(archivoInicial)
                    archivoInicial = null
                }
                "fijarBrillo" -> {
                    fijarBrillo(llamada.arguments as? Double)
                    resultado.success(null)
                }
                "mantenerPantalla" -> {
                    if (llamada.arguments == true) {
                        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                    } else {
                        window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                    }
                    resultado.success(null)
                }
                "nivelBateria" -> resultado.success(nivelBateria())
                "accionTexto" -> resultado.success(
                    accionTexto(llamada.argument<String>("tipo"), llamada.argument<String>("texto"))
                )
                "elegirFuente" -> elegirFuente(resultado)
                "guardarDocumento" -> guardarDocumento(
                    llamada.argument<String>("ruta"),
                    llamada.argument<String>("nombre"),
                    resultado,
                )
                "abrirDocumento" -> abrirDocumento(resultado)
                "estadoRed" -> resultado.success(estadoRed())
                "compartirArchivo" -> resultado.success(
                    compartirArchivo(llamada.argument<String>("ruta"))
                )
                "infoAlmacenamiento" -> resultado.success(infoAlmacenamiento())
                "capturarVolumen" -> {
                    capturarVolumen = llamada.arguments as? Boolean ?: false
                    resultado.success(null)
                }
                "elegirCarpeta" -> elegirCarpeta(resultado)
                "liberarCarpeta" -> {
                    liberarCarpeta(llamada.argument<String>("uri"))
                    resultado.success(null)
                }
                else -> resultado.notImplemented()
            }
        }
        canal = nuevoCanal
    }

    /**
     * Con el lector abierto, los botones de volumen se entregan a Flutter para
     * pasar de página en lugar de cambiar el volumen.
     */
    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        val tecla = event.keyCode
        if (capturarVolumen &&
            (tecla == KeyEvent.KEYCODE_VOLUME_DOWN || tecla == KeyEvent.KEYCODE_VOLUME_UP)
        ) {
            if (event.action == KeyEvent.ACTION_DOWN) {
                val sentido = if (tecla == KeyEvent.KEYCODE_VOLUME_DOWN) 1 else -1
                canal?.invokeMethod("teclaVolumen", sentido)
            }
            return true // También se consume al soltar, para que no suene.
        }
        return super.dispatchKeyEvent(event)
    }

    /** La app ya estaba abierta y llega otro archivo por "Abrir con…". */
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        leerArchivo(intent)?.let { canal?.invokeMethod("archivoRecibido", it) }
    }

    /** Extrae nombre, ruta, tipo y tamaño del archivo de un intent VIEW. */
    private fun leerArchivo(intent: Intent?): Map<String, Any?>? {
        if (intent?.action != Intent.ACTION_VIEW) return null
        val uri = intent.data ?: return null

        var nombre: String? = null
        var ruta: String? = null
        var tamano: Long? = null

        if (uri.scheme == "content") {
            try {
                contentResolver.query(uri, null, null, null, null)?.use { cursor ->
                    if (cursor.moveToFirst()) {
                        val iNombre = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                        if (iNombre >= 0 && !cursor.isNull(iNombre)) nombre = cursor.getString(iNombre)
                        val iTamano = cursor.getColumnIndex(OpenableColumns.SIZE)
                        if (iTamano >= 0 && !cursor.isNull(iTamano)) tamano = cursor.getLong(iTamano)
                        // "_data" trae la ruta real solo con algunos proveedores.
                        val iRuta = cursor.getColumnIndex("_data")
                        if (iRuta >= 0 && !cursor.isNull(iRuta)) ruta = cursor.getString(iRuta)
                    }
                }
            } catch (e: Exception) {
                // El proveedor no deja consultar metadatos: se muestra solo la URI.
            }
        } else if (uri.scheme == "file") {
            ruta = uri.path
            ruta?.let {
                val archivo = File(it)
                nombre = archivo.name
                if (archivo.exists()) tamano = archivo.length()
            }
        }

        val mime = intent.type ?: try {
            contentResolver.getType(uri)
        } catch (e: Exception) {
            null
        }

        return mapOf(
            "uri" to uri.toString(),
            "nombre" to (nombre ?: uri.lastPathSegment),
            "ruta" to ruta,
            "mime" to mime,
            "tamano" to tamano,
        )
    }

    /**
     * Raíces de almacenamiento visibles para el usuario (interno y tarjetas SD)
     * y carpeta privada de la app. Cada volumen expone una carpeta
     * ".../Android/data/<paquete>/files"; su raíz es lo que queda antes.
     */
    private fun infoAlmacenamiento(): Map<String, Any?> {
        val raices = getExternalFilesDirs(null).filterNotNull().mapNotNull { carpeta ->
            val ruta = carpeta.absolutePath
            val corte = ruta.indexOf("/Android/data/")
            if (corte > 0) ruta.substring(0, corte) else null
        }
        return mapOf("raices" to raices, "directorioDatos" to filesDir.absolutePath)
    }

    private fun elegirCarpeta(resultado: MethodChannel.Result) {
        if (resultadoCarpeta != null) {
            resultado.error("ocupado", "Ya hay un selector de carpetas abierto.", null)
            return
        }
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).addFlags(
            Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION
        )
        try {
            resultadoCarpeta = resultado
            @Suppress("DEPRECATION")
            startActivityForResult(intent, CODIGO_ELEGIR_CARPETA)
        } catch (e: ActivityNotFoundException) {
            resultadoCarpeta = null
            resultado.error("sin_selector", "El dispositivo no tiene selector de carpetas.", null)
        }
    }

    @Deprecated("FlutterActivity no ofrece la API de resultados de AndroidX.")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == CODIGO_ELEGIR_FUENTE) {
            alElegirFuente(resultCode, data)
            return
        }
        if (requestCode == CODIGO_GUARDAR_DOCUMENTO || requestCode == CODIGO_ABRIR_DOCUMENTO) {
            alElegirDocumento(requestCode, resultCode, data)
            return
        }
        if (requestCode != CODIGO_ELEGIR_CARPETA) {
            @Suppress("DEPRECATION")
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val resultado = resultadoCarpeta ?: return
        resultadoCarpeta = null

        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            resultado.success(null) // El usuario canceló.
            return
        }
        try {
            // Permiso persistente: sigue valiendo tras reiniciar la app o el dispositivo.
            contentResolver.takePersistableUriPermission(uri, Intent.FLAG_GRANT_READ_URI_PERMISSION)
        } catch (e: SecurityException) {
            resultado.error("sin_permiso", "El sistema no concedió acceso a la carpeta.", null)
            return
        }
        resultado.success(mapOf("uri" to uri.toString(), "nombre" to nombreDeCarpeta(uri)))
    }

    /** Brillo de esta ventana (0–1); null vuelve al brillo del sistema. */
    private fun fijarBrillo(valor: Double?) {
        val atributos = window.attributes
        atributos.screenBrightness = valor?.toFloat()?.coerceIn(0.01f, 1f)
            ?: WindowManager.LayoutParams.BRIGHTNESS_OVERRIDE_NONE
        window.attributes = atributos
    }

    private fun nivelBateria(): Int? {
        // El estado de la batería es un aviso "pegajoso": se lee sin registrar nada.
        val estado = registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
            ?: return null
        val nivel = estado.getIntExtra(BatteryManager.EXTRA_LEVEL, -1)
        val escala = estado.getIntExtra(BatteryManager.EXTRA_SCALE, -1)
        return if (nivel < 0 || escala <= 0) null else nivel * 100 / escala
    }

    /** Envía un texto a otra app: buscar en la web, traducir o compartir. */
    private fun accionTexto(tipo: String?, texto: String?): Boolean {
        if (texto.isNullOrBlank()) return false
        val intent = when (tipo) {
            "buscar" -> Intent(Intent.ACTION_WEB_SEARCH).putExtra(SearchManager.QUERY, texto)
            "traducir" -> {
                val traducir = Intent(Intent.ACTION_PROCESS_TEXT)
                    .setType("text/plain")
                    .putExtra(Intent.EXTRA_PROCESS_TEXT, texto)
                    .putExtra(Intent.EXTRA_PROCESS_TEXT_READONLY, true)
                // Google Translate si está instalado; si no, se deja elegir
                // entre las apps que aceptan texto.
                val conGoogle = Intent(traducir).setPackage("com.google.android.apps.translate")
                if (conGoogle.resolveActivity(packageManager) != null) {
                    conGoogle
                } else {
                    Intent.createChooser(traducir, null)
                }
            }
            "compartir" -> Intent.createChooser(
                Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, texto),
                null,
            )
            else -> return false
        }
        return try {
            startActivity(intent)
            true
        } catch (e: ActivityNotFoundException) {
            false
        }
    }

    /**
     * Hay internet y si es por Wi-Fi o Ethernet (o una red sin límite de
     * datos): el autocompletado de categorías puede limitarse a eso.
     */
    private fun estadoRed(): Map<String, Boolean> {
        val gestor = getSystemService(ConnectivityManager::class.java)
        val capacidades = gestor?.getNetworkCapabilities(gestor.activeNetwork)
            ?: return mapOf("conectada" to false, "wifi" to false)
        val conectada = capacidades.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
        val wifi = capacidades.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) ||
            capacidades.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET) ||
            capacidades.hasCapability(NetworkCapabilities.NET_CAPABILITY_NOT_METERED)
        return mapOf("conectada" to conectada, "wifi" to wifi)
    }

    /**
     * Envía un libro a otra app (correo, mensajería, Drive…) con una URI de
     * FileProvider y permiso de lectura temporal (ver rutas_compartidas.xml).
     */
    private fun compartirArchivo(ruta: String?): Boolean {
        if (ruta.isNullOrBlank()) return false
        val archivo = File(ruta)
        if (!archivo.isFile) return false
        return try {
            val uri = FileProvider.getUriForFile(this, "$packageName.archivos", archivo)
            val tipo = MimeTypeMap.getSingleton()
                .getMimeTypeFromExtension(archivo.extension.lowercase())
                ?: "application/octet-stream"
            val enviar = Intent(Intent.ACTION_SEND)
                .setType(tipo)
                .putExtra(Intent.EXTRA_STREAM, uri)
                .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            startActivity(Intent.createChooser(enviar, null))
            true
        } catch (e: IllegalArgumentException) {
            false // Ruta fuera de las que admite el FileProvider.
        } catch (e: ActivityNotFoundException) {
            false
        }
    }

    private fun elegirFuente(resultado: MethodChannel.Result) {
        if (resultadoFuente != null) {
            resultado.error("ocupado", "Ya hay un selector de archivos abierto.", null)
            return
        }
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("*/*")
        try {
            resultadoFuente = resultado
            @Suppress("DEPRECATION")
            startActivityForResult(intent, CODIGO_ELEGIR_FUENTE)
        } catch (e: ActivityNotFoundException) {
            resultadoFuente = null
            resultado.error("sin_selector", "El dispositivo no tiene selector de archivos.", null)
        }
    }

    /** Copia la fuente elegida a la carpeta privada "fuentes" y devuelve su nombre. */
    private fun alElegirFuente(resultCode: Int, data: Intent?) {
        val resultado = resultadoFuente ?: return
        resultadoFuente = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            resultado.success(null) // El usuario canceló.
            return
        }
        var nombre: String? = null
        try {
            val columnas = arrayOf(OpenableColumns.DISPLAY_NAME)
            contentResolver.query(uri, columnas, null, null, null)?.use { cursor ->
                if (cursor.moveToFirst() && !cursor.isNull(0)) nombre = cursor.getString(0)
            }
        } catch (e: Exception) {
            // Sin nombre visible se usa el final de la URI.
        }
        val archivo = (nombre ?: uri.lastPathSegment ?: "").substringAfterLast('/')
        if (!archivo.endsWith(".ttf", true) && !archivo.endsWith(".otf", true)) {
            resultado.error("formato", "Elige un archivo de fuente .ttf u .otf.", null)
            return
        }
        try {
            val carpeta = File(filesDir, "fuentes").apply { mkdirs() }
            val entrada = contentResolver.openInputStream(uri)
                ?: throw java.io.IOException("No se pudo abrir el archivo")
            entrada.use { origen ->
                File(carpeta, archivo).outputStream().use { destino -> origen.copyTo(destino) }
            }
            resultado.success(archivo)
        } catch (e: Exception) {
            resultado.error("copia", "No se pudo copiar la fuente.", null)
        }
    }

    /**
     * Copia de seguridad: el usuario elige dónde guardar (Descargas, Drive…)
     * con el selector del sistema y se copia ahí el archivo [ruta]. No hace
     * falta ningún permiso de almacenamiento.
     */
    private fun guardarDocumento(ruta: String?, nombre: String?, resultado: MethodChannel.Result) {
        if (ruta == null || !File(ruta).isFile) {
            resultado.error("sin_archivo", "No se encontró el archivo que había que guardar.", null)
            return
        }
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("application/json")
            .putExtra(Intent.EXTRA_TITLE, nombre ?: File(ruta).name)
        lanzarSelectorDocumento(intent, CODIGO_GUARDAR_DOCUMENTO, resultado, ruta)
    }

    /** Elegir un archivo para importar; se copia a la caché y se devuelve su ruta. */
    private fun abrirDocumento(resultado: MethodChannel.Result) {
        // "*/*": según el gestor de archivos, un .json llega como
        // application/json, text/plain u octet-stream.
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("*/*")
        lanzarSelectorDocumento(intent, CODIGO_ABRIR_DOCUMENTO, resultado, null)
    }

    private fun lanzarSelectorDocumento(
        intent: Intent,
        codigo: Int,
        resultado: MethodChannel.Result,
        ruta: String?,
    ) {
        if (resultadoDocumento != null) {
            resultado.error("ocupado", "Ya hay un selector de archivos abierto.", null)
            return
        }
        try {
            resultadoDocumento = resultado
            rutaPorGuardar = ruta
            @Suppress("DEPRECATION")
            startActivityForResult(intent, codigo)
        } catch (e: ActivityNotFoundException) {
            resultadoDocumento = null
            rutaPorGuardar = null
            resultado.error("sin_selector", "El dispositivo no tiene selector de archivos.", null)
        }
    }

    private fun alElegirDocumento(requestCode: Int, resultCode: Int, data: Intent?) {
        val resultado = resultadoDocumento ?: return
        val ruta = rutaPorGuardar
        resultadoDocumento = null
        rutaPorGuardar = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            resultado.success(null) // El usuario canceló.
            return
        }
        // La copia puede tardar con archivos grandes o en la nube: fuera del
        // hilo principal.
        Thread {
            try {
                if (requestCode == CODIGO_GUARDAR_DOCUMENTO) {
                    val salida = contentResolver.openOutputStream(uri, "wt")
                        ?: throw java.io.IOException("No se pudo escribir el documento")
                    salida.use { destino ->
                        File(ruta!!).inputStream().use { origen -> origen.copyTo(destino) }
                    }
                    runOnUiThread { resultado.success(true) }
                } else {
                    val copia = File(cacheDir, "importar_respaldo.json")
                    val entrada = contentResolver.openInputStream(uri)
                        ?: throw java.io.IOException("No se pudo abrir el documento")
                    entrada.use { origen ->
                        copia.outputStream().use { destino -> origen.copyTo(destino) }
                    }
                    runOnUiThread { resultado.success(copia.absolutePath) }
                }
            } catch (e: Exception) {
                runOnUiThread {
                    resultado.error("copia", "No se pudo copiar el archivo.", e.message)
                }
            }
        }.start()
    }

    private fun nombreDeCarpeta(uriArbol: Uri): String {
        val idDocumento = DocumentsContract.getTreeDocumentId(uriArbol)
        try {
            val uriDocumento = DocumentsContract.buildDocumentUriUsingTree(uriArbol, idDocumento)
            val columnas = arrayOf(DocumentsContract.Document.COLUMN_DISPLAY_NAME)
            contentResolver.query(uriDocumento, columnas, null, null, null)?.use { cursor ->
                if (cursor.moveToFirst() && !cursor.isNull(0)) return cursor.getString(0)
            }
        } catch (e: Exception) {
            // Se usa el identificador como nombre de reserva.
        }
        // El id tiene la forma "primary:Libros/Novelas".
        return idDocumento.substringAfterLast(':').substringAfterLast('/').ifEmpty { idDocumento }
    }

    private fun liberarCarpeta(uri: String?) {
        if (uri == null) return
        try {
            contentResolver.releasePersistableUriPermission(
                Uri.parse(uri),
                Intent.FLAG_GRANT_READ_URI_PERMISSION,
            )
        } catch (e: SecurityException) {
            // El permiso ya no existía; no hay nada que liberar.
        }
    }

    private companion object {
        const val CANAL = "milector/plataforma"
        const val CODIGO_ELEGIR_CARPETA = 4101
        const val CODIGO_ELEGIR_FUENTE = 4102
        const val CODIGO_GUARDAR_DOCUMENTO = 4103
        const val CODIGO_ABRIR_DOCUMENTO = 4104
    }
}
