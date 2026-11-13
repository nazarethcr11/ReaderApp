package com.example.book_reader

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.DocumentsContract
import android.provider.OpenableColumns
import android.view.KeyEvent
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
    }
}
