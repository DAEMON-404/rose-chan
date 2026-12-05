// Build first with `make script`, then verify family switching, looks and presets.
var assert = require('assert');
var fs = require('fs');
var vm = require('vm');
var root = {classes: new Set()};
var dark = false;
var writes = {};
var context = vm.createContext({
  doc: root, d: {}, Conf: {}, Main: {}, window: {}, CSS: {},
  $: {
    addClass: function (el) { Array.prototype.slice.call(arguments, 1).forEach(function (c) { el.classes.add(c); }); },
    rmClass: function (el) { Array.prototype.slice.call(arguments, 1).forEach(function (c) { el.classes.delete(c); }); },
    hasClass: function (el, c) { return el.classes.has(c); },
    getOwn: function (obj, key) { return Object.prototype.hasOwnProperty.call(obj, key) ? obj[key] : undefined; },
    set: function (key, value) { writes[key] = value; }, event: function () {}, sync: function () {}
  }
});
vm.runInContext(fs.readFileSync('tmp/config-Config.coffee.js', 'utf8'), context);
vm.runInContext(fs.readFileSync('tmp/General-Theme.coffee.js', 'utf8'), context);
var theme = context.Theme;
context.Conf = Object.assign({}, context.Config.themes);
var conf = context.Conf;
theme.prefersDark = function () { return dark; };
['scrollToTop', 'progress', 'dossier', 'redact', 'home'].forEach(function (name) { theme[name].refresh = function () {}; });

// Fresh install: themes off, dossier look, DM Mono.
assert.strictEqual(theme.current(), 'none');
assert.strictEqual(theme.style(), 'dossier');
assert.strictEqual(theme.font(), 'dm-mono');
theme.apply();
assert(!root.classes.has('rp-theme'));

// Every preset lands on its own variant with exactly one variant class on <html>.
Object.keys(theme.presets).filter(function (name) { return name !== 'off'; }).forEach(function (preset) {
  theme.applyPreset(preset);
  assert.strictEqual(theme.activePreset(), preset);
  var current = theme.current();
  assert(theme.variants.indexOf(current) >= 0, preset + ' sets a known variant');
  assert(root.classes.has('rp-theme'));
  assert(root.classes.has(current));
  assert(root.classes.has('rp-' + theme.style()));
  assert.strictEqual(theme.variants.filter(function (v) { return root.classes.has(v); }).length, 1);
  theme.toggleVariant();
  assert.strictEqual(theme.current(), theme.counterpart(current));
  assert.strictEqual(writes.Theme, theme.current());
  theme.toggleVariant();
  assert.strictEqual(theme.current(), current);
});

// Retro presets: flat layout, compact, full width, no decoration, no motion.
['gruv-retro-dark', 'gruv-retro-light', 'retro-dark', 'retro-dawn', 'yotsuba', 'yotsuba-b'].forEach(function (preset) {
  conf['Card OP'] = conf.Animations = conf['Blur Effects'] = conf['Dossier Header'] = true;
  theme.applyPreset(preset);
  assert.strictEqual(theme.style(), 'retro');
  assert.strictEqual(theme.font(), 'dm-mono');
  assert.strictEqual(conf['Theme Density'], 'compact');
  assert.strictEqual(conf['Theme Width'], 'full');
  ['Card OP', 'Animations', 'Blur Effects', 'Dossier Header', 'Stamps', 'Paper Grain'].forEach(function (key) { assert.strictEqual(conf[key], false); });
  assert(root.classes.has('rp-retro'));
  assert(root.classes.has('rp-square'));
  assert(!root.classes.has('rp-dossier'));
});
assert.strictEqual(theme.dossierOnly.indexOf('Dossier Header') >= 0, true);

// "Auto Theme" follows the OS but never leaves the family.
[
  ['rose-pine', 'rose-pine-dawn', 'rose-pine'],
  ['rose-pine-dawn', 'rose-pine-dawn', 'rose-pine'],
  ['gruvpine', 'gruvpine-light', 'gruvpine'],
  ['gruvpine-light', 'gruvpine-light', 'gruvpine'],
  ['retro-yotsuba', 'retro-yotsuba', 'retro-yotsuba-b'],
  ['retro-yotsuba-b', 'retro-yotsuba', 'retro-yotsuba-b']
].forEach(function (pair) {
  conf.Theme = pair[0]; conf['Auto Theme'] = true;
  dark = false; assert.strictEqual(theme.current(), pair[1]);
  dark = true; assert.strictEqual(theme.current(), pair[2]);
  theme.toggleVariant(); assert.strictEqual(conf['Auto Theme'], false);
  assert.strictEqual(theme.current(), pair[1], 'An explicit toggle flips the resolved OS variant');
});

// The Yotsuba family names its halves rather than calling the blue one dark.
assert.strictEqual(theme.families.yotsuba.darkShort, 'Yotsuba B');
assert.strictEqual(theme.familyOf('retro-yotsuba-b'), theme.families.yotsuba);
assert.strictEqual(theme.isDark('retro-yotsuba-b'), true);

conf.Theme = 'unknown'; assert.strictEqual(theme.current(), 'none');
theme.applyPreset('off');
assert(!root.classes.has('rp-theme'));
assert(!root.classes.has('rp-retro'));
assert(!root.classes.has('rp-font-dm-mono'));
console.log('Theme checks passed: defaults, every preset, retro layout, class cleanup, family-bound light/dark switching, Yotsuba naming, and off.');
