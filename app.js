{ // as long as a page holds this line, the server stays
  const hold = () => { new WebSocket(`ws://${location.host}/here`).onclose = () => setTimeout(hold, 1000) }
  hold()
}

const $ = id => document.getElementById(id)
const WIDTH = 1800, HEIGHT = 1008
const YEARS = ['1650', '1809', '1850', '1889', '1955', '2002', '2020', 'Today']
const picture = $('picture'), pen = picture.getContext('2d', { alpha: false })
let socket, waits = 0, asked = 0, soon = null, state = null, again = 0, wish = { hello: true }, held = false, story = [], parts = []
const arrived = []

// ---- the line to the server
function ask() {
  while (asked < 2 && socket?.readyState === WebSocket.OPEN) {
    asked++
    const p = state?.mode === 'film' && state.playing && !narrator.paused && speaks === state.chapter && part(speaks)
    if (p) wish.heard = p.from + 0.6 + narrator.currentTime
    socket.send(JSON.stringify(wish)); wish = {} }
}
function connect() {
  socket = new WebSocket(`ws://${location.host}/city`)
  socket.binaryType = 'arraybuffer'
  socket.onopen = () => { asked = 0; arrived.length = 0; wish.hello = true; ask() }
  socket.onmessage = e => {
    if (typeof e.data !== 'string') { arrived.push({ bytes: e.data, state: soon }); return }
    const news = JSON.parse(e.data)
    if (news.film) chapters(news.film)
    if (news.ready) soon = news.state
    else { $('loading').textContent = news.doing; asked--; wish.hello = true; clearTimeout(again); again = setTimeout(ask, 400) }
  }
  socket.onclose = () => {
    $('loading').hidden = false
    $('loading').textContent = 'The server is gone, calling again'
    setTimeout(connect, Math.min(5000, 500 * 2 ** waits++))
  }
}

let wide = 0, high = 0, scale = 1
const across = u => (wide - WIDTH * scale) / 2 + u * WIDTH * scale, down = v => (high - HEIGHT * scale) / 2 + v * HEIGHT * scale
const inside = e => [(e.clientX - across(0)) / (WIDTH * scale), (e.clientY - down(0)) / (HEIGHT * scale)]
/** The view jumps: the picture from before fades away softly. */
function blend() {
  const old = $('before')
  old.classList.remove('gone')
  old.getContext('2d').drawImage(picture, 0, 0, WIDTH, HEIGHT)
  old.style.opacity = 1
  old.offsetWidth // the browser has to see it before it fades
  old.classList.add('gone')
  old.style.opacity = 0
}
function tick() {
  requestAnimationFrame(tick)
  const { clientWidth, clientHeight } = document.documentElement
  if (wide !== clientWidth || high !== clientHeight) {
    wide = clientWidth; high = clientHeight
    scale = Math.max(wide / WIDTH, high / HEIGHT)
    picture.style.width = $('before').style.width = WIDTH * scale + 'px'
    picture.style.height = $('before').style.height = HEIGHT * scale + 'px'
  }
  const next = arrived.shift()
  if (!next) return
  asked--; waits = 0
  if (state && next.state.cuts !== state.cuts) blend()
  ask()
  const size = next.state.wide, tall = next.bytes.byteLength / 4 / size // while the camera moves, Java makes them smaller to be in time
  if (picture.width !== size) { picture.width = size; picture.height = tall }
  pen.putImageData(new ImageData(new Uint8ClampedArray(next.bytes), size, tall), 0, 0)
  $('loading').hidden = true
  state = next.state
  tell()
}

// ---- the story
const told = fetch('story.json').then(r => r.json()).then(all => { story = all })
async function chapters(film) {
  await told
  parts = film.map(f => ({ ...f, ...story.find(s => s.id === f.id) }))
  for (const p of parts) { // each sentence has its part of the time
    const all = p.text.split(/(?<=[.!?]) (?=[A-Z])/), long = p.text.length
    let at = 0
    p.lines = all.map(text => { const line = { text, at: at / long * p.seconds }; at += text.length + 1; return line })
  }
  const last = parts.filter(p => !p.extra).at(-1), all = last.from + last.takes
  $('at').max = all
  $('ticks').replaceChildren(...parts.filter(p => !p.extra).map(p => {
    const b = Object.assign(document.createElement('button'), { title: p.name, ariaLabel: `Film: ${p.name}` })
    b.style.left = p.from / all * 100 + '%'
    b.onclick = () => { begun(); narrator.pause(); speaks = null; wish = { ...wish, go: 'film', at: p.from + 0.05, play: true } }
    return b
  }))
  if ($('stories').length === 1) $('stories').append(...parts.filter(p => p.pin || p.extra).map(p => new Option(p.name, p.id)))
}
const part = id => parts.find(p => p.id === id)

// ---- what the page says
const set = (id, text) => { if ($(id).textContent !== text) $(id).textContent = text }
const show = (id, is) => { if ($(id).hidden === is) $(id).hidden = !is }
const press = (id, is) => { const v = String(!!is); if ($(id).ariaPressed !== v) $(id).ariaPressed = v }
const EXPLORE = [ // until this time: what one sees, and what is real
  [0.7, 'The town about 1650, from the oldest map we could use. How high the houses were is a guess.', ['mapped', 'known', 'guess']],
  [1.5, 'The plan of 1809. Heights are a guess.', ['mapped', 'known', 'guess']],
  [2.5, 'The plan of 1848 to 1850. Where the houses stood is mapped, their heights are a guess.', ['mapped', 'known', 'guess']],
  [3.8, 'The plan of 1888 and 1889. Walls that still stood in 2002 have their measured height, the others are a guess.', ['mapped', 'known', 'measured', 'guess']],
  [4.7, 'The plan of about 1955. Most of its sheets were drawn between 1951 and 1955.', ['mapped', 'known', 'measured', 'guess']],
  [5.02, 'The city as a laser measured it on 7 February 2002.', ['measured', 'known']],
  [6.02, 'Measured in 2002 and in 2020. When exactly a house came or went in between is often a guess.', ['measured', 'known', 'guess']],
  [9, 'The city of today: measured in 2020, and newer buildings from the map.', ['measured', 'mapped', 'known', 'guess']]]
const yearText = (time, year) => time < 0.7 ? 'About 1650' : time > 3.99 && time < 4.01 ? 'About 1955' : time > 6.98 ? 'Today' : String(year)
function tell() {
  const film = state.mode === 'film', street = state.mode === 'street', p = part(state.chapter)
  let caption, real
  if (film) {
    const t = state.at - (p?.from ?? 0) - 0.6
    caption = p?.lines.findLast(l => t >= l.at - 0.05)?.text ?? p?.lines[0].text ?? ''
    real = p?.real ?? []
  } else [, caption, real] = EXPLORE.find(e => state.time < e[0])
  set('caption', caption)
  for (const id of ['mapped', 'painted', 'measured', 'known', 'guess', 'drawn']) $(id).classList.toggle('on', id === 'drawn' ? state.built > 0.3 : real.includes(id))
  set('year', yearText(state.time, state.year))
  set('street', state.street ? state.time > 5 ? state.street : `Today: ${state.street}` : '')
  document.body.classList.toggle('paper', state.time < 4.85 && state.built < 0.5 && state.night < 0.4)
  document.body.dataset.mode = state.mode
  show('film', film); show('times', !film)
  if (!held) { if (film) $('at').value = state.at; else if (Math.abs(+$('time').value - state.time) > 0.005 && !sliding) $('time').value = state.time }
  set('play', film ? state.playing ? 'Pause' : state.at > 0.5 && state.at < state.of - 0.5 ? 'Go on' : 'Watch the film' : 'Back to the film')
  press('drive', street); press('fly', state.mode === 'air'); press('names', state.names); press('night', state.night > 0.5)
  const two = state.window > 0
  show('then', two); show('handle', two && state.window === 1 && !film); show('other', two && !film)
  if (two) {
    set('then', yearText(state.other, state.otherYear))
    const x = state.window === 1 ? Math.min(wide - 150, across(state.point[0]) + 18) : across(state.point[0]), y = state.window === 1 ? 96 : Math.max(20, down(state.point[1]) - 0.36 * HEIGHT * scale - 46)
    $('then').style.transform = `translate(${x}px, ${y}px)${state.window === 2 ? ' translateX(-50%)' : ''}`
    $('handle').style.transform = `translate(${across(state.point[0]) - 22}px, ${high / 2 - 22}px)`
  }
  if (!film && +$('window').value !== state.window) $('window').value = state.window
  set('hint', street ? 'W A S D or arrow keys to drive, Shift is faster, drag to look around' : film ? '' : 'Drag to turn, scroll to come closer, Shift and drag to move')
  show('wheel', street && matchMedia('(pointer: coarse)').matches)
  show('real', street)
  photo(street)
  names(); stops(); pane(); narrate(); mix(); little()
  speed()
}

let shownAt = [], lately = 0
/** What the graphics card does, twice a second. */
function speed() {
  const now = performance.now()
  shownAt.push(now)
  if (now - lately < 500) return
  lately = now
  $('pane').style.maxHeight = `${Math.max(160, document.querySelector('footer').getBoundingClientRect().top - $('pane').offsetTop - 14)}px`
  shownAt = shownAt.filter(t => now - t < 2000)
  const [name, backend] = state.gpu.split(', ')
  set('gpu', `Live from Java, on ${name}`)
  set('backend', { METAL: 'Metal', OPENCL: 'OpenCL', PTX: 'CUDA', WEBGPU: 'WebGPU' }[backend] ?? backend ?? '')
  set('speed', shownAt.length > 4 && now - shownAt[0] > 900 ? `${Math.round((shownAt.length - 1) / (now - shownAt[0]) * 1000)} pictures a second` : '')
}

function place(node, l) { node.style.transform = `translate(${across(l.u)}px, ${down(l.v)}px)` }
/** Keeps one node for each label. */
function keep(box, labels, key, make) {
  const now = new Set(labels.map(key))
  for (const l of labels) {
    let node = [...box.children].find(n => n.dataset.key === key(l))
    if (!node) { node = make(l); node.dataset.key = key(l); box.append(node) }
    place(node, l)
  }
  for (const node of [...box.children]) if (!now.has(node.dataset.key)) node.remove()
}
const names = () => keep($('labels'), state.labels, l => l.name + l.year, l => {
  const node = document.createElement('p')
  node.append(l.name, Object.assign(document.createElement('b'), { textContent: l.year < 1700 ? 'before 1650' : l.year }))
  return node
})
const stops = () => {
  keep($('stops'), state.stops, l => l.id, l => {
    const node = document.createElement('button')
    node.append(Object.assign(document.createElement('span'), { textContent: l.name }))
    node.onclick = () => { wish.go = l.id }
    return node
  })
  for (const n of $('stops').children) n.classList.toggle('on', n.dataset.key === state.chapter)
}
let read = null, off = null, about = { places: {}, passing: [], walls: [] }
fetch('about.json').then(r => r.ok ? r.json() : about).then(all => { about = all }).catch(() => {})
const el = (tag, text, more) => Object.assign(document.createElement(tag), text ? { textContent: text } : {}, more)
const link = (text, href) => el('a', text, { href, target: '_blank', rel: 'noopener' })
const wiki = p => p.link ? [['More on Wikipedia', `https://en.wikipedia.org/wiki/${encodeURIComponent(p.link)}`]] : []
/** How far a point is from an outline in meters, and the nearest point there. */
function reach(outline, x, y) {
  let best = { far: Infinity }
  outline.forEach(([ax, ay], i) => {
    const [bx, by] = outline[(i + 1) % outline.length], dx = bx - ax, dy = by - ay
    const f = Math.max(0, Math.min(1, ((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy || 1))), px = ax + f * dx, py = ay + f * dy
    const far = Math.hypot(px - x, py - y)
    if (far < best.far) best = { far, x: px, y: py }
  })
  return best
}
/** The building that the visitor drives past, if we can tell something about it and it stands already. */
function beside() {
  let best = null, least = 45
  for (const p of about.passing) {
    if (p.year ? state.year < p.year : state.time < 4.95) continue
    const near = reach(p.outline, state.x, state.y)
    if (near.far > 60) continue
    const off = turned(Math.atan2(near.x - state.x, near.y - state.y) * 180 / Math.PI, state.yaw)
    const cost = near.far + (off > 100 ? 25 : off * 0.12) - (p.id === read ? 14 : 0) // the same one stays a little longer
    if (cost < least) { least = cost; best = p }
  }
  return best
}
/** The pane to the left tells more about the place of the story, or about the building beside the street. */
function pane() {
  const film = state.mode === 'film', p = part(state.chapter), more = p && about.places[p.id]
  const what = p && (more || !film) ? { id: p.id + film, name: p.name, story: film ? '' : p.text, ...more, links: [...wiki(p), ...more?.links ?? []] } : state.mode === 'street' ? beside() : null
  if (off && off !== what?.id) off = null
  $('pane').hidden = !what || off === what.id || $('info').ariaPressed !== 'true' || !$('start').hidden
  if ((what?.id ?? null) === read) return
  read = what?.id ?? null
  if (!what) return
  $('pane').scrollTop = 0
  $('pane').querySelector('h2').textContent = what.name
  for (const [id, text] of [['when', what.when], ['story', what.story], ['extra', what.text]]) { $(id).textContent = text ?? ''; $(id).hidden = !text }
  $('pane').querySelector('dl').replaceChildren(...(what.facts ?? []).flatMap(([k, v]) => [el('dt', k), el('dd', v)]))
  const pictures = (what.photos ?? []).map(f => {
    const box = el('figure'), a = link('', f.page), words = el('figcaption', `${f.title}. By ${f.by}, `)
    a.append(el('img', '', { src: `about/${f.file}`, width: f.wide, height: f.high, alt: f.title, onerror: () => box.remove() }))
    words.append(f.terms ? link(f.license, f.terms) : f.license)
    box.append(a, words)
    return box
  })
  $('first').replaceChildren(...pictures.slice(0, 1))
  $('pictures').replaceChildren(...pictures.slice(1))
  $('links').replaceChildren(...what.links.map(([text, href]) => { const row = el('li'); row.append(link(text, href)); return row }))
}

// ---- credits: made from the same lists that the page uses, so none can be forgotten
async function credits() {
  const { sections } = await fetch('credits.json').then(r => r.json())
  const table = rows => {
    const t = el('table')
    for (const [name, href, by, license, terms] of rows) {
      const tr = el('tr'), cells = [el('th', '', { scope: 'row' }), el('td', by), el('td')]
      cells[0].append(href ? link(name, href) : name); cells[2].append(terms ? link(license, terms) : license)
      tr.append(...cells); t.append(tr)
    }
    return t
  }
  const seen = new Map()
  for (const p of [...Object.values(about.places), ...about.passing]) for (const f of p.photos) seen.set(f.file, f)
  const row = f => [f.title, f.page, f.by, f.license, f.terms]
  $('credits').querySelector('div').replaceChildren(
    ...sections.flatMap(s => [el('h3', s.title), table(s.rows)]),
    el('h3', `Photos behind the ${about.walls.length} rebuilt walls`), el('p', 'An image network changed them. Walls made from CC BY-SA photos have the same license as their photo.'), table(about.walls.map(row)),
    el('h3', `Pictures in the pane (${seen.size})`), el('p', 'Made smaller.'), table([...seen.values()].map(row)),
    el('h3', `Street photos (${photos.length})`), table(photos.map(p => [`${p.title}, ${p.year}`, p.page, p.by, p.license, p.terms])))
  $('more').close()
  if (!$('credits').open) $('credits').showModal()
  $('credits').scrollTop = 0
}

// ---- the narrator. Her lines were recorded before, and browsers let her speak after a first click
const narrator = new Audio()
let speaks = null, before = 0
const loud = () => $('voice').ariaPressed === 'true'
function say(id, from) {
  speaks = id
  narrator.src = `voice/${id}.sound`
  narrator.currentTime = from
  narrator.play().catch(() => {}) // not before a click
}
const talks = () => !narrator.paused && !narrator.ended
function narrate() {
  const p = part(state.chapter), film = state.mode === 'film'
  if (!loud() || film && !state.playing) {
    if (!narrator.paused) narrator.pause()
    if (!film) speaks = null
    return
  }
  if (!film) { // a story goes on while the visitor drives away
    if (p && speaks !== p.id) say(p.id, 0)
    return
  }
  const t = state.at - p.from - 0.6, jumped = Math.abs(state.at - before) > 2.5
  before = state.at
  if (t < 0 || t > p.seconds - 0.1) return
  if (speaks !== p.id) {
    if (talks() && t < 2 && narrator.duration - narrator.currentTime < 3) return // she finishes her sentence
    say(p.id, t < 1 ? 0 : t)
  } else if (narrator.readyState > 1) {
    if (Math.abs(narrator.currentTime - t) > (jumped ? 0.8 : 6)) narrator.currentTime = t // the film follows her, not she the film
    if (narrator.paused && !narrator.ended) narrator.play().catch(() => {})
  }
}

// ---- the music. Each instrument is a file of its own, all play together, and the year decides which ones are heard
const LOOP = 102.4, EXTRA = 0.5 // seconds: how long the piece is, and what each file has more on both sides
const MIX = { //  1650 1809 1850 1889 1955 2002 2020 today
  strings: [0.8, 0.7, 0.5, 0.7, 0.9, 0.8, 0.8, 0.8],
  cellos: [0.6, 0.6, 1.0, 0.8, 0.8, 0.6, 0.5, 0.5],
  harp: [1.0, 0.9, 0.2, 0.0, 0.0, 0.0, 0.2, 0.3],
  piano: [0.0, 0.4, 0.8, 1.0, 1.0, 0.7, 0.5, 0.5],
  mill: [0.0, 0.4, 1.0, 0.8, 0.3, 0.0, 0.0, 0.0],
  glass: [0.0, 0.0, 0.0, 0.0, 0.0, 0.7, 1.0, 1.0],
}
const QUIET = { strings: 0.6, cellos: 1, harp: 0, piano: 0.3, mill: 0, glass: 0 }
const SAD = ['peterloo', 'blitz', 'ruins', 'bomb']
const tones = {}
let air = null, sounds = null
const musical = () => $('music').ariaPressed === 'true'
async function tune() { // after the first click: before that, browsers let nothing sound
  if (air || !musical()) return
  air = new AudioContext({ sampleRate: 32000 })
  sounds = new GainNode(air, { gain: 0 })
  sounds.connect(air.destination)
  try {
    const all = await Promise.all(Object.keys(MIX).map(async name => {
      const file = await fetch(`music/${name}.sound`)
      if (!file.ok) throw new Error(`No music: ${file.status}`)
      return [name, await air.decodeAudioData(await file.arrayBuffer())]
    }))
    const start = air.currentTime + 0.1
    for (const [name, buffer] of all) {
      const source = new AudioBufferSourceNode(air, { buffer, loop: true, loopStart: EXTRA, loopEnd: EXTRA + LOOP })
      tones[name] = new GainNode(air, { gain: 0 })
      source.connect(tones[name]).connect(sounds)
      source.start(start, EXTRA)
    }
  } catch (problem) { console.warn(problem) } // the city also works without
}
function fade(node, to, seconds) {
  if (node.to === to) return
  node.to = to
  node.gain.setTargetAtTime(to, air.currentTime, seconds / 3)
}
function mix() {
  if (!air) return
  const on = musical() && !document.hidden && (state.mode !== 'film' || state.playing)
  fade(sounds, on ? (talks() ? 0.09 : 0.24) : 0, on ? (talks() ? 0.6 : 2.5) : 0.6) // the narrator is always louder
  const sad = state.mode === 'film' && SAD.includes(state.chapter)
  const i = Math.min(6, Math.floor(state.time)), f = state.time - i
  for (const name in tones) fade(tones[name], sad ? QUIET[name] : Math.round(20 * (MIX[name][i] * (1 - f) + MIX[name][i + 1] * f)) / 20, 4)
}
document.addEventListener('visibilitychange', () => { if (state) mix() })

// ---- photos of the real streets
let photos = [], shown = null, open = null
fetch('photos/photos.json').then(r => r.ok ? r.json() : []).then(all => { photos = all }).catch(() => {})
const turned = (a, b) => Math.abs(((a - b) % 360 + 540) % 360 - 180)
const credit = (p, box) => {
  const link = (href, textContent) => Object.assign(document.createElement('a'), { href, textContent, target: '_blank', rel: 'noopener' })
  box.replaceChildren(`${p.title}, ${p.year}. Photo: `, link(p.page, p.by), ', ', link(p.terms, p.license), '. Its place and direction come from the photographer\'s phone or notes, so it does not fit exactly.')
}
function photo(street) {
  if (open) {
    if (street && Math.hypot(state.x - open.at[0], state.y - open.at[1]) < 1.5 && turned(state.yaw, open.at[2]) < 3) return
    if (open.since > performance.now() - 1500) { open.at = [state.x, state.y, state.yaw]; return }
    shut()
  }
  let best = null, least = 45
  if (street) for (const p of photos) {
    const far = Math.hypot(p.x - state.x, p.y - state.y), off = turned(p.yaw, state.yaw)
    const cost = far + off * 0.4 - (p === shown ? 6 : 0) // the same one stays a little longer
    if (off < 50 && cost < least) { least = cost; best = p }
  }
  show('photo', best)
  if (best === shown || !best) { shown = best; return }
  shown = best
  $('photo').querySelector('img').src = `photos/${best.file}`
  $('photo').querySelector('span').textContent = `The real street in ${best.year}. Click to stand in it. Photo: ${best.by}, ${best.license}`
}
$('photo').onclick = () => { // stand where the photographer stood
  open = { since: performance.now(), at: [0, 0, 0] }
  wish.place = [shown.x, shown.y]; wish.yaw = shown.yaw
  const box = $('then-there')
  box.querySelector('img').src = `photos/${shown.file}`
  // as wide as its lens saw, so that it lies on our drawing
  box.style.setProperty('--wide', 1800 * Math.tan((shown.wide || 55) * Math.PI / 360) / 1600)
  box.querySelector('input').value = 1; box.querySelector('img').style.opacity = 1
  credit(shown, box.querySelector('p'))
  box.hidden = false
  document.body.classList.add('photo')
  $('photo').blur()
}
const shut = () => { open = null; $('then-there').hidden = true; document.body.classList.remove('photo') }
$('then-there').querySelector('button').onclick = shut
$('then-there').querySelector('input').oninput = e => { $('then-there').querySelector('img').style.opacity = e.target.value }

// ---- the small map
const map = Object.assign(new Image(), { src: 'little.jpg' }), ink = $('little').getContext('2d')
function little() {
  if (!map.complete) return
  const { x, y, yaw } = state, half = state.mode === 'street' ? 220 : 600, c = $('little').width
  const s = c / (2 * half), left = Math.max(-1500, Math.min(1500 - 2 * half, x - half)), top = Math.max(-1500, Math.min(1500 - 2 * half, -y - half))
  ink.fillStyle = '#ddd'; ink.fillRect(0, 0, c, c)
  ink.drawImage(map, (left + 1500) / 2, (top + 1500) / 2, half, half, 0, 0, c, c)
  $('little').dataset.box = [left, top, half]
  if (state.mode === 'street') {
    ink.fillStyle = '#1c6f8f'
    for (const p of photos) ink.fillRect((p.x - left) * s - 2, (-p.y - top) * s - 2, 4, 4)
  }
  ink.save()
  ink.translate(Math.max(10, Math.min(c - 10, (x - left) * s)), Math.max(10, Math.min(c - 10, (-y - top) * s))); ink.rotate(yaw * Math.PI / 180)
  ink.beginPath(); ink.moveTo(0, -18); ink.lineTo(12, 13); ink.lineTo(0, 6); ink.lineTo(-12, 13); ink.closePath()
  ink.fillStyle = '#c8321c'; ink.strokeStyle = '#fff'; ink.lineWidth = 3; ink.stroke(); ink.fill()
  ink.restore()
}
$('little').onclick = e => {
  const [left, top, half] = $('little').dataset.box.split(',').map(Number), r = $('little').getBoundingClientRect()
  begun()
  wish.place = [left + (e.clientX - r.left) / r.width * 2 * half, -(top + (e.clientY - r.top) / r.height * 2 * half)]
}

// ---- what the visitor does
const begun = () => { $('start').hidden = true; tune() }
const film = () => { begun(); if (state?.mode === 'film') wish.play = !state.playing; else { wish.go = 'film'; wish.play = true } }
$('play').onclick = film
$('begin').onclick = film
const drive = () => { begun(); if (state?.mode === 'film' && state.at < 1) { wish.go = 'street:deansgate'; wish.time = 7 } else wish.go = 'street' }
$('explore').onclick = $('drive').onclick = drive
$('fly').onclick = () => { begun(); wish.go = state?.mode === 'street' ? 'up' : 'above' }
$('at').oninput = e => { held = true; begun(); narrator.pause(); speaks = null; wish.at = +e.target.value }
$('at').onchange = () => { setTimeout(() => { held = false }, 600) }
let sliding = 0
const slide = to => { clearTimeout(sliding); sliding = setTimeout(() => { sliding = 0 }, 2500); $('time').value = to; wish.time = to }
$('time').oninput = e => { // it likes to stop at the times that are mapped or measured
  const v = +e.target.value, near = Math.round(v)
  slide(Math.abs(v - near) < 0.06 ? near : v)
}
$('years').append(...YEARS.map((y, i) => {
  const b = Object.assign(document.createElement('button'), { textContent: y, onclick: () => slide(i) })
  b.style.left = i / 7 * 100 + '%'
  return b
}))
$('other').append(...YEARS.map((y, i) => new Option(`Window: ${y}`, i)))
$('other').value = 3
$('other').onchange = e => { wish.other = +e.target.value; e.target.blur() }
$('window').onchange = e => {
  begun()
  if (state && Math.abs(state.time - $('other').value) < 0.5) $('other').value = state.time > 5 ? 3 : 7
  wish.window = +e.target.value; wish.other = +$('other').value; wish.point = [0.5, 0.5]
  e.target.blur() // the keys are for driving
}
$('stories').onchange = e => { begun(); if (e.target.value) wish.go = e.target.value; e.target.value = ''; e.target.blur() }
$('night').onclick = () => { begun(); wish.night = state?.night > 0.5 ? 0 : 1 }
$('names').onclick = () => { wish.names = !state?.names }
$('voice').onclick = () => { const on = !loud(); $('voice').ariaPressed = on; $('voice').textContent = on ? 'Voice on' : 'Voice off' }
$('music').onclick = () => { const on = !musical(); $('music').ariaPressed = on; $('music').textContent = on ? 'Music on' : 'Music off'; tune(); if (state) mix() }
$('close').onclick = () => {
  off = read
  $('pane').hidden = true
  if (state.mode === 'film' || !part(state.chapter)) return
  narrator.pause(); wish.turn = [0, 0]; wish.go = state.mode === 'street' ? 'street' : 'up' // the story ends
}
$('info').onclick = () => { const on = $('info').ariaPressed !== 'true'; $('info').ariaPressed = on; $('info').textContent = on ? 'Info on' : 'Info off'; off = null; if (state) pane() }
$('thanks').onclick = $('sources').onclick = () => credits().catch(problem => console.warn(problem))
$('about').onclick = () => { $('more').showModal(); $('more').scrollTop = 0 }

// the same place in Google Street View. The numbers turn meters into degrees, and are good to half a meter here
const real = () => {
  const { x, y, yaw } = state
  const lat = 53.480272 + 3.0803e-8 * x + 8.98835e-6 * y, lon = -2.244065 + 1.506799e-5 * x - 5.1639e-8 * y
  $('real').href = `https://www.google.com/maps/@?api=1&map_action=pano&viewpoint=${lat.toFixed(6)},${lon.toFixed(6)}&heading=${Math.round(((yaw - 0.2) % 360 + 540) % 360 - 180)}`
}
$('real').onpointerdown = $('real').onfocus = $('real').onmouseenter = real

const fingers = new Map()
const spread = () => { const [a, b] = [...fingers.values()]; return Math.hypot(a.x - b.x, a.y - b.y) }
picture.onpointerdown = e => { picture.setPointerCapture(e.pointerId); fingers.set(e.pointerId, { x: e.clientX, y: e.clientY }); begun() }
picture.onpointermove = e => {
  if (state?.window === 2 && state.mode !== 'film') wish.point = inside(e)
  const f = fingers.get(e.pointerId)
  if (!f) return
  const dx = e.clientX - f.x, dy = e.clientY - f.y, before = fingers.size === 2 ? spread() : 0
  f.x = e.clientX; f.y = e.clientY
  if (fingers.size === 2) wish.zoom = (wish.zoom ?? 1) * spread() / Math.max(1, before)
  else if (e.shiftKey || e.buttons === 2) { const m = wish.move ?? [0, 0]; wish.move = [m[0] - dx / high, m[1] + dy / high] }
  else { const t = wish.turn ?? [0, 0], way = state?.mode === 'street' ? -0.12 : 0.22; wish.turn = [t[0] + dx * way, t[1] + dy * (way < 0 ? 0.1 : 0.15)] }
}
picture.onpointerup = picture.onpointercancel = e => fingers.delete(e.pointerId)
picture.oncontextmenu = e => e.preventDefault()
picture.addEventListener('wheel', e => { e.preventDefault(); begun(); if (state?.mode !== 'street') wish.zoom = (wish.zoom ?? 1) * Math.exp(-e.deltaY * 0.0015) }, { passive: false })
$('handle').onpointerdown = e => { $('handle').setPointerCapture(e.pointerId) }
$('handle').onpointermove = e => { if (e.buttons) wish.point = [Math.max(0.03, Math.min(0.97, inside(e)[0])), 0.5] }

const down2 = new Set(), KEYS = { w: [1, 0, 0], arrowup: [1, 0, 0], s: [-1, 0, 0], arrowdown: [-1, 0, 0], a: [0, -1, 0], d: [0, 1, 0], q: [0, 0, -1], e: [0, 0, 1], arrowleft: [0, 0, -1], arrowright: [0, 0, 1] }
function hands() {
  const sum = [0, 0, 0, down2.has('shift') ? 1 : 0]
  for (const k of down2) KEYS[k]?.forEach((v, i) => { sum[i] = Math.max(-1, Math.min(1, sum[i] + v)) })
  wish.drive = sum
}
onkeydown = e => {
  const k = e.key.toLowerCase()
  if ($('more').open || e.metaKey || e.ctrlKey || e.target.matches('select, input') && k.startsWith('arrow')) return
  if (k === ' ' && !e.target.matches('button, input, select')) { e.preventDefault(); film() }
  if (KEYS[k] || k === 'shift') {
    if (KEYS[k]) { e.preventDefault(); begun() }
    if (!down2.has(k)) { down2.add(k); if (state?.mode !== 'film' || KEYS[k]) hands() }
  }
}
onkeyup = e => { if (down2.delete(e.key.toLowerCase()) && state?.mode !== 'film') hands() }
onblur = () => { if (down2.size) { down2.clear(); hands() } }
for (const b of document.querySelectorAll('[data-key]')) {
  b.onpointerdown = e => { e.preventDefault(); b.setPointerCapture(e.pointerId); down2.add(b.dataset.key); hands() }
  b.onpointerup = b.onpointercancel = () => { down2.delete(b.dataset.key); hands() }
}

connect()
tick()
