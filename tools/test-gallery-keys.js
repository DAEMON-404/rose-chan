// Build first with `make script`; exercise the gallery's actual keyboard handler.
var assert = require('assert');
var fs = require('fs');
var vm = require('vm');
var context = vm.createContext({$: {debounce: function (_, fn) { return fn; }}, Conf: {}});
['tmp/config-Config.coffee.js', 'tmp/Miscellaneous-Keybinds.coffee.js', 'tmp/Images-Gallery.coffee.js'].forEach(function (file) {
  vm.runInContext(fs.readFileSync(file, 'utf8'), context);
});
var gallery = context.Gallery;
var conf = context.Conf;
Object.keys(context.Config.hotkeys).forEach(function (key) { conf[key] = context.Config.hotkeys[key][0]; });
conf['Vim Gallery Keys'] = true;
assert.strictEqual(context.Config.main['Images and Videos']['Vim Gallery Keys'][0], true);
gallery.images = [0, 1, 2].map(function (id) { return {dataset: {id: String(id)}}; });
gallery.nodes = {current: {dataset: {id: '1'}}, vimKeys: {hidden: false}};
var actions = [];
gallery.cb.open = function () { gallery.nodes.current.dataset.id = this.dataset.id; actions.push('open:' + this.dataset.id); };
gallery.cb.close = function () { actions.push('close'); };
gallery.cb.download = function () { actions.push('download'); };
gallery.cb.rotateRight = function () { actions.push('rotate'); };
gallery.cb.toggleSlideshow = function () { actions.push('slideshow'); };
function press(code, options) {
  var event = Object.assign({keyCode: code, target: {isContentEditable: false, closest: function () { return null; }}, preventDefault: function () { this.prevented = true; }, stopPropagation: function () { this.stopped = true; }}, options);
  gallery.cb.keybinds(event);
  return event;
}
[72, 75].forEach(function (code) {
  gallery.nodes.current.dataset.id = '0';
  assert(press(code).prevented); assert.strictEqual(gallery.nodes.current.dataset.id, '2');
});
[74, 76].forEach(function (code) {
  gallery.nodes.current.dataset.id = '2';
  assert(press(code).prevented); assert.strictEqual(gallery.nodes.current.dataset.id, '0');
});
assert(press(81).prevented); assert.strictEqual(actions.pop(), 'close');
assert(press(27).prevented); assert.strictEqual(actions.pop(), 'close');
[37, 39].forEach(function (code) { assert(press(code).prevented); });
conf['Download Gallery Image'] = 'j';
assert(press(74).prevented); assert.strictEqual(actions.pop(), 'download');
conf['Download Gallery Image'] = 'Shift+j';
assert(press(74, {shiftKey: true}).prevented); assert.strictEqual(actions.pop(), 'download');
assert(press(39, {shiftKey: true}).prevented); assert.strictEqual(actions.pop(), 'rotate');
assert(press(39, {ctrlKey: true}).prevented); assert.strictEqual(actions.pop(), 'slideshow');
[72, 74, 75, 76, 81].forEach(function (code) {
  [{ctrlKey: true}, {altKey: true}, {metaKey: true}, {isComposing: true}, {defaultPrevented: true}, {target: {isContentEditable: true}}, {target: {closest: function () { return {}; }}}].forEach(function (options) {
    var count = actions.length;
    assert(!press(code, options).prevented); assert.strictEqual(actions.length, count);
  });
});
conf['Vim Gallery Keys'] = false;
[72, 74, 75, 76, 81].forEach(function (code) { assert(!press(code).prevented); });
assert(press(39).prevented);
gallery.cb.setVimKeys.call({checked: false}); assert.strictEqual(gallery.nodes.vimKeys.hidden, true);
gallery.cb.setVimKeys.call({checked: true}); assert.strictEqual(gallery.nodes.vimKeys.hidden, false);
delete gallery.nodes; assert(!press(39).prevented);
console.log('Gallery checks passed: h/j/k/l navigation and wraparound, q/Esc, arrows, custom bindings, modifiers, typing, composition, opt-out, hint, and closed galleries.');
