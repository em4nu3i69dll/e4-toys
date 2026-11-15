const q = (id) => document.getElementById(id);
const panel = q('panel');
const hombros = [...q('hombros').querySelectorAll('button')];
const idiomas = {
    es: ['Figuras de hombro', 'Hombro', 'Figuras', 'Izquierdo', 'Derecho', 'Libre', 'Equipar', 'Quitar', 'Cerrar', 'No se pudo aplicar. Probá de nuevo.'],
    en: ['Shoulder collectibles', 'Shoulder', 'Figures', 'Left', 'Right', 'Empty', 'Equip', 'Remove', 'Close', 'Could not apply. Try again.'],
    pt: ['Figuras de ombro', 'Ombro', 'Figuras', 'Esquerdo', 'Direito', 'Vazio', 'Equipar', 'Remover', 'Fechar', 'Não foi possível aplicar. Tente de novo.'],
};
let textos = idiomas.es;
let catalogo = [];
let botones = [];
let puestos = [0, 0];
let lado = 2;
let figura = 1;
let solicitud = 0;
let esperando = 0;
let temporizador;

function elegirLado(nuevoLado) {
    lado = nuevoLado;
    figura = puestos[lado - 1] || figura;
    render();
}

function render() {
    hombros.forEach((boton, i) => {
        boton.setAttribute('aria-pressed', String(i + 1 === lado));
        boton.querySelector('span').textContent = textos[3 + i];
        boton.querySelector('strong').textContent = catalogo[puestos[i] - 1]?.nombre || textos[5];
    });
    botones.forEach((boton, i) => boton.setAttribute('aria-pressed', String(i + 1 === figura)));
    q('equipar').disabled = Boolean(esperando) || !catalogo[figura - 1] || puestos[lado - 1] === figura;
    q('retirar').disabled = Boolean(esperando) || puestos[lado - 1] === 0;
}

function finalizar() {
    clearTimeout(temporizador);
    esperando = 0;
}

function actualizar(seleccion) {
    puestos = [Math.floor(seleccion / 10), seleccion % 10];
    render();
}

function abrir(datos) {
    finalizar();
    textos = idiomas[datos.idioma] || idiomas.en;
    document.documentElement.lang = datos.idioma === 'pt' ? 'pt-BR' : idiomas[datos.idioma] ? datos.idioma : 'en';
    const ids = ['subtitulo', 'titulo-lado', 'titulo-figuras', null, null, null, 'equipar', 'retirar'];
    ids.forEach((id, i) => { if (id) q(id).textContent = textos[i]; });
    q('cerrar').setAttribute('aria-label', textos[8]);
    q('estado').textContent = '';
    catalogo = datos.figuras;
    botones = catalogo.map(({ nombre, modelo }, i) => {
        const boton = document.createElement('button');
        boton.type = 'button';
        boton.className = 'figura';
        const img = document.createElement('img');
        img.src = 'img/' + modelo + '.png';
        img.alt = '';
        const label = document.createElement('span');
        label.textContent = nombre;
        boton.append(img, label);
        boton.addEventListener('click', () => {
            figura = i + 1;
            render();
        });
        return boton;
    });
    q('figuras').replaceChildren(...botones);
    lado = 2;
    figura = datos.seleccion % 10 || Math.floor(datos.seleccion / 10) || 1;
    actualizar(datos.seleccion);
    panel.hidden = false;
    hombros[1].focus({ preventScroll: true });
}

async function nui(ruta, datos = {}) {
    const recurso = GetParentResourceName();
    const respuesta = await fetch('https://' + recurso + '/' + ruta, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(datos),
    });
    if (!respuesta.ok) throw Error(respuesta.status);
    return respuesta.json();
}

function error(ticket) {
    if (esperando !== ticket) return;
    finalizar();
    q('estado').textContent = textos[9];
    render();
}

async function aplicar(id) {
    if (esperando) return;
    const ticket = ++solicitud;
    esperando = ticket;
    q('estado').textContent = '';
    render();
    temporizador = setTimeout(() => error(ticket), 4000);
    try {
        const respuesta = await nui('hombro', { lado, id, ticket });
        if (!respuesta.ok) error(ticket);
    } catch {
        error(ticket);
    }
}

async function cerrar() {
    try {
        await nui('cerrar');
    } catch {
        q('estado').textContent = textos[9];
    }
}

hombros.forEach((boton, i) => boton.addEventListener('click', () => elegirLado(i + 1)));
q('equipar').addEventListener('click', () => aplicar(figura));
q('retirar').addEventListener('click', () => aplicar(0));
q('cerrar').addEventListener('click', cerrar);
document.addEventListener('keydown', (e) => { if (!panel.hidden && e.key === 'Escape') cerrar(); });
window.addEventListener('message', ({ data }) => {
    if (!data) return;
    if (data.tipo === 'abrir') abrir(data);
    if (data.tipo === 'cerrar') {
        finalizar();
        panel.hidden = true;
    }
    if (data.tipo === 'seleccion' && !panel.hidden) {
        if (data.ticket === esperando) {
            finalizar();
            q('estado').textContent = '';
        }
        actualizar(data.seleccion);
    }
});
