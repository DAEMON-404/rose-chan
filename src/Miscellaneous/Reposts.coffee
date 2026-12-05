# Marks files that already appeared earlier in the same thread. The first post
# with a given MD5 gets a counter; every later copy gets a "repost of >>No."
# tag that previews and jumps like any other quotelink.
Reposts =
  init: ->
    return unless g.VIEW in ['index', 'thread'] and Conf['Repost Markers']
    Reposts.seen = $.dict()
    Callbacks.Post.push
      name: 'Repost Markers'
      cb:   @node

  node: ->
    return if @isClone or @isFetchedQuote or !@files.length
    byThread = Reposts.seen[@thread.fullID] or= $.dict()
    for file in @files when file.MD5
      firstID = byThread[file.MD5]
      if firstID? and firstID isnt @ID
        Reposts.mark @, file, firstID
      else
        byThread[file.MD5] = @ID
    return

  mark: (post, file, firstID) ->
    return unless file.text and !$ '.repost-mark', file.text
    mark = $.el 'span',
      className: 'repost-mark'
      title:     'This file already appeared earlier in the thread.'
    $.extend mark, `<%= html(' <i class="fa fa-clone"></i> repost of <a class="quotelink" href="#p${firstID}">&gt;&gt;${firstID}</a>') %>`
    $.add file.text, mark
    return unless (first = g.posts.get "#{post.board.ID}.#{firstID}")
    for firstFile in first.files when firstFile.MD5 is file.MD5 and firstFile.text
      unless (count = $ '.repost-count', firstFile.text)
        count = $.el 'span',
          className: 'repost-count'
          title:     'Times this file was posted again later in the thread.'
        count.dataset.n = 0
        $.add firstFile.text, count
      n = +count.dataset.n + 1
      count.dataset.n = n
      count.textContent = " ×#{n + 1}"
    return
