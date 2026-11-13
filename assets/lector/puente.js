// Puente entre Flutter y foliate-js.
//
// Flutter llama a las funciones de `window.lector` (abrir, pasar, irA…) y
// esta página le avisa de lo que ocurre con `callHandler`:
//   listo      la página está cargada y se puede abrir un libro
//   ubicacion  cambió la posición de lectura
//   toque      el usuario tocó el centro de la pantalla
//   busqueda   cambió el estado de la búsqueda
//   subrayado  el usuario tocó un subrayado
import '../foliate/view.js'
import { Overlayer } from '../foliate/overlayer.js'

const plataformaLista = window.flutter_inappwebview?.callHandler
    ? Promise.resolve()
    : new Promise(resolver => window.addEventListener(
        'flutterInAppWebViewPlatformReady', resolver, { once: true }))

const avisar = (nombre, datos) =>
    window.flutter_inappwebview.callHandler(nombre, datos)

const esperar = ms => new Promise(resolver => setTimeout(resolver, ms))

let vista = null
let ajustes = {}
let ultimoToqueEnSubrayado = 0
const busqueda = { consulta: '', cfis: [], actual: -1, buscando: false, turno: 0 }

// Subrayados que debe haber en pantalla: CFI -> color CSS.
const subrayados = new Map()

// Hoja de estilo que se inyecta en cada capítulo con los ajustes de lectura.
// Los colores del tema mandan sobre los del libro.
const cssDelLibro = a => `
    @namespace epub "http://www.idpf.org/2007/ops";
    ${(a.fuentes ?? []).map(f => `@font-face {
        font-family: "${a.familia}";
        src: url("${f.url}");
        font-weight: ${f.peso};
        font-style: ${f.estilo};
    }`).join('\n')}
    html {
        color-scheme: ${a.oscuro ? 'dark' : 'light'};
        color: ${a.colorTexto} !important;
        font-size: ${a.tamanoFuente}px !important;
        ${a.familia ? `font-family: "${a.familia}", serif !important;` : ''}
    }
    body, body * {
        color: inherit !important;
        background-color: transparent !important;
    }
    ${a.familia ? `body *:not(pre):not(code):not(tt):not(kbd) {
        font-family: inherit !important;
    }` : ''}
    a:link, a:link * { color: ${a.oscuro ? '#9ecbff' : '#0b57d0'} !important; }
    p, li, blockquote, dd {
        line-height: ${a.interlineado} !important;
        text-align: ${a.justificar ? 'justify' : 'start'} !important;
    }
    p {
        text-indent: ${a.sangria}em !important;
        margin-block: ${a.espaciado}em !important;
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

// `fraccionCapitulo` es el avance dentro del capítulo que se está leyendo.
const alReubicar = (lugar, fraccionCapitulo) => {
    if (!lugar) return
    // Los libros de maquetación fija no dan "ubicaciones": se usa el porcentaje.
    const fraccion = lugar.fraction ?? 0
    avisar('ubicacion', {
        cfi: lugar.cfi ?? '',
        fraccion,
        actual: lugar.location?.current ?? Math.round(fraccion * 100),
        total: lugar.location?.total ?? 100,
        capitulo: lugar.tocItem?.label?.trim() ?? null,
        fraccionCapitulo: fraccionCapitulo ?? null,
        // Minutos que faltan para acabar el capítulo, según foliate-js.
        minutosCapitulo: lugar.time?.section ?? null,
    })
}

// Toques: bordes para pasar página, centro para los menús.
// `x` es la coordenada horizontal dentro de la ventana.
const alTocar = x => {
    const fraccion = x / window.innerWidth
    const sentido = vista.book.dir === 'rtl' ? -1 : 1
    if (fraccion < 0.25) window.lector.pasar(-sentido)
    else if (fraccion > 0.75) window.lector.pasar(sentido)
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
        const x = (marco?.getBoundingClientRect().left ?? 0) + evento.clientX
        // Si el toque cayó en un subrayado, foliate-js lo avisa en este mismo
        // instante: se espera un momento para no pasar página además.
        setTimeout(() => {
            if (performance.now() - ultimoToqueEnSubrayado > 80) alTocar(x)
        }, 0)
    })
}

const avisarBusqueda = () => avisar('busqueda', {
    consulta: busqueda.consulta,
    total: busqueda.cfis.length,
    actual: busqueda.actual,
    buscando: busqueda.buscando,
})

const contenidos = () => vista?.renderer.getContents?.() ?? []

window.lector = {
    async abrir({ url, nombre, posicion, modo, ajustes: ajustesIniciales }) {
        // Cuánto tarda cada paso, para el registro de rendimiento.
        const inicio = performance.now()
        const respuesta = await fetch(url)
        if (!respuesta.ok) throw new Error('No se pudo leer el archivo del libro')
        // foliate-js decide el formato por el contenido y por el nombre.
        const archivo = new File([await respuesta.blob()], nombre)
        const leido = performance.now()

        vista = document.createElement('foliate-view')
        document.body.append(vista)
        await vista.open(archivo)
        const analizado = performance.now()

        // `vista` ya escucha este evento y actualiza `lastLocation` antes de
        // que llegue aquí.
        vista.renderer.addEventListener('relocate', evento =>
            alReubicar(vista.lastLocation, evento.detail.fraction))
        vista.addEventListener('load', alCargarCapitulo)
        // Toques fuera del texto (márgenes, o debajo de un capítulo corto).
        vista.addEventListener('click', evento => alTocar(evento.clientX))
        // Los enlaces a internet no se abren: la app no tiene red.
        vista.addEventListener('external-link', evento => evento.preventDefault())

        // Subrayados: cómo se dibujan, y volver a ponerlos cuando se carga
        // el capítulo que los contiene.
        vista.addEventListener('draw-annotation', ({ detail }) =>
            detail.draw(Overlayer.highlight,
                { color: subrayados.get(detail.annotation.value) ?? '#ffeb3b' }))
        vista.addEventListener('create-overlay', () => {
            for (const cfi of subrayados.keys()) vista.addAnnotation({ value: cfi })
        })
        vista.addEventListener('show-annotation', ({ detail }) => {
            ultimoToqueEnSubrayado = performance.now()
            avisar('subrayado', detail.value)
        })

        this.cambiarModo(modo)
        this.aplicarAjustes(ajustesIniciales ?? {})
        await vista.init({ lastLocation: posicion || null })

        return {
            indice: aplanarIndice(vista.book.toc, 0),
            maquetacionFija: vista.isFixedLayout === true,
            tiempos: {
                lectura: Math.round(leido - inicio),
                analisis: Math.round(analizado - leido),
                dibujo: Math.round(performance.now() - analizado),
            },
        }
    },

    async pasar(delta) {
        if (!vista) return
        const mover = () => delta > 0 ? vista.next() : vista.prev()
        if (ajustes.animacion !== 'fundido') return mover()
        // Fundido: la página se desvanece, cambia y vuelve a aparecer.
        vista.style.transition = 'opacity 110ms ease'
        vista.style.opacity = '0'
        await esperar(110)
        await mover()
        vista.style.opacity = '1'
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

    aplicarAjustes(nuevos) {
        ajustes = nuevos
        document.body.style.background = ajustes.colorFondo ?? 'transparent'
        const renderer = vista?.renderer
        if (!renderer) return
        // foliate-js reparte `gap` a partes iguales entre los dos lados.
        renderer.setAttribute('gap', `${Math.max(2, (ajustes.margen ?? 5) * 2)}%`)
        if (ajustes.animacion === 'deslizar') renderer.setAttribute('animated', '')
        else renderer.removeAttribute('animated')
        renderer.setStyles?.(cssDelLibro(ajustes))
    },

    // Texto seleccionado ahora mismo y su posición, o null.
    seleccionActual() {
        for (const { doc, index } of contenidos()) {
            const seleccion = doc.getSelection()
            if (seleccion && !seleccion.isCollapsed && seleccion.rangeCount) {
                return {
                    cfi: vista.getCFI(index, seleccion.getRangeAt(0)),
                    texto: seleccion.toString(),
                }
            }
        }
        return null
    },

    limpiarSeleccion() {
        for (const { doc } of contenidos()) doc.getSelection()?.removeAllRanges()
    },

    // Deja en pantalla exactamente los subrayados de `lista`
    // (`[{ cfi, color }]`).
    sincronizarSubrayados(lista) {
        if (!vista) return
        const deseados = new Map(lista.map(s => [s.cfi, s.color]))
        for (const [cfi, color] of [...subrayados]) {
            if (deseados.get(cfi) !== color) {
                vista.deleteAnnotation({ value: cfi })
                subrayados.delete(cfi)
            }
        }
        for (const [cfi, color] of deseados) {
            if (!subrayados.has(cfi)) {
                subrayados.set(cfi, color)
                vista.addAnnotation({ value: cfi })
            }
        }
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
