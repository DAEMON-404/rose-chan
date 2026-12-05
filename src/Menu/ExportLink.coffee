# "Export thread" in the opening post's menu: the whole thread as Markdown,
# JSON or a self-contained HTML page, built from what 4chan X has already
# parsed, so hidden and filtered posts are included and nothing is refetched.
ExportLink =
  init: ->
    return unless g.VIEW is 'thread' and Conf['Menu'] and Conf['Thread Export']
    entry =
      el: $.el 'div',
        textContent: 'Export thread'
      order: 65
      open: (post) -> !post.isReply
      subEntries: []
    for [label, format] in [['Markdown', 'md'], ['JSON', 'json'], ['HTML page', 'html']]
      entry.subEntries.push ExportLink.sub label, format
    Menu.menu.addEntry entry

  sub: (label, format) ->
    el = $.el 'a',
      href: 'javascript:;'
      textContent: label
    $.on el, 'click', -> ExportLink.save format
    {el, open: -> true}

  thread: ->
    g.threads.get "#{g.BOARD.ID}.#{g.THREADID}"

  # Plain records, one per post, in thread order.
  records: (thread) ->
    out = []
    thread.posts.forEach (post) ->
      return if post.isFetchedQuote
      rec =
        no:       post.ID
        time:     if post.info.date then post.info.date.toISOString() else null
        name:     post.info.name or 'Anonymous'
        tripcode: post.info.tripcode
        subject:  post.info.subject
        capcode:  post.info.capcode
        id:       post.info.uniqueID
        flag:     post.info.flag
        you:      !!QuoteYou?.isYou?(post)
        quotes:   (+q.split('.')[1] for q in post.quotes)
        comment:  post.info.comment or ''
        files:    ({name: f.name, url: f.url, size: f.size, dimensions: f.dimensions, md5: f.MD5} for f in post.files)
      for key of rec when rec[key] is undefined
        delete rec[key]
      out.push rec
    out

  meta: (thread) ->
    board:    g.BOARD.ID
    thread:   thread.ID
    title:    thread.OP.info.subject or Get.threadExcerpt(thread).replace(/^\/\w+\/ - /, '')
    url:      "#{location.origin}/#{g.BOARD.ID}/thread/#{thread.ID}"
    exported: new Date().toISOString()

  build: (format) ->
    thread  = ExportLink.thread()
    meta    = ExportLink.meta thread
    records = ExportLink.records thread
    switch format
      when 'json' then [JSON.stringify({meta, posts: records}, null, 2), 'application/json']
      when 'md'   then [ExportLink.markdown(meta, records), 'text/markdown']
      when 'html' then [ExportLink.html(meta, records, thread), 'text/html']

  markdown: (meta, records) ->
    lines = ["# /#{meta.board}/ – #{meta.title}", '',
      "Thread No.#{meta.thread} · #{records.length} posts · exported #{meta.exported.slice(0, 10)} · <#{meta.url}>", '']
    for rec in records
      head = "### >>#{rec.no} · #{rec.name}"
      head += " #{rec.tripcode}"     if rec.tripcode
      head += " ## #{rec.capcode}"   if rec.capcode
      head += " (ID: #{rec.id})"     if rec.id
      head += " · #{rec.time}"  if rec.time
      head += ' · (You)'        if rec.you
      lines.push head
      lines.push "**#{rec.subject}**", '' if rec.subject
      for file in rec.files
        tag = if /\.(?:jpe?g|png|gif|webp)$/i.test(file.url) then '!' else ''
        lines.push "#{tag}[#{file.name}](#{file.url})#{if file.size then " · #{file.size}" else ''}#{if file.dimensions then " · #{file.dimensions}" else ''}"
      lines.push '' if rec.files.length
      lines.push rec.comment.replace(/^>>(\d+)/mg, '>>$1') if rec.comment
      lines.push ''
    lines.join('\n') + '\n'

  # Current palette if a theme is on, otherwise Gruvpine Dark.
  palette: ->
    names = ['base', 'surface', 'overlay', 'muted', 'subtle', 'text', 'accent', 'quote', 'heading', 'love', 'hl-med']
    fallback =
      base: '#25232b', surface: '#302d37', overlay: '#3a3642', muted: '#958b97', subtle: '#b1a4ac'
      text: '#e4d6be', accent: '#e9b86b', quote: '#a7b879', heading: '#e9b86b', love: '#eb6f92', 'hl-med': '#48424f'
    style = window.getComputedStyle doc
    out = {}
    for name in names
      val = style.getPropertyValue("--rp-#{name}").trim()
      out[name] = val or fallback[name]
    out

  html: (meta, records, thread) ->
    p = ExportLink.palette()
    posts = for rec in records
      post = thread.posts.get rec.no
      comment = post?.nodes.comment.innerHTML or E(rec.comment).replace(/\n/g, '<br>')
      # Quotelinks point at anchors in this file; everything else keeps its target.
      comment = comment.replace /href="(?:[^"]*#)?p(\d+)"/g, 'href="#p$1"'
      files = for file in rec.files
        thumb = if /\.(?:jpe?g|png|gif|webp)$/i.test(file.url) then "<a href=\"#{E file.url}\"><img loading=\"lazy\" src=\"#{E file.url}\" alt=\"#{E file.name}\"></a>" else ''
        "<div class=\"file\">#{thumb}<a href=\"#{E file.url}\">#{E file.name}</a> <small>#{E(file.size or '')} #{E(file.dimensions or '')}</small></div>"
      """
      <article class="post#{if rec.you then ' you' else ''}" id="p#{rec.no}">
        <header>#{if rec.subject then "<b class=\"subject\">#{E rec.subject}</b> " else ''}<span class="name">#{E rec.name}</span>#{if rec.tripcode then " <span class=\"trip\">#{E rec.tripcode}</span>" else ''}#{if rec.capcode then " <span class=\"cap\">## #{E rec.capcode}</span>" else ''}#{if rec.id then " <span class=\"uid\">ID: #{E rec.id}</span>" else ''} <time datetime="#{E(rec.time or '')}">#{E(rec.time or '').replace('T', ' ').slice(0, 19)}</time> <a class="no" href="#p#{rec.no}">No.#{rec.no}</a>#{if rec.you then ' <span class="you">(You)</span>' else ''}</header>
        #{files.join ''}
        <blockquote>#{comment}</blockquote>
      </article>
      """
    """
    <!doctype html>
    <html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
    <title>/#{E meta.board}/ – #{E meta.title}</title>
    <style>
      :root{color-scheme:dark light}
      body{margin:0;padding:24px 16px 64px;background:#{p.base};color:#{p.text};font:14px/1.55 ui-monospace,"DM Mono",Menlo,Consolas,monospace;max-width:960px;margin-inline:auto}
      a{color:#{p.accent};text-decoration:none}a:hover{color:#{p.love}}
      h1{font-size:20px;margin:0 0 4px;color:#{p.heading}}.meta{color:#{p.muted};font-size:12px;margin-bottom:24px}
      .post{background:#{p.surface};border:1px solid #{p['hl-med']};border-radius:6px;padding:10px 14px;margin-bottom:10px}
      .post.you{border-left:3px solid #{p.accent}}
      header{color:#{p.muted};font-size:12px;margin-bottom:6px}.name{color:#{p.subtle};font-weight:600}.subject{color:#{p.heading}}.cap{color:#{p.love}}.you{color:#{p.accent}}
      blockquote{margin:0;white-space:normal;overflow-wrap:anywhere}.quote{color:#{p.quote}}.quotelink{color:#{p.accent}}
      .file{font-size:12px;color:#{p.muted};margin:4px 0}.file img{display:block;max-width:320px;max-height:320px;border-radius:4px;margin-bottom:4px}
      pre{background:#{p.overlay};padding:8px 10px;border-radius:4px;overflow:auto}
      s{background:#{p['hl-med']};color:transparent}s:hover{color:inherit}
    </style></head><body>
    <h1>/#{E meta.board}/ – #{E meta.title}</h1>
    <div class="meta">Thread <a href="#{E meta.url}">No.#{meta.thread}</a> · #{records.length} posts · exported #{E meta.exported.slice(0, 16).replace('T', ' ')} UTC</div>
    #{posts.join '\n'}
    </body></html>
    """

  save: (format) ->
    [body, type] = ExportLink.build format
    blob = new Blob [body], {type}
    url = URL.createObjectURL blob
    a = $.el 'a',
      href:     url
      download: "#{g.BOARD.ID}-#{g.THREADID}.#{format}"
    $.add d.body, a
    a.click()
    $.rm a
    setTimeout (-> URL.revokeObjectURL url), 10 * $.SECOND
    new Notice 'info', "Exported thread No.#{g.THREADID} as #{format.toUpperCase()}.", 4
