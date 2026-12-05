# Live search inside the open thread. A bar under the header takes text or a
# /regex/; posts that do not match fold away (the opening post stays), the bar
# shows the hit count, Enter and Shift+Enter walk the hits, Esc clears. Hits
# inside comments are painted with the CSS Custom Highlight API where the
# engine has it; without it the filter still works, only without the paint.
ThreadSearch =
  init: ->
    return unless g.VIEW is 'thread' and Conf['Thread Search']
    el = ThreadSearch.el = $.el 'div',
      id:     'thread-search'
      hidden: true
    $.extend el, `<%= html(
      '<i class="fa fa-search" aria-hidden="true"></i>' +
      '<input class="field" type="search" placeholder="Search this thread (text or /regex/)" spellcheck="false" autocomplete="off">' +
      '<span class="ts-count"></span>' +
      '<a class="ts-prev fa fa-chevron-up" href="javascript:;" title="Previous match (Shift+Enter)"></a>' +
      '<a class="ts-next fa fa-chevron-down" href="javascript:;" title="Next match (Enter)"></a>' +
      '<a class="ts-close fa fa-times" href="javascript:;" title="Close (Esc)"></a>'
    ) %>`
    ThreadSearch.input = input = $ 'input', el
    ThreadSearch.count = $ '.ts-count', el
    $.on input, 'input', ThreadSearch.onInput
    $.on input, 'keydown', ThreadSearch.onKey
    $.on $('.ts-prev',  el), 'click', -> ThreadSearch.step -1
    $.on $('.ts-next',  el), 'click', -> ThreadSearch.step +1
    $.on $('.ts-close', el), 'click', ThreadSearch.close
    $.on d, 'PostsInserted', -> ThreadSearch.run() if ThreadSearch.query
    $.ready -> $.add d.body, el

    Callbacks.Thread.push
      name: 'Thread Search'
      cb:   -> ThreadSearch.thread = @

    if Header?.menu
      entry = $.el 'a',
        href: 'javascript:;'
        textContent: 'Search thread'
      $.on entry, 'click', ThreadSearch.open
      Header.menu.addEntry
        el:    entry
        order: 61

  open: ->
    return unless (el = ThreadSearch.el)
    el.hidden = false
    ThreadSearch.input.focus()
    ThreadSearch.input.select()

  close: ->
    return unless (el = ThreadSearch.el)
    ThreadSearch.input.value = ''
    ThreadSearch.clear()
    el.hidden = true

  toggle: ->
    return unless (el = ThreadSearch.el)
    if el.hidden or d.activeElement isnt ThreadSearch.input
      ThreadSearch.open()
    else
      ThreadSearch.close()

  onInput: ->
    clearTimeout ThreadSearch.timer
    ThreadSearch.timer = setTimeout ThreadSearch.run, 120

  onKey: (e) ->
    switch e.keyCode
      when 13 # Enter
        ThreadSearch.step (if e.shiftKey then -1 else +1)
      when 27 # Esc
        ThreadSearch.close()
      else
        return
    e.preventDefault()
    e.stopPropagation()

  # Turn the box's text into a test function; /.../flags is a regex.
  matcher: (query) ->
    if (m = query.match /^\/(.+)\/([gimsuy]*)$/)
      try
        re = new RegExp m[1], m[2].replace('g', '')
      catch
        return null
      return {test: ((s) -> re.test s), re}
    needle = query.toLowerCase()
    {test: ((s) -> s.toLowerCase().indexOf(needle) isnt -1), needle}

  text: (post) ->
    parts = [post.info.comment or '', post.info.subject or '', post.info.nameBlock or '']
    for file in post.files when file.name
      parts.push file.name
    parts.join '\n'

  run: ->
    return unless (thread = ThreadSearch.thread)
    query = ThreadSearch.input.value.trim()
    ThreadSearch.query = query
    unless query
      ThreadSearch.clear()
      return
    unless (matcher = ThreadSearch.matcher query)
      ThreadSearch.count.textContent = 'bad regex'
      return
    hits = []
    total = 0
    thread.posts.forEach (post) ->
      return if post.isFetchedQuote
      total++
      hit = matcher.test ThreadSearch.text post
      root = post.nodes.root
      root.classList.toggle 'ts-hit',  hit
      root.classList.toggle 'ts-miss', !hit and post.isReply
      hits.push post if hit
    ThreadSearch.hits = hits
    ThreadSearch.index = -1
    $.addClass doc, 'thread-searching'
    ThreadSearch.count.textContent = "#{hits.length} / #{total}"
    ThreadSearch.paint hits, matcher

  clear: ->
    delete ThreadSearch.query
    ThreadSearch.hits = []
    ThreadSearch.count.textContent = ''
    $.rmClass doc, 'thread-searching'
    for root in $$ '.ts-hit, .ts-miss'
      $.rmClass root, 'ts-hit', 'ts-miss'
    ThreadSearch.unpaint()

  step: (dir) ->
    return unless (hits = ThreadSearch.hits)?.length
    n = hits.length
    ThreadSearch.index = ((ThreadSearch.index ? -1) + dir + n) % n
    post = hits[ThreadSearch.index]
    Header.scrollTo post.nodes.root
    $.addClass post.nodes.root, 'ts-current'
    setTimeout (-> $.rmClass post.nodes.root, 'ts-current'), 900
    ThreadSearch.count.textContent = "#{ThreadSearch.index + 1} of #{n}"

  # Highlight API: one Highlight object holding a Range per match inside the
  # matching comments. Rebuilt on every run, dropped on clear.
  paint: (hits, matcher) ->
    return unless window.Highlight and window.CSS?.highlights
    ThreadSearch.unpaint()
    re = matcher.re or new RegExp(matcher.needle.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'), 'i')
    flags = re.flags.replace('g', '') + 'g'
    re = new RegExp re.source, flags
    ranges = []
    for post in hits
      walker = d.createTreeWalker post.nodes.comment, NodeFilter.SHOW_TEXT
      while (node = walker.nextNode())
        re.lastIndex = 0
        while (m = re.exec node.data)
          break unless m[0].length
          range = d.createRange()
          range.setStart node, m.index
          range.setEnd node, m.index + m[0].length
          ranges.push range
          break if ranges.length > 2000
    ThreadSearch.highlight = new window.Highlight()
    ThreadSearch.highlight.add range for range in ranges
    window.CSS.highlights.set 'thread-search', ThreadSearch.highlight

  unpaint: ->
    return unless ThreadSearch.highlight
    window.CSS.highlights?.delete 'thread-search'
    delete ThreadSearch.highlight
