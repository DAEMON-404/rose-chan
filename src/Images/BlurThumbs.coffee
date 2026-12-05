# Blur every thumbnail on the page until it is hovered. A lighter cousin of the
# redaction screen: the text stays readable, only the pictures are hidden. The
# setting is remembered and synced between tabs; the header menu entry and the
# keybind flip it.
BlurThumbs =
  init: ->
    return unless g.VIEW in ['index', 'thread', 'catalog']
    BlurThumbs.set Conf['Blur Thumbnails']
    $.sync 'Blur Thumbnails', (val) ->
      Conf['Blur Thumbnails'] = !!val
      BlurThumbs.set Conf['Blur Thumbnails']
    return unless Header?.menu
    entry = $.el 'a',
      href: 'javascript:;'
    $.on entry, 'click', BlurThumbs.toggle
    Header.menu.addEntry
      el:    entry
      order: 96
      open:  ->
        entry.textContent = if Conf['Blur Thumbnails'] then 'Unblur thumbnails' else 'Blur thumbnails'
        true

  set: (on_) ->
    (if on_ then $.addClass else $.rmClass) doc, 'blur-thumbs'

  toggle: ->
    val = !Conf['Blur Thumbnails']
    Conf['Blur Thumbnails'] = val
    $.set 'Blur Thumbnails', val
    BlurThumbs.set val
