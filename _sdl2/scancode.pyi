# https://github.com/libsdl-org/SDL/blob/SDL2/include/SDL_scancode.h

from typing import Final

# Страница использования 0x07
#
# Эти значения взяты со страницы использования 0x07 (страница USB-клавиатуры). 
#


SDL_SCANCODE_UNKNOWN: Final[int] = 0

SDL_SCANCODE_A: Final[int] = 4
SDL_SCANCODE_B: Final[int] = 5
SDL_SCANCODE_C: Final[int] = 6
SDL_SCANCODE_D: Final[int] = 7
SDL_SCANCODE_E: Final[int] = 8
SDL_SCANCODE_F: Final[int] = 9
SDL_SCANCODE_G: Final[int] = 10
SDL_SCANCODE_H: Final[int] = 11
SDL_SCANCODE_I: Final[int] = 12
SDL_SCANCODE_J: Final[int] = 13
SDL_SCANCODE_K: Final[int] = 14
SDL_SCANCODE_L: Final[int] = 15
SDL_SCANCODE_M: Final[int] = 16
SDL_SCANCODE_N: Final[int] = 17
SDL_SCANCODE_O: Final[int] = 18
SDL_SCANCODE_P: Final[int] = 19
SDL_SCANCODE_Q: Final[int] = 20
SDL_SCANCODE_R: Final[int] = 21
SDL_SCANCODE_S: Final[int] = 22
SDL_SCANCODE_T: Final[int] = 23
SDL_SCANCODE_U: Final[int] = 24
SDL_SCANCODE_V: Final[int] = 25
SDL_SCANCODE_W: Final[int] = 26
SDL_SCANCODE_X: Final[int] = 27
SDL_SCANCODE_Y: Final[int] = 28
SDL_SCANCODE_Z: Final[int] = 29

SDL_SCANCODE_1: Final[int] = 30
SDL_SCANCODE_2: Final[int] = 31
SDL_SCANCODE_3: Final[int] = 32
SDL_SCANCODE_4: Final[int] = 33
SDL_SCANCODE_5: Final[int] = 34
SDL_SCANCODE_6: Final[int] = 35
SDL_SCANCODE_7: Final[int] = 36
SDL_SCANCODE_8: Final[int] = 37
SDL_SCANCODE_9: Final[int] = 38
SDL_SCANCODE_0: Final[int] = 39

SDL_SCANCODE_RETURN: Final[int] = 40
SDL_SCANCODE_ESCAPE: Final[int] = 41
SDL_SCANCODE_BACKSPACE: Final[int] = 42
SDL_SCANCODE_TAB: Final[int] = 43
SDL_SCANCODE_SPACE: Final[int] = 44
SDL_SCANCODE_MINUS: Final[int] = 45
SDL_SCANCODE_EQUALS: Final[int] = 46
SDL_SCANCODE_LEFTBRACKET: Final[int] = 47
SDL_SCANCODE_RIGHTBRACKET: Final[int] = 48
SDL_SCANCODE_BACKSLASH: Final[int] = 49 # Расположена слева внизу от клавиши ввода (Return)
                                        # на клавиатурах стандарта ISO и в правом конце
                                        # ряда клавиш QWERTY на клавиатурах стандарта ANSI. 
                                        # При нажатии вводит обратную косую черту (backslash) и
                                        # вертикальную черту (в раскладке для США); обратную
                                        # косую черту и вертикальную черту (в раскладке для Великобритании, Mac);
                                        # символ номера (#) и тильду (в раскладке для Великобритании, Windows);
                                        # знак доллара и знак фунта (в швейцарско-немецкой раскладке);
                                        # символ номера (#) и апостроф (в немецкой раскладке);
                                        # гравис (grave accent) и знак фунта (во французской раскладке, Mac);
                                        # астериск (звездочку) и символ «микро» (во французской раскладке, Windows).

SDL_SCANCODE_NONUSHASH: Final[int] = 50 # В USB-клавиатурах стандарта ISO для этой клавиши используется данный код
                                        #  (вместо кода 49), однако все известные мне
                                        #  операционные системы воспринимают оба этих кода
                                        #  одинаково. Поэтому, если вы занимаетесь реализацией
                                        #  поддержки клавиатуры, вам следует использовать
                                        #  SDL_SCANCODE_BACKSLASH вместо этого кода —
                                        #  за исключением тех редких случаев, когда
                                        #  клавиатура генерирует оба кода, а операционная
                                        #  система различает их. Пользователям же
                                        #  не стоит полагаться на этот код, поскольку
                                        #  SDL практически никогда (а возможно, и вовсе никогда)
                                        #  не будет генерировать его при работе с большинством
                                        #  (или даже всеми?) клавиатур.
SDL_SCANCODE_SEMICOLON: Final[int] = 51
SDL_SCANCODE_APOSTROPHE: Final[int] = 52
SDL_SCANCODE_GRAVE: Final[int] = 53     # Расположен в верхнем левом углу (как на клавиатурах ANSI*, так и на клавиатурах ISO). Создает символы GRAVE ACCENT и
                                        # TILDE в американской раскладке Windows, а также в раскладках ANSI для США и Великобритании
                                        # Mac, GRAVE ACCENT
                                        # и NOT SIGN в британской раскладке Windows, SECTION
                                        # SIGN и PLUS-MINUS SIGN в раскладках Mac для США и Великобритании
                                        # раскладок ISO, SECTION SIGN и
                                        # DEGREE SIGN в швейцарско-немецкой раскладке (Mac:
                                        # только на клавиатурах ISO), CIRCUMFLEX ACCENT и
                                        # DEGREE SIGN в немецкой раскладке (Mac: только на
                                        # клавиатурах ISO), SUPERSCRIPT TWO и TILDE в
                                        # французской раскладке Windows, COMMERCIAL AT и
                                        # NUMBER SIGN в французской раскладке Mac на клавиатурах ISO
                                        # и LESS-THAN SIGN и GREATER-THAN
                                        # SIGN в швейцарско-немецкой, немецкой или французской раскладке Mac
                                        # на клавиатурах ANSI.
SDL_SCANCODE_COMMA: Final[int] = 54
SDL_SCANCODE_PERIOD: Final[int] = 55
SDL_SCANCODE_SLASH: Final[int] = 56
SDL_SCANCODE_CAPSLOCK: Final[int] = 57

SDL_SCANCODE_F1: Final[int] = 58
SDL_SCANCODE_F2: Final[int] = 59
SDL_SCANCODE_F3: Final[int] = 60
SDL_SCANCODE_F4: Final[int] = 61
SDL_SCANCODE_F5: Final[int] = 62
SDL_SCANCODE_F6: Final[int] = 63
SDL_SCANCODE_F7: Final[int] = 64
SDL_SCANCODE_F8: Final[int] = 65
SDL_SCANCODE_F9: Final[int] = 66
SDL_SCANCODE_F10: Final[int] = 67
SDL_SCANCODE_F11: Final[int] = 68
SDL_SCANCODE_F12: Final[int] = 69

SDL_SCANCODE_PRINTSCREEN: Final[int] = 70
SDL_SCANCODE_SCROLLLOCK: Final[int] = 71
SDL_SCANCODE_PAUSE: Final[int] = 72
SDL_SCANCODE_INSERT: Final[int] = 73 #клавиша Insert на ПК; на некоторых клавиатурах Mac она тоже присутствует (но отправляет код 73, а не 117)
SDL_SCANCODE_HOME: Final[int] = 74
SDL_SCANCODE_PAGEUP: Final[int] = 75
SDL_SCANCODE_DELETE: Final[int] = 76
SDL_SCANCODE_END: Final[int] = 77
SDL_SCANCODE_PAGEDOWN: Final[int] = 78
SDL_SCANCODE_RIGHT: Final[int] = 79
SDL_SCANCODE_LEFT: Final[int] = 80
SDL_SCANCODE_DOWN: Final[int] = 81
SDL_SCANCODE_UP: Final[int] = 82

SDL_SCANCODE_NUMLOCKCLEAR: Final[int] = 83 # Num Lock на ПК, Clear на клавиатурах Mac
SDL_SCANCODE_KP_DIVIDE: Final[int] = 84
SDL_SCANCODE_KP_MULTIPLY: Final[int] = 85
SDL_SCANCODE_KP_MINUS: Final[int] = 86
SDL_SCANCODE_KP_PLUS: Final[int] = 87
SDL_SCANCODE_KP_ENTER: Final[int] = 88
SDL_SCANCODE_KP_1: Final[int] = 89
SDL_SCANCODE_KP_2: Final[int] = 90
SDL_SCANCODE_KP_3: Final[int] = 91
SDL_SCANCODE_KP_4: Final[int] = 92
SDL_SCANCODE_KP_5: Final[int] = 93
SDL_SCANCODE_KP_6: Final[int] = 94
SDL_SCANCODE_KP_7: Final[int] = 95
SDL_SCANCODE_KP_8: Final[int] = 96
SDL_SCANCODE_KP_9: Final[int] = 97
SDL_SCANCODE_KP_0: Final[int] = 98
SDL_SCANCODE_KP_PERIOD: Final[int] = 99

SDL_SCANCODE_NONUSBACKSLASH: Final[int] = 100   # Это дополнительная клавиша, которая есть на клавиатурах стандарта ISO
                                                #  (в отличие от стандарта ANSI);
                                                #  она расположена между левой клавишей Shift и клавишей Y.
                                                #  В раскладках для Mac (США или Великобритания) она вводит символы «гравис» (`) и тильду (~),
                                                #  в раскладках для Windows (США или Великобритания) — обратную косую черту (\)
                                                #  и вертикальную черту (|),
                                                #  а в швейцарской немецкой, немецкой или французской
                                                #  раскладках — знаки «меньше» (<)
                                                #  и «больше» (>). */
SDL_SCANCODE_APPLICATION: Final[int] = 101      # контекстное меню Windows, создание
SDL_SCANCODE_POWER: Final[int] = 102            # В документации USB указано, что это флаг состояния,
                                                # а не физическая клавиша — однако на некоторых клавиатурах для Mac
                                                # такая клавиша питания всё же есть.
SDL_SCANCODE_KP_EQUALS: Final[int] = 103
SDL_SCANCODE_F13: Final[int] = 104
SDL_SCANCODE_F14: Final[int] = 105
SDL_SCANCODE_F15: Final[int] = 106
SDL_SCANCODE_F16: Final[int] = 107
SDL_SCANCODE_F17: Final[int] = 108
SDL_SCANCODE_F18: Final[int] = 109
SDL_SCANCODE_F19: Final[int] = 110
SDL_SCANCODE_F20: Final[int] = 111
SDL_SCANCODE_F21: Final[int] = 112
SDL_SCANCODE_F22: Final[int] = 113
SDL_SCANCODE_F23: Final[int] = 114
SDL_SCANCODE_F24: Final[int] = 115
SDL_SCANCODE_EXECUTE: Final[int] = 116
SDL_SCANCODE_HELP: Final[int] = 117 # Единый центр поддержки AL
SDL_SCANCODE_MENU: Final[int] = 118 # Меню (показать меню)
SDL_SCANCODE_SELECT: Final[int] = 119
SDL_SCANCODE_STOP: Final[int] = 120     # AC Stop
SDL_SCANCODE_AGAIN: Final[int] = 121    # AC Redo/Repeat
SDL_SCANCODE_UNDO: Final[int] = 122     # AC Undo
SDL_SCANCODE_CUT: Final[int] = 123      # AC Cut
SDL_SCANCODE_COPY: Final[int] = 124     # AC Copy
SDL_SCANCODE_PASTE: Final[int] = 125    # AC Paste
SDL_SCANCODE_FIND: Final[int] = 126     #  AC Find
SDL_SCANCODE_MUTE: Final[int] = 127
SDL_SCANCODE_VOLUMEUP: Final[int] = 128
SDL_SCANCODE_VOLUMEDOWN: Final[int] = 129 

SDL_SCANCODE_KP_COMMA: Final[int] = 133
SDL_SCANCODE_KP_EQUALSAS400: Final[int] = 134
SDL_SCANCODE_INTERNATIONAL1: Final[int] = 135
SDL_SCANCODE_INTERNATIONAL2: Final[int] = 136
SDL_SCANCODE_INTERNATIONAL3: Final[int] = 137
SDL_SCANCODE_INTERNATIONAL4: Final[int] = 138
SDL_SCANCODE_INTERNATIONAL5: Final[int] = 139
SDL_SCANCODE_INTERNATIONAL6: Final[int] = 140
SDL_SCANCODE_INTERNATIONAL7: Final[int] = 141
SDL_SCANCODE_INTERNATIONAL8: Final[int] = 142
SDL_SCANCODE_INTERNATIONAL9: Final[int] = 143
SDL_SCANCODE_LANG1: Final[int] = 144
SDL_SCANCODE_LANG2: Final[int] = 145
SDL_SCANCODE_LANG3: Final[int] = 146
SDL_SCANCODE_LANG4: Final[int] = 147
SDL_SCANCODE_LANG5: Final[int] = 148
SDL_SCANCODE_LANG6: Final[int] = 149
SDL_SCANCODE_LANG7: Final[int] = 150
SDL_SCANCODE_LANG8: Final[int] = 151
SDL_SCANCODE_LANG9: Final[int] = 152
SDL_SCANCODE_ALTERASE: Final[int] = 153
SDL_SCANCODE_SYSREQ: Final[int] = 154
SDL_SCANCODE_CANCEL: Final[int] = 155
SDL_SCANCODE_CLEAR: Final[int] = 156
SDL_SCANCODE_PRIOR: Final[int] = 157
SDL_SCANCODE_RETURN2: Final[int] = 158
SDL_SCANCODE_SEPARATOR: Final[int] = 159
SDL_SCANCODE_OUT: Final[int] = 160
SDL_SCANCODE_OPER: Final[int] = 161
SDL_SCANCODE_CLEARAGAIN: Final[int] = 162
SDL_SCANCODE_CRSEL: Final[int] = 163
SDL_SCANCODE_EXSEL: Final[int] = 164

SDL_SCANCODE_KP_00: Final[int] = 176
SDL_SCANCODE_KP_000: Final[int] = 177
SDL_SCANCODE_THOUSANDSSEPARATOR: Final[int] = 178
SDL_SCANCODE_DECIMALSEPARATOR: Final[int] = 179
SDL_SCANCODE_CURRENCYUNIT: Final[int] = 180
SDL_SCANCODE_CURRENCYSUBUNIT: Final[int] = 181
SDL_SCANCODE_KP_LEFTPAREN: Final[int] = 182
SDL_SCANCODE_KP_RIGHTPAREN: Final[int] = 183
SDL_SCANCODE_KP_LEFTBRACE: Final[int] = 184
SDL_SCANCODE_KP_RIGHTBRACE: Final[int] = 185
SDL_SCANCODE_KP_TAB: Final[int] = 186
SDL_SCANCODE_KP_BACKSPACE: Final[int] = 187
SDL_SCANCODE_KP_A: Final[int] = 188
SDL_SCANCODE_KP_B: Final[int] = 189
SDL_SCANCODE_KP_C: Final[int] = 190
SDL_SCANCODE_KP_D: Final[int] = 191
SDL_SCANCODE_KP_E: Final[int] = 192
SDL_SCANCODE_KP_F: Final[int] = 193
SDL_SCANCODE_KP_XOR: Final[int] = 194
SDL_SCANCODE_KP_POWER: Final[int] = 195
SDL_SCANCODE_KP_PERCENT: Final[int] = 196
SDL_SCANCODE_KP_LESS: Final[int] = 197
SDL_SCANCODE_KP_GREATER: Final[int] = 198
SDL_SCANCODE_KP_AMPERSAND: Final[int] = 199
SDL_SCANCODE_KP_DBLAMPERSAND: Final[int] = 200
SDL_SCANCODE_KP_VERTICALBAR: Final[int] = 201
SDL_SCANCODE_KP_DBLVERTICALBAR: Final[int] = 202
SDL_SCANCODE_KP_COLON: Final[int] = 203
SDL_SCANCODE_KP_HASH: Final[int] = 204
SDL_SCANCODE_KP_SPACE: Final[int] = 205
SDL_SCANCODE_KP_AT: Final[int] = 206
SDL_SCANCODE_KP_EXCLAM: Final[int] = 207
SDL_SCANCODE_KP_MEMSTORE: Final[int] = 208
SDL_SCANCODE_KP_MEMRECALL: Final[int] = 209
SDL_SCANCODE_KP_MEMCLEAR: Final[int] = 210
SDL_SCANCODE_KP_MEMADD: Final[int] = 211
SDL_SCANCODE_KP_MEMSUBTRACT: Final[int] = 212
SDL_SCANCODE_KP_MEMMULTIPLY: Final[int] = 213
SDL_SCANCODE_KP_MEMDIVIDE: Final[int] = 214
SDL_SCANCODE_KP_PLUSMINUS: Final[int] = 215
SDL_SCANCODE_KP_CLEAR: Final[int] = 216
SDL_SCANCODE_KP_CLEARENTRY: Final[int] = 217
SDL_SCANCODE_KP_BINARY: Final[int] = 218
SDL_SCANCODE_KP_OCTAL: Final[int] = 219
SDL_SCANCODE_KP_DECIMAL: Final[int] = 220
SDL_SCANCODE_KP_HEXADECIMAL: Final[int] = 221

SDL_SCANCODE_LCTRL: Final[int] = 224
SDL_SCANCODE_LSHIFT: Final[int] = 225
SDL_SCANCODE_LALT: Final[int] = 226
SDL_SCANCODE_LGUI: Final[int] = 227
SDL_SCANCODE_RCTRL: Final[int] = 228
SDL_SCANCODE_RSHIFT: Final[int] = 229
SDL_SCANCODE_RALT: Final[int] = 230
SDL_SCANCODE_RGUI: Final[int] = 231
SDL_SCANCODE_MODE: Final[int] = 257

#  \name Страница использования (Usage Page) 0x0C
#
# Эти значения соответствуют странице использования 0x0C (страница потребительских устройств USB — USB Consumer Page). 
# См. https://usb.org/sites/default/files/hut1_2.pdf
#
# В спецификации предусмотрено гораздо больше клавиш, чем можно разместить
# в текущем диапазоне скан-кодов, поэтому выбраны те из них, которые
# наиболее часто встречаются на практике. 
#

SDL_SCANCODE_AUDIONEXT: Final[int] = 258
SDL_SCANCODE_AUDIOPREV: Final[int] = 259
SDL_SCANCODE_AUDIOSTOP: Final[int] = 260
SDL_SCANCODE_AUDIOPLAY: Final[int] = 261
SDL_SCANCODE_AUDIOMUTE: Final[int] = 262
SDL_SCANCODE_MEDIASELECT: Final[int] = 263
SDL_SCANCODE_WWW: Final[int] = 264
SDL_SCANCODE_MAIL: Final[int] = 265
SDL_SCANCODE_CALCULATOR: Final[int] = 266
SDL_SCANCODE_COMPUTER: Final[int] = 267
SDL_SCANCODE_AC_SEARCH: Final[int] = 268
SDL_SCANCODE_AC_HOME: Final[int] = 269
SDL_SCANCODE_AC_BACK: Final[int] = 270
SDL_SCANCODE_AC_FORWARD: Final[int] = 271
SDL_SCANCODE_AC_STOP: Final[int] = 272
SDL_SCANCODE_AC_REFRESH: Final[int] = 273
SDL_SCANCODE_AC_BOOKMARKS: Final[int] = 274

#  \name Клавиши Walther
#
# Это значения, добавленные Кристианом Вальтером (возможно, для клавиатуры Mac). 
#

SDL_SCANCODE_BRIGHTNESSDOWN: Final[int] = 275
SDL_SCANCODE_BRIGHTNESSUP: Final[int] = 276
SDL_SCANCODE_DISPLAYSWITCH: Final[int] = 277
SDL_SCANCODE_KBDILLUMTOGGLE: Final[int] = 278
SDL_SCANCODE_KBDILLUMDOWN: Final[int] = 279
SDL_SCANCODE_KBDILLUMUP: Final[int] = 280
SDL_SCANCODE_EJECT: Final[int] = 281
SDL_SCANCODE_SLEEP: Final[int] = 282
SDL_SCANCODE_APP1: Final[int] = 283
SDL_SCANCODE_APP2: Final[int] = 284

# Добавьте сюда любые другие ключи.

SDL_NUM_SCANCODES: Final[int] = 512