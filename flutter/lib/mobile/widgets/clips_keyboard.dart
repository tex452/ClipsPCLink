import 'dart:async';

import 'package:flutter/material.dart';

import '../../consts.dart';
import '../../models/input_model.dart';
import '../../models/platform_model.dart';

/// ClipsPCLink's full PC keyboard.
///
/// Every key is sent as a USB HID key down / key up in map mode, so the PC
/// receives real scancodes: games such as FFXI see them like a physical
/// keyboard. Keys stay down for as long as a finger is on them.

enum _Kind { key, fn, hide, mouseLeft, mouseRight, scroll, gap }

class _K {
  final String label;
  final int hid;
  final double flex;
  final String? shifted;
  final _Kind kind;
  const _K(this.label, this.hid, {this.flex = 1, this.shifted})
      : kind = _Kind.key;
  const _K.special(this.label, this.kind, {this.flex = 1})
      : hid = 0,
        shifted = null;
}

const _kLCtrl = 0xe0, _kLShift = 0xe1, _kLAlt = 0xe2, _kLWin = 0xe3;
const _kRCtrl = 0xe4, _kRShift = 0xe5, _kRAlt = 0xe6, _kRWin = 0xe7;

bool _isModifier(int hid) => hid >= 0xe0 && hid <= 0xe7;

const List<_K> _topRow = [
  _K('Esc', 0x29),
  _K.special('L hold', _Kind.mouseLeft, flex: 1.4),
  _K.special('R hold', _Kind.mouseRight, flex: 1.4),
  _K.special('scroll', _Kind.scroll, flex: 4),
  _K.special('hide', _Kind.hide, flex: 1.2),
];

const List<List<_K>> _mainPage = [
  [
    _K('`', 0x35, shifted: '~'),
    _K('1', 0x1e, shifted: '!'),
    _K('2', 0x1f, shifted: '@'),
    _K('3', 0x20, shifted: '#'),
    _K('4', 0x21, shifted: '\$'),
    _K('5', 0x22, shifted: '%'),
    _K('6', 0x23, shifted: '^'),
    _K('7', 0x24, shifted: '&'),
    _K('8', 0x25, shifted: '*'),
    _K('9', 0x26, shifted: '('),
    _K('0', 0x27, shifted: ')'),
    _K('-', 0x2d, shifted: '_'),
    _K('=', 0x2e, shifted: '+'),
    _K('⌫', 0x2a, flex: 1.5),
  ],
  [
    _K('Tab', 0x2b, flex: 1.5),
    _K('q', 0x14, shifted: 'Q'),
    _K('w', 0x1a, shifted: 'W'),
    _K('e', 0x08, shifted: 'E'),
    _K('r', 0x15, shifted: 'R'),
    _K('t', 0x17, shifted: 'T'),
    _K('y', 0x1c, shifted: 'Y'),
    _K('u', 0x18, shifted: 'U'),
    _K('i', 0x0c, shifted: 'I'),
    _K('o', 0x12, shifted: 'O'),
    _K('p', 0x13, shifted: 'P'),
    _K('[', 0x2f, shifted: '{'),
    _K(']', 0x30, shifted: '}'),
    _K('\\', 0x31, shifted: '|'),
  ],
  [
    _K('Caps', 0x39, flex: 1.7),
    _K('a', 0x04, shifted: 'A'),
    _K('s', 0x16, shifted: 'S'),
    _K('d', 0x07, shifted: 'D'),
    _K('f', 0x09, shifted: 'F'),
    _K('g', 0x0a, shifted: 'G'),
    _K('h', 0x0b, shifted: 'H'),
    _K('j', 0x0d, shifted: 'J'),
    _K('k', 0x0e, shifted: 'K'),
    _K('l', 0x0f, shifted: 'L'),
    _K(';', 0x33, shifted: ':'),
    _K("'", 0x34, shifted: '"'),
    _K('Enter', 0x28, flex: 2),
  ],
  [
    _K('Shift', _kLShift, flex: 2.2),
    _K('z', 0x1d, shifted: 'Z'),
    _K('x', 0x1b, shifted: 'X'),
    _K('c', 0x06, shifted: 'C'),
    _K('v', 0x19, shifted: 'V'),
    _K('b', 0x05, shifted: 'B'),
    _K('n', 0x11, shifted: 'N'),
    _K('m', 0x10, shifted: 'M'),
    _K(',', 0x36, shifted: '<'),
    _K('.', 0x37, shifted: '>'),
    _K('/', 0x38, shifted: '?'),
    _K('Shift', _kRShift, flex: 2.2),
  ],
  [
    _K.special('Fn', _Kind.fn, flex: 1.2),
    _K('Ctrl', _kLCtrl, flex: 1.2),
    _K('Win', _kLWin, flex: 1.2),
    _K('Alt', _kLAlt, flex: 1.2),
    _K('Space', 0x2c, flex: 5),
    _K('Alt', _kRAlt, flex: 1.2),
    _K('Win', _kRWin, flex: 1.2),
    _K('Menu', 0x65, flex: 1.2),
    _K('Ctrl', _kRCtrl, flex: 1.2),
  ],
];

const List<List<_K>> _fnPage = [
  [
    _K('F1', 0x3a),
    _K('F2', 0x3b),
    _K('F3', 0x3c),
    _K('F4', 0x3d),
    _K.special('', _Kind.gap, flex: 0.3),
    _K('Num', 0x53),
    _K('/', 0x54),
    _K('*', 0x55),
    _K('-', 0x56),
    _K.special('', _Kind.gap, flex: 0.3),
    _K('Ins', 0x49),
    _K('Home', 0x4a),
    _K('PgUp', 0x4b),
  ],
  [
    _K('F5', 0x3e),
    _K('F6', 0x3f),
    _K('F7', 0x40),
    _K('F8', 0x41),
    _K.special('', _Kind.gap, flex: 0.3),
    _K('7', 0x5f),
    _K('8', 0x60),
    _K('9', 0x61),
    _K('+', 0x57),
    _K.special('', _Kind.gap, flex: 0.3),
    _K('Del', 0x4c),
    _K('End', 0x4d),
    _K('PgDn', 0x4e),
  ],
  [
    _K('F9', 0x42),
    _K('F10', 0x43),
    _K('F11', 0x44),
    _K('F12', 0x45),
    _K.special('', _Kind.gap, flex: 0.3),
    _K('4', 0x5c),
    _K('5', 0x5d),
    _K('6', 0x5e),
    _K('Ent', 0x58),
    _K.special('', _Kind.gap, flex: 0.3),
    _K.special('', _Kind.gap),
    _K('↑', 0x52),
    _K.special('', _Kind.gap),
  ],
  [
    _K('PrtSc', 0x46),
    _K('ScrLk', 0x47),
    _K('Pause', 0x48),
    _K('⌫', 0x2a),
    _K.special('', _Kind.gap, flex: 0.3),
    _K('1', 0x59),
    _K('2', 0x5a),
    _K('3', 0x5b),
    _K('0', 0x62),
    _K.special('', _Kind.gap, flex: 0.3),
    _K('←', 0x50),
    _K('↓', 0x51),
    _K('→', 0x4f),
  ],
  [
    _K.special('Fn', _Kind.fn, flex: 1.2),
    _K('Ctrl', _kLCtrl, flex: 1.2),
    _K('Win', _kLWin, flex: 1.2),
    _K('Alt', _kLAlt, flex: 1.2),
    _K('Shift', _kLShift, flex: 1.2),
    _K('Space', 0x2c, flex: 2.5),
    _K('.', 0x63),
    _K('Tab', 0x2b),
    _K('Enter', 0x28, flex: 1.5),
  ],
];

class ClipsKeyboard extends StatefulWidget {
  final InputModel inputModel;
  final VoidCallback onHide;

  const ClipsKeyboard(
      {Key? key, required this.inputModel, required this.onHide})
      : super(key: key);

  @override
  State<ClipsKeyboard> createState() => _ClipsKeyboardState();
}

class _ClipsKeyboardState extends State<ClipsKeyboard> {
  bool _fn = false;
  bool _leftHeld = false;
  bool _rightHeld = false;
  double _scrollAcc = 0;
  final Set<int> _latched = {};
  final Set<int> _pressed = {};
  final Map<int, Timer> _repeat = {};

  @override
  void initState() {
    super.initState();
    _useMapMode();
  }

  Future<void> _useMapMode() async {
    final sessionId = widget.inputModel.sessionId;
    final mode = await bind.sessionGetKeyboardMode(sessionId: sessionId);
    if (mode != kKeyMapMode) {
      await bind.sessionSetKeyboardMode(
          sessionId: sessionId, value: kKeyMapMode);
    }
  }

  @override
  void dispose() {
    for (final t in _repeat.values) {
      t.cancel();
    }
    for (final hid in _pressed) {
      _send(hid, false);
    }
    for (final hid in _latched) {
      _send(hid, false);
    }
    if (_leftHeld) widget.inputModel.tapUp(MouseButtons.left);
    if (_rightHeld) widget.inputModel.tapUp(MouseButtons.right);
    super.dispose();
  }

  void _send(int hid, bool down) =>
      widget.inputModel.newKeyboardMode('', hid, down, false);

  bool get _shiftOn =>
      _latched.contains(_kLShift) || _latched.contains(_kRShift);

  void _keyDown(_K k) {
    if (_isModifier(k.hid)) {
      setState(() {
        if (_latched.remove(k.hid)) {
          _send(k.hid, false);
        } else {
          _latched.add(k.hid);
          _send(k.hid, true);
        }
      });
      return;
    }
    if (!_pressed.add(k.hid)) return;
    _send(k.hid, true);
    _repeat[k.hid]?.cancel();
    _repeat[k.hid] = Timer(const Duration(milliseconds: 500), () {
      _repeat[k.hid] = Timer.periodic(
          const Duration(milliseconds: 50), (_) => _send(k.hid, true));
    });
    setState(() {});
  }

  void _keyUp(_K k) {
    if (_isModifier(k.hid)) return;
    if (!_pressed.remove(k.hid)) return;
    _repeat.remove(k.hid)?.cancel();
    _send(k.hid, false);
    if (_pressed.isEmpty && _latched.isNotEmpty) {
      for (final hid in _latched) {
        _send(hid, false);
      }
      _latched.clear();
    }
    setState(() {});
  }

  void _special(_K k) {
    switch (k.kind) {
      case _Kind.fn:
        setState(() => _fn = !_fn);
        break;
      case _Kind.hide:
        widget.onHide();
        break;
      case _Kind.mouseLeft:
        _leftHeld
            ? widget.inputModel.tapUp(MouseButtons.left)
            : widget.inputModel.tapDown(MouseButtons.left);
        setState(() => _leftHeld = !_leftHeld);
        break;
      case _Kind.mouseRight:
        _rightHeld
            ? widget.inputModel.tapUp(MouseButtons.right)
            : widget.inputModel.tapDown(MouseButtons.right);
        setState(() => _rightHeld = !_rightHeld);
        break;
      default:
        break;
    }
  }

  bool _isActive(_K k) {
    switch (k.kind) {
      case _Kind.key:
        return _latched.contains(k.hid) || _pressed.contains(k.hid);
      case _Kind.fn:
        return _fn;
      case _Kind.mouseLeft:
        return _leftHeld;
      case _Kind.mouseRight:
        return _rightHeld;
      default:
        return false;
    }
  }

  Widget _face(_K k, bool active) {
    final label = (_shiftOn && k.shifted != null) ? k.shifted! : k.label;
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: active ? Colors.blue.shade700 : const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(6),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(label,
            style: const TextStyle(color: Colors.white, fontSize: 20)),
      ),
    );
  }

  Widget _cell(_K k) {
    final flex = (k.flex * 10).round();
    if (k.kind == _Kind.gap) {
      return Expanded(flex: flex, child: const SizedBox.shrink());
    }
    Widget child;
    if (k.kind == _Kind.key) {
      child = Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) => _keyDown(k),
        onPointerUp: (_) => _keyUp(k),
        onPointerCancel: (_) => _keyUp(k),
        child: _face(k, _isActive(k)),
      );
    } else if (k.kind == _Kind.scroll) {
      child = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragUpdate: (d) {
          _scrollAcc += d.delta.dy / 6;
          if (_scrollAcc > 1) {
            widget.inputModel.scroll(1);
            _scrollAcc = 0;
          } else if (_scrollAcc < -1) {
            widget.inputModel.scroll(-1);
            _scrollAcc = 0;
          }
        },
        onVerticalDragEnd: (_) => _scrollAcc = 0,
        child: _face(const _K.special('⇕ scroll ⇕', _Kind.scroll), false),
      );
    } else {
      child = Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) => _special(k),
        child: _face(k, _isActive(k)),
      );
    }
    return Expanded(
        flex: flex, child: Padding(padding: const EdgeInsets.all(2), child: child));
  }

  Widget _row(List<_K> keys) =>
      Expanded(child: Row(children: keys.map(_cell).toList()));

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final height = (size.height * 0.42).clamp(220.0, 380.0).toDouble();
    final rows = _fn ? _fnPage : _mainPage;
    return Container(
      height: height,
      color: Colors.black,
      padding: const EdgeInsets.all(2),
      child: Column(
        children: [_row(_topRow), ...rows.map(_row)],
      ),
    );
  }
}
