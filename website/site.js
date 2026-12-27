const $ = selector => document.querySelector(selector)
const en = new URLSearchParams(location.search).get('lang') === 'en'
const t = (de, english) => en ? english : de
document.documentElement.lang = t('de','en')
$('nav a[lang='+document.documentElement.lang+']').classList.add('active')
if (en) {
  document.title = 'Lucky Punch · Glückstreffer'
  document.querySelectorAll('[data-en]').forEach(el => el.textContent = el.dataset.en)
  $('.shots button:last-child img').src = 'prize-wall.webp'
}
const music = $('audio')
music.volume = .45
$('#sound').ariaLabel = t('Musik','Music')
$('#sound').onclick = () => music.paused ? music.play() : music.pause()
music.onplaying = music.onpause = () => $('#sound').ariaPressed = String(!music.paused)
window.addEventListener('pagehide', () => music.pause())
const dialog = $("#photo")
document.querySelectorAll('.shots button').forEach(button => {
  button.onclick = () => {
    $('dialog img').src = button.querySelector('img').src
    $('dialog img').alt = button.textContent
    dialog.showModal()
  }
})
dialog.onclick = () => dialog.close()
const game = $('#game')
const player = $('#player')
const expand = $('#expand')
const play = $('.play')
game.ariaLabel = t('Glückstreffer','Lucky Punch')
$(".toolbar a").onclick = () => {
  resumeMusic = false
  game.close()
}
const gameUrl = 'Glueckstreffer.html?lang=' + document.documentElement.lang
$('.toolbar a').href = gameUrl
let resumeMusic = false
play.onclick = () => {
  if (game.open) return
  resumeMusic = !music.paused
  music.pause()
  const frame = document.createElement('iframe')
  frame.title = game.ariaLabel
  frame.allow = 'autoplay; fullscreen'
  frame.src = gameUrl
  player.append(frame)
  game.showModal()
  frame.focus()
}
function updateFullscreen() {
  const full = document.fullscreenElement === player || player.classList.contains('full')
  expand.textContent = full ? t('Verkleinern','Exit fullscreen') : t('Vollbild','Fullscreen')
}
document.addEventListener('fullscreenchange', updateFullscreen)
expand.onclick = async () => {
  if (document.fullscreenElement === player) await document.exitFullscreen()
  else if (player.classList.contains('full')) player.classList.remove('full')
  else {
    try { await player.requestFullscreen() }
    catch { player.classList.add('full') }
  }
  updateFullscreen()
  player.querySelector('iframe')?.focus()
}
$('#close-game').onclick = () => game.close()
game.onclose = () => {
  if (document.fullscreenElement === player) document.exitFullscreen()
  player.classList.remove('full')
  player.querySelector('iframe')?.remove()
  updateFullscreen()
  if (resumeMusic) music.play().catch(()=>{})
}

// Positive values are cash, negative values are multipliers. A hole travels with its ticket.
const names = en ? ['Stub','Payday','Triple'] : ['Restlos','Zahltag','Dreier']
const cards = $('#tickets')
const punch = $('#punch')
const reset = $('#reset')
reset.ariaLabel = reset.title = t('Demo neu starten','Restart demo')
let board, spot, score, presses, turns, last
function start() {
  board = [[5,-2,8,3,5,8,10,3,5],[3,8,3,8,-2,8,3,5,8],[5,3,5,3,3,3,5,-3,3]]
  spot = 4
  score = last = 0
  presses = 3
  turns = 2
  draw()
}
const symbol = n => n < 0 ? '×'+(-n) : n ? '$'+n : ''
function preview() {
  let cash = 0, multiplier = 1, factors = ''
  for (const ticket of board) {
    const value = ticket[spot]
    if (value < 0) { multiplier *= -value; factors += ' × '+(-value) }
    else cash += value
  }
  return {pay: cash*multiplier, text:'$'+cash+factors+' = $'+cash*multiplier}
}
function draw() {
  const finished = score >= 75 || presses === 0
  const focus = document.activeElement.dataset.key
  cards.innerHTML = board.map((ticket,i) =>
    `<div class="ticket"><div class="serial">№ ${361139+i*8351}</div>
    <div class="frame"><div class="name">${names[i]}</div><div class="grid">${ticket.map((n,j) =>
      `<button data-key="${i}-${j}" aria-label="${names[i]} · ${j+1} · ${symbol(n)||t('Loch','Hole')}" aria-pressed="${spot===j}" class="${n?'':'hole'} ${spot===j?'selected':''}" ${finished||!board.some(row=>row[j])?'disabled':''}>${symbol(n)}</button>`).join('')}</div>
    ${['↶','↷'].map((icon,d)=>`<button data-key="${i}-${9+d}" class="turn" aria-label="${names[i]} ${d?t('rechts drehen','clockwise'):t('links drehen','counterclockwise')}" ${!turns||finished?'disabled':''}>${icon}</button>`).join('')}</div></div>`).join('')
  if (focus) cards.querySelector('[data-key="'+focus+'"]').focus({preventScroll:true})
  $('#score').textContent = '$'+score
  $('#receipt').textContent = finished ? t('Gesamt ','Total ')+'$'+score : preview().text
  punch.textContent = finished ? t('Nochmal','Replay') : t('Lochen','Punch')
  punch.disabled = !finished && !board.some(row=>row[spot])
  $('.status').innerHTML = finished ?
    (score>=75?t('★ Ziel erreicht!','★ Target reached!'):t('Ziel verfehlt. Versuch eine Drehung!','Missed it. Try rotating a ticket!')) :
    (last ? '<b>+$'+last+'</b>' : t('Feld wählen','Pick a spot'))+' · '+presses+t('× lochen','× punch')+' · '+turns+t('× drehen','× turn')
}
cards.onclick = event => {
  const key = event.target.dataset.key
  if (!key) return
  const [i,j] = key.split('-').map(Number)
  if (j < 9) spot = j
  else {
    const order = j===9 ? [2,5,8,1,4,7,0,3,6] : [6,3,0,7,4,1,8,5,2]
    board[i] = order.map(index=>board[i][index])
    turns--
  }
  last = 0
  draw()
  if (j>=9 && !matchMedia('(prefers-reduced-motion: reduce)').matches)
    cards.children[i].querySelector('.grid').animate([{transform:'rotate('+(j===9?90:-90)+'deg)'},{transform:'none'}],180)
}
punch.onclick = () => {
  if (!presses || score>=75) return start()
  if (!matchMedia('(prefers-reduced-motion: reduce)').matches) {
    const rect = cards.parentElement.getBoundingClientRect()
    cards.querySelectorAll('.selected:not(.hole)').forEach((cell,i) => {
      const box = cell.getBoundingClientRect()
      const dot = document.createElement('div')
      dot.className = 'cutout'
      dot.textContent = cell.textContent
      dot.style.left = box.left - rect.left + 'px'
      dot.style.top = box.top - rect.top + 'px'
      dot.style.width = box.width + 'px'
      cards.parentElement.append(dot)
      dot.animate([
        {transform:'none'},
        {transform:'translateY(-80%) rotate(25deg)',offset:.3},
        {transform:'translate('+((i-1)*125)+'%,180%) rotate(155deg)',opacity:0}
      ],480).onfinish = () => dot.remove()
    })
  }
  last = preview().pay
  score += last
  presses--
  board.forEach(ticket=>ticket[spot]=0)
  spot = board[0].findIndex((_,j)=>board.some(ticket=>ticket[j]))
  draw()
  if (!matchMedia('(prefers-reduced-motion: reduce)').matches)
    cards.animate([{transform:'translateY(6px)'},{transform:'none'}],180)
}
reset.onclick = start
start()
