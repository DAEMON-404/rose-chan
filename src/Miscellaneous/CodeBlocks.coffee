# Tools on [code] blocks: a copy button, a line count and, optionally, a
# numbered gutter. The <pre> itself is left in place (4chan's prettify callback
# finds it by index inside the comment), only wrapped.
CodeBlocks =
  init: ->
    return unless g.VIEW in ['index', 'thread'] and Conf['Code Block Tools']
    Callbacks.Post.push
      name: 'Code Block Tools'
      cb:   @node

  node: ->
    for pre in $$ 'pre.prettyprint', @nodes.comment
      if $.hasClass pre.parentNode, 'code-body'
        # A clone copied the wrapper; rebind its button.
        CodeBlocks.bind pre.parentNode.parentNode, pre
        continue
      CodeBlocks.wrap pre
    return

  wrap: (pre) ->
    block = $.el 'div', className: 'code-block'
    $.extend block, `<%= html(
      '<div class="code-tools">' +
        '<span class="code-lines"></span>' +
        '<a class="code-copy" href="javascript:;" title="Copy this block">Copy</a>' +
      '</div>' +
      '<div class="code-body"></div>'
    ) %>`
    $.before pre, block
    body = $ '.code-body', block
    if Conf['Code Line Numbers']
      $.addClass block, 'numbered'
      $.add body, $.el 'div', className: 'code-gutter', ariaHidden: 'true'
    $.add body, pre
    CodeBlocks.measure block, pre
    CodeBlocks.bind block, pre

  measure: (block, pre) ->
    text = pre.textContent.replace /\n$/, ''
    lines = if text then text.split('\n').length else 1
    $('.code-lines', block).textContent = "#{lines} line#{if lines is 1 then '' else 's'}"
    if (gutter = $ '.code-gutter', block)
      numbers = []
      n = 0
      numbers.push ++n while n < lines
      gutter.textContent = numbers.join '\n'

  bind: (block, pre) ->
    button = $ '.code-copy', block
    return unless button
    $.on button, 'click', -> CodeBlocks.copy pre, button

  copy: (pre, button) ->
    text = pre.textContent
    done = (ok) ->
      button.textContent = if ok then 'Copied' else 'Failed'
      setTimeout (-> button.textContent = 'Copy'), 1400
    if navigator.clipboard?.writeText
      navigator.clipboard.writeText(text).then (-> done true), (-> done CodeBlocks.legacyCopy text)
    else
      done CodeBlocks.legacyCopy text

  legacyCopy: (text) ->
    ta = $.el 'textarea', value: text
    ta.style.cssText = 'position: fixed; left: -9999px;'
    $.add d.body, ta
    ta.select()
    ok = try d.execCommand('copy') catch then false
    $.rm ta
    ok
