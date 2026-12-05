# A command palette: one keybind, type a few letters, Enter. Boards, watched
# threads, settings tabs, theme presets, the actions the other features expose,
# and ">>No." to jump to a post. Fuzzy matched, keyboard driven, closes itself.
CommandPalette =
  limit: 14

  init: ->
    return unless Conf['Command Palette']
    if Header?.addShortcut
      link = $.el 'a',
        className: 'palette-link fa fa-terminal'
        textContent: 'Palette'
        title: "Command palette (#{Conf['Command palette'] or 'no keybind'})"
        href: 'javascript:;'
      $.on link, 'click', CommandPalette.toggle
      Header.addShortcut 'palette', link, 815

  build: ->
    el = CommandPalette.el = $.el 'div',
      id: 'cmd-palette'
      hidden: true
    $.extend el, `<%= html(
      '<div class="cmd-box">' +
        '<div class="cmd-input-row"><i class="fa fa-terminal" aria-hidden="true"></i>' +
        '<input class="field cmd-input" type="text" placeholder="Type a command, a board, a thread or &gt;&gt;No." spellcheck="false" autocomplete="off">' +
        '<kbd>Esc</kbd></div>' +
        '<ul class="cmd-list"></ul>' +
        '<div class="cmd-hint">&uarr;&darr; move &middot; Enter run &middot; / boards &middot; &gt;&gt; post</div>' +
      '</div>'
    ) %>`
    CommandPalette.input = $ '.cmd-input', el
    CommandPalette.list  = $ '.cmd-list',  el
    $.on CommandPalette.input, 'input',   CommandPalette.render
    $.on CommandPalette.input, 'keydown', CommandPalette.onKey
    $.on el, 'click', (e) -> CommandPalette.close() if e.target is el
    $.on el, 'click', (e) ->
      return unless (li = $.x 'ancestor-or-self::li', e.target)
      CommandPalette.run +li.dataset.index
    $.add d.body, el

  toggle: ->
    if CommandPalette.el and !CommandPalette.el.hidden
      CommandPalette.close()
    else
      CommandPalette.open()

  open: ->
    CommandPalette.build() unless CommandPalette.el
    CommandPalette.items = CommandPalette.collect()
    CommandPalette.el.hidden = false
    CommandPalette.input.value = ''
    CommandPalette.render()
    CommandPalette.input.focus()

  close: ->
    return unless CommandPalette.el
    CommandPalette.el.hidden = true
    CommandPalette.input.blur()

  onKey: (e) ->
    switch e.keyCode
      when 27 then CommandPalette.close()
      when 13 then CommandPalette.run CommandPalette.selected
      when 38 then CommandPalette.move -1
      when 40 then CommandPalette.move +1
      else return
    e.preventDefault()
    e.stopPropagation()

  # ---- Items -------------------------------------------------------------

  collect: ->
    items = []
    add = (label, hint, run, kind='action') -> items.push {label, hint, run, kind}
    go  = (url) -> -> location.href = url

    # Theme
    if Theme.enabled()
      family = Theme.familyOf Theme.current()
      add "Switch to #{if Theme.isDark(Theme.current()) then family.lightName else family.darkName}", 'theme', Theme.toggleVariant
    for name of Theme.presets
      label = switch
        when name is 'off' then 'Theme off'
        else
          [fam, look, variant] = if name[...5] is 'gruv-' then ['Gruvpine', name.split('-')[1], name.split('-')[2]] else ['Rosé Pine', name.split('-')[0], name.split('-')[1]]
          "Theme: #{fam} #{look[0].toUpperCase() + look[1..]} #{variant[0].toUpperCase() + variant[1..]}"
      do (name) -> add label, 'preset', (-> Theme.applyPreset name)
    add 'Toggle redaction', 'privacy', Theme.redact.toggle
    add((if Conf['Blur Thumbnails'] then 'Unblur thumbnails' else 'Blur thumbnails'), 'privacy', BlurThumbs.toggle) if Conf['Blur Thumbnails']?

    # Settings
    for section in Settings.sections
      do (section) -> add "Settings: #{section.title}", 'settings', (-> Settings.open section.title)

    # Page
    if g.BOARD
      add "Catalog of /#{g.BOARD.ID}/", 'go', go("#{location.origin}/#{g.BOARD.ID}/catalog")
      add "Index of /#{g.BOARD.ID}/",   'go', go("#{location.origin}/#{g.BOARD.ID}/")
    if g.VIEW is 'thread'
      add 'Search this thread', 'thread', ThreadSearch.open if ThreadSearch.el
      if ExportLink.thread?()
        for [label, format] in [['Markdown', 'md'], ['JSON', 'json'], ['HTML', 'html']]
          do (label, format) -> add "Export thread as #{label}", 'thread', (-> ExportLink.save format)
      add 'Update thread', 'thread', ThreadUpdater.update if ThreadUpdater.enabled
      if ThreadWatcher.enabled and (thread = g.threads.get "#{g.BOARD.ID}.#{g.THREADID}")
        watched = !!ThreadWatcher.db.get {boardID: g.BOARD.ID, threadID: g.THREADID}
        add (if watched then 'Unwatch thread' else 'Watch thread'), 'thread', (-> ThreadWatcher.toggle thread, true)
      add 'Mark all unread', 'thread', Unread.reset if Unread.lastReadPost?
    add 'Open gallery', 'images', Gallery.cb.toggle if Gallery.enabled
    add 'Expand all images', 'images', ImageExpand.cb.toggleAll if ImageExpand.enabled
    add 'Toggle thread watcher', 'panels', ThreadWatcher.toggleWatcher if ThreadWatcher.enabled
    add 'Pinned posts', 'panels', Pins.togglePanel if Pins.db
    add 'Toggle header auto-hide', 'header', Header.toggleBarVisibility
    add 'Toggle board list', 'header', Header.toggleBoardList if Conf['Custom Board Navigation']

    # Watched threads
    if ThreadWatcher.db
      for {boardID, threadID, data} in ThreadWatcher.getAll()
        label = data.excerpt or "/#{boardID}/ - No.#{threadID}"
        add label, 'watched', go("#{location.origin}/#{boardID}/thread/#{threadID}"), 'thread'

    # Boards
    for boardID, board of (Conf['boardConfig']?.boards or {})
      add "/#{boardID}/ #{board.title or ''}", 'board', go("#{location.origin}/#{boardID}/"), 'board'
    items

  # ---- Matching ----------------------------------------------------------

  # Subsequence match with a score: consecutive runs and word starts count
  # more, earlier matches win ties. Returns null when a letter is missing.
  score: (query, label) ->
    q = query.toLowerCase()
    l = label.toLowerCase()
    return 1 unless q
    i = 0
    score = 0
    prev = -2
    for ch in q
      j = l.indexOf ch, i
      return null if j is -1
      score += 3 if j is prev + 1
      score += 2 if j is 0 or /[\s\/\-:]/.test(l[j - 1] or ' ')
      score += 1
      score -= (j - i) * 0.05
      prev = j
      i = j + 1
    score + (if l.indexOf(q) is 0 then 6 else if l.indexOf(q) isnt -1 then 3 else 0)

  filter: (query) ->
    items = CommandPalette.items
    if (m = query.match /^>>?(\d{3,})$/)
      postID = +m[1]
      result = []
      if g.VIEW is 'thread' and (post = g.posts.get "#{g.BOARD.ID}.#{postID}")
        result.push {label: "Jump to No.#{postID}", hint: 'post', kind: 'action', run: -> Header.scrollTo post.nodes.root}
      else if g.BOARD
        result.push {label: "Open No.#{postID} on /#{g.BOARD.ID}/", hint: 'post', kind: 'action', run: -> location.href = "#{location.origin}/#{g.BOARD.ID}/thread/#{postID}"}
      return result
    if query[0] is '/'
      items = (item for item in items when item.kind is 'board')
      query = query.replace(/^\/+/, '').replace(/\/+$/, '')
    scored = []
    for item in items
      s = CommandPalette.score query, item.label
      scored.push {item, s} if s?
    scored.sort (a, b) -> b.s - a.s
    (x.item for x in scored[...CommandPalette.limit])

  # ---- Rendering ---------------------------------------------------------

  render: ->
    query = CommandPalette.input.value.trim()
    shown = CommandPalette.shown = CommandPalette.filter query
    list = CommandPalette.list
    $.rmAll list
    for item, i in shown
      li = $.el 'li',
        className: "cmd-item cmd-#{item.kind}"
      li.dataset.index = i
      $.extend li, `<%= html('<span class="cmd-label">${item.label}</span><span class="cmd-hint-tag">${item.hint}</span>') %>`
      $.add list, li
    unless shown.length
      $.add list, $.el 'li', className: 'cmd-empty', textContent: 'No matches'
    CommandPalette.select 0

  select: (i) ->
    CommandPalette.selected = i
    for li, j in $$ '.cmd-item', CommandPalette.list
      li.classList.toggle 'selected', j is i
      li.scrollIntoView {block: 'nearest'} if j is i
    return

  move: (dir) ->
    n = CommandPalette.shown?.length or 0
    return unless n
    CommandPalette.select ((CommandPalette.selected or 0) + dir + n) % n

  run: (i) ->
    return unless (item = CommandPalette.shown?[i])
    CommandPalette.close()
    item.run()
