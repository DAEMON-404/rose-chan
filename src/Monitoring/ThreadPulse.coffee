# Posts per minute over the last fifteen minutes and the distance to the bump
# limit, shown beside the thread stats. Reads the dates 4chan X already parsed.
ThreadPulse =
  window: 15 * $.MINUTE

  init: ->
    return unless g.VIEW is 'thread' and Conf['Thread Stats'] and Conf['Thread Pulse']
    return unless ThreadStats.dialog
    ThreadPulse.el = $.el 'span',
      id: 'thread-pulse'
    $.add ($('.move', ThreadStats.dialog) or ThreadStats.dialog), ThreadPulse.el
    Callbacks.Thread.push
      name: 'Thread Pulse'
      cb:   @node

  node: ->
    ThreadPulse.thread = @
    ThreadPulse.update()
    $.on d, 'PostsInserted', -> $.queueTask ThreadPulse.update
    $.on d, 'ThreadUpdate',  ThreadPulse.update
    ThreadPulse.timer = setInterval ThreadPulse.update, $.MINUTE

  update: ->
    return unless (thread = ThreadPulse.thread) and (el = ThreadPulse.el)
    now = Date.now()
    recent = 0
    total  = 0
    thread.posts.forEach (post) ->
      return if post.isFetchedQuote
      total++
      recent++ if post.info.date and now - post.info.date.getTime() <= ThreadPulse.window
    rate = recent / (ThreadPulse.window / $.MINUTE)
    parts = []
    text  = if recent then "#{(if rate >= 10 then rate.toFixed(0) else rate.toFixed(1))}/min" else 'idle'
    parts.push "#{recent} post#{if recent is 1 then '' else 's'} in the last 15 min"
    limit = g.BOARD.config?.bump_limit
    left  = null
    if thread.isDead
      status = 'dead'
    else if thread.postLimit and !thread.isSticky
      status = 'bump limit reached'
    else if limit and !thread.isSticky
      left = Math.max 0, limit - (total - 1)
      status = "#{left} to the bump limit"
      status += " (~#{ThreadPulse.eta left / rate})" if rate > 0 and left
    parts.push status if status
    el.textContent = " · #{text}"
    el.title = parts.join ' · '
    el.classList.toggle 'warning', left? and left <= 25
    el.classList.toggle 'idle', !recent

  eta: (minutes) ->
    return "#{Math.max 1, Math.round minutes} min" if minutes < 90
    hours = minutes / 60
    return "#{hours.toFixed(if hours < 10 then 1 else 0)} h" if hours < 48
    "#{Math.round hours / 24} d"
