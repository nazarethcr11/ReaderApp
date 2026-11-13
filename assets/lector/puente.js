// Puente entre Flutter y foliate-js.
//
// Flutter llama a las funciones de `window.lector` (abrir, pasar, irA…) y
// esta página le avisa de lo que ocurre con `callHandler`:
//   listo      la página está cargada y se puede abrir un libro
//   ubicacion  cambió la posición de lectura
//   toque      el usuario tocó el centro de la pantalla
//   busqueda   cambió el estado de la búsqueda
import '../foliate/view.js'

const plataformaLista = window.flutter_inappwebview?.callHandler
    ? Promise.resolve()
    : new Promise(resolver => window.addEventListener(
        'flutterInAppWebViewPlatformReady', resolver, { once: true }))

const avisar = (nombre, datos) =>
    window.flutter_inappwebview.callHandler(nombre, datos)

let vista = null
let estilo = {}
const busqueda = { consulta: '', cfis: [], actual: -1, buscando: false, turno: 0 }

// Hoja de estilo que se inyecta en cada capítulo. Hoy solo fija los colores
// del tema; el resto de campos son los puntos de enganche de la futura
// personalización tipográfica y no hacen nada mientras lleguen vacíos.
const cssDelLibro = e => `
    @namespace epub "http://www.idpf.org/2007/ops";
    html {
        color-scheme: ${e.oscuro ? 'dark' : 'light'};
        ${e.colorTexto ? `color: ${e.colorTexto} !important;` : ''}
        ${e.tamanoFuente ? `font-size: ${e.tamanoFuente}px !important;` : ''}
        ${e.familia ? `font-family: ${e.familia} !important;` : ''}
    }
    ${e.oscuro ? `
    /* En tema oscuro mandan los colores de la app sobre los del libro. */
    body, body * {
        color: inherit !important;
        background-color: transparent !important;
    }
    a:link { color: lightblue !important; }
    ` : ''}
    p, li, blockquote, dd {
        ${e.interlineado ? `line-height: ${e.interlineado} !important;` : ''}
        ${e.justificar == null ? ''
            : `text-align: ${e.justificar ? 'justify' : 'start'} !important;`}
    }
    pre { white-space: pre-wrap !important; }
`

const aplanarIndice = (entradas, nivel, salida = []) => {
    for (const entrada of entradas ?? []) {
        salida.push({
            titulo: (entrada.label ?? '').trim(),
            nivel,
            destino: entrada.href ?? null,
        })
        aplanarIndice(entrada.subitems, nivel + 1, salida)
    }
    return salida
}

const alReubicar = ({ detail }) => {
    // Los libros de maquetación fija no dan "ubicaciones": se usa el porcentaje.
    const fraccion = detail.fraction ?? 0
    avisar('ubicacion', {
        cfi: detail.cfi ?? '',
        fraccion,
        actual: detail.location?.current ?? Math.round(fraccion * 100),
        total: detail.location?.total ?? 100,
        capitulo: detail.tocItem?.label ?? null,
    })
}

// Toques: bordes para pasar página, centro para los menús.
// `x` es la coordenada horizontal dentro de la ventana.
const alTocar = x => {
    const fraccion = x / window.innerWidth
    if (fraccion < 0.25) vista.goLeft()
    else if (fraccion > 0.75) vista.goRight()
    else avisar('toque', 'centro')
}

// Toques dentro del texto. Cada capítulo es un documento aparte (un iframe)
// y sus eventos no llegan a esta página, así que se escuchan en él.
const alCargarCapitulo = ({ detail: { doc } }) => {
    doc.addEventListener('click', evento => {
        if (evento.target.closest?.('a[href]')) return
        if (doc.getSelection()?.toString()) return
        // El iframe es más ancho que la pantalla; se pasa la coordenada del
        // toque a la de la ventana.
        const marco = doc.defaultView.frameElement
        alTocar((marco?.getBoundingClientRect().left ?? 0) + evento.clientX)
    })
}

const avisarBusqueda = () => avisar('busqueda', {
    consulta: busqueda.consulta,
    total: busqueda.cfis.length,
    actual: busqueda.actual,
    buscando: busqueda.buscando,
})

window.lector = {
    async abrir({ url, nombre, posicion, modo, estilo: estiloInicial }) {
        const respuesta = await fetch(url)
        if (!respuesta.ok) throw new Error('No se pudo leer el archivo del libro')
        // foliate-js decide el formato por el contenido y por el nombre.
        const archivo = new File([await respuesta.blob()], nombre)

        vista = document.createElement('foliate-view')
        document.body.append(vista)
        await vista.open(archivo)

        vista.addEventListener('relocate', alReubicar)
        vista.addEventListener('load', alCargarCapitulo)
        // Toques fuera del texto (márgenes, o debajo de un capítulo corto).
        vista.addEventListener('click', evento => alTocar(evento.clientX))
        // Los enlaces a internet no se abren: la app no tiene red.
        vista.addEventListener('external-link', evento => evento.preventDefault())

        vista.renderer.setAttribute('animated', '')
        this.cambiarModo(modo)
        this.aplicarEstilo(estiloInicial ?? {})
        await vista.init({ lastLocation: posicion || null })

        return {
            indice: aplanarIndice(vista.book.toc, 0),
            maquetacionFija: vista.isFixedLayout === true,
        }
    },

    pasar(delta) {
        return delta > 0 ? vista?.next() : vista?.prev()
    },

    // `destino` es un CFI guardado o el href de una entrada del índice.
    irA(destino) {
        return vista?.goTo(destino)
    },

    irAFraccion(fraccion) {
        return vista?.goToFraction(Math.min(1, Math.max(0, fraccion)))
    },

    cambiarModo(modo) {
        vista?.renderer.setAttribute(
            'flow', modo === 'desplazamiento' ? 'scrolled' : 'paginated')
    },

    aplicarEstilo(nuevo) {
        estilo = { ...estilo, ...nuevo }
        document.body.style.background = estilo.colorFondo ?? 'transparent'
        vista?.renderer.setStyles?.(cssDelLibro(estilo))
    },

    async buscar(consulta) {
        const turno = ++busqueda.turno
        vista.clearSearch()
        Object.assign(busqueda,
            { consulta, cfis: [], actual: -1, buscando: Boolean(consulta) })
        avisarBusqueda()
        if (!consulta) return

        for await (const resultado of vista.search({ query: consulta })) {
            // Si llegó otra búsqueda, esta se abandona.
            if (turno !== busqueda.turno) return
            if (resultado === 'done') break
            if (!resultado.subitems) continue
            const esLaPrimera = busqueda.cfis.length === 0
            busqueda.cfis.push(...resultado.subitems.map(item => item.cfi))
            if (esLaPrimera) {
                busqueda.actual = 0
                vista.goTo(busqueda.cfis[0])
            }
            avisarBusqueda()
        }
        busqueda.buscando = false
        avisarBusqueda()
    },

    async moverBusqueda(delta) {
        const total = busqueda.cfis.length
        if (!total) return
        busqueda.actual = (busqueda.actual + delta + total) % total
        await vista.goTo(busqueda.cfis[busqueda.actual])
        avisarBusqueda()
    },
}

plataformaLista.then(() => avisar('listo', null))
