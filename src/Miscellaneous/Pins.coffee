# Pinned posts: bookmark any post from its menu and find it again later from a
# panel in the header, across boards and tabs. Pins outlive the thread (the
# archive link still works for dead ones), so this DataBoard is never cleaned.
Pins =
  init: ->
    return unless Conf['Pinned Posts']
    Pins.db = new DataBoard 'pinnedPosts', Pins.refresh, true

    if Header?.addShortcut
      Pins.shortcut = $.el 'a',
        className: 'pins-link fa fa-thumb-tack'
        textContent: 'Pins'
        title: 'Pinned posts'
        href: 'javascript:;'
      $.on Pins.shortcut, 'click', Pins.toggle
      Header.addShortcut 'pins', Pins.shortcut, 585
      Pins.updateShortcut()

    if g.VIEW in ['index', 'thread']
      Callbacks.Post.push
        name: 'Pinned Posts'
        cb:   Pins.node

  node: ->
    return if @isClone
    @nodes.root.classList.toggle 'pinned-post', !!Pins.get @

  get: (post) ->
    Pins.db.get
      boardID:  post.board.ID
      threadID: post.thread.ID
      postID:   post.ID

  excerpt: (post) ->
    text = post.info.subject?.trim() or post.commentDisplay?().replace(/\n+/g, ' // ') or post.file?.name or "No.#{post.ID}"
    if text.length > 90 then "#{text[...87]}..." else text

  toggle: (post) ->
    return Pins.togglePanel() unless post?.ID
    key =
      boardID:  post.board.ID
      threadID: post.thread.ID
      postID:   post.ID
    if Pins.get post
      Pins.db.delete key, Pins.refresh
      post.nodes.root.classList.remove 'pinned-post'
      new Notice 'info', "Unpinned No.#{post.ID}.", 2
    else
      key.val =
        excerpt: Pins.excerpt post
        name:    post.info.nameBlock
        time:    post.info.date?.getTime() or Date.now()
        added:   Date.now()
      Pins.db.set key, Pins.refresh
      post.nodes.root.classList.add 'pinned-post'
      new Notice 'info', "Pinned No.#{post.ID}.", 2

  all: ->
    out = []
    for siteID, site of Pins.db.data when site?.boards
      for boardID, threads of site.boards
        for threadID, posts of threads
          for postID, data of posts when data and typeof data is 'object'
            out.push {siteID, boardID, threadID: +threadID, postID: +postID, data}
    out.sort (a, b) -> (b.data.added or 0) - (a.data.added or 0)
    out

  updateShortcut: ->
    return unless Pins.shortcut
    n = Pins.all().length
    Pins.shortcut.textContent = if n then "Pins (#{n})" else 'Pins'
    Pins.shortcut.classList.toggle 'has-pins', n > 0

  togglePanel: ->
    if Pins.panel
      Pins.closePanel()
    else
      Pins.openPanel()

  openPanel: ->
    return if Pins.panel
    Pins.panel = panel = UI.dialog 'pins-panel',
      `<%= html(
        '<div class="move"><i class="fa fa-thumb-tack"></i> Pinned posts <a class="pins-close fa fa-times" href="javascript:;" title="Close"></a></div>' +
        '<div class="pins-list"></div>' +
        '<div class="pins-empty">Nothing pinned yet. Pin a post from its menu.</div>'
      ) %>`
    $.on $('.pins-close', panel), 'click', Pins.closePanel
    Pins.fill()
    $.add d.body, panel

  closePanel: ->
    return unless Pins.panel
    $.rm Pins.panel
    delete Pins.panel

  refresh: ->
    Pins.updateShortcut()
    Pins.fill() if Pins.panel
    if g.VIEW in ['index', 'thread']
      g.posts.forEach (post) -> Pins.node.call post unless post.isClone

  fill: ->
    list = $ '.pins-list', Pins.panel
    $.rmAll list
    pins = Pins.all()
    $('.pins-empty', Pins.panel).hidden = !!pins.length
    for pin in pins
      list.appendChild Pins.makeLine pin
    return

  makeLine: ({siteID, boardID, threadID, postID, data}) ->
    line = $.el 'div', className: 'pins-item'
    url = "#{location.origin}/#{boardID}/thread/#{threadID}#p#{postID}"
    $.extend line, `<%= html(
      '<a class="pins-rm fa fa-times" href="javascript:;" title="Unpin"></a>' +
      '<a class="pins-target" href="${url}"><span class="pins-board">/${boardID}/</span> <span class="pins-excerpt">${data.excerpt}</span></a>' +
      '<span class="pins-meta">${data.name} &middot; No.${postID}</span>'
    ) %>`
    $.on $('.pins-rm', line), 'click', ->
      Pins.db.delete {siteID, boardID, threadID, postID}, Pins.refresh
      $.rm line
      $('.pins-empty', Pins.panel).hidden = !!Pins.all().length
      Pins.updateShortcut()
      if (post = g.posts.get "#{boardID}.#{postID}")
        post.nodes.root.classList.remove 'pinned-post'
    # Same thread: jump instead of reloading.
    if g.VIEW is 'thread' and boardID is g.BOARD.ID and threadID is g.THREADID
      $.on $('.pins-target', line), 'click', (e) ->
        return unless (post = g.posts.get "#{boardID}.#{postID}")
        e.preventDefault()
        Header.scrollTo post.nodes.root
        $.addClass post.nodes.root, 'ts-current'
        setTimeout (-> $.rmClass post.nodes.root, 'ts-current'), 900
    line

  menu:
    init: ->
      return unless g.VIEW in ['index', 'thread'] and Conf['Menu'] and Conf['Pinned Posts']
      el = $.el 'a',
        href: 'javascript:;'
      $.on el, 'click', -> Pins.toggle @post
      Menu.menu.addEntry
        el:    el
        order: 68
        open:  (post) ->
          el.post = post
          el.textContent = if Pins.get post then 'Unpin post' else 'Pin post'
          true
