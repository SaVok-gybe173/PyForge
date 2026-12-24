from libc.stdint cimport uint32_t, uint16_t


cpdef enum:
    #SDL_KeyCode
    SDLK_UNKNOWN                    = 0

    SDLK_RETURN                     = 0x0D    # '\r'
    SDLK_ESCAPE                     = 0x1B    # '\x1B'
    SDLK_BACKSPACE                  = 0x08    # '\b'
    SDLK_TAB                        = 0x09    # '\t'

    SDLK_SPACE                      = 0x20    # ' '
    SDLK_EXCLAIM                    = 0x21    # '!'
    SDLK_QUOTEDBL                   = 0x22    # '"'
    SDLK_HASH                       = 0x23    # '#'
    SDLK_PERCENT                    = 0x25    # '%'
    SDLK_DOLLAR                     = 0x24    # '$'
    SDLK_AMPERSAND                  = 0x26    # '&'
    SDLK_QUOTE                      = 0x27    # '\''
    SDLK_LEFTPAREN                  = 0x28    # '('
    SDLK_RIGHTPAREN                 = 0x29    # ')'
    SDLK_ASTERISK                   = 0x2A    # '*'
    SDLK_PLUS                       = 0x2B    # '+'
    SDLK_COMMA                      = 0x2C    # ','
    SDLK_MINUS                      = 0x2D    # '-'
    SDLK_PERIOD                     = 0x2E    # '.'
    SDLK_SLASH                      = 0x2F    # '/'

    SDLK_0                          = 0x30    # '0'
    SDLK_1                          = 0x31    # '1'
    SDLK_2                          = 0x32    # '2'
    SDLK_3                          = 0x33    # '3'
    SDLK_4                          = 0x34    # '4'
    SDLK_5                          = 0x35    # '5'
    SDLK_6                          = 0x36    # '6'
    SDLK_7                          = 0x37    # '7'
    SDLK_8                          = 0x38    # '8'
    SDLK_9                          = 0x39    # '9'

    SDLK_COLON                      = 0x3A    # ':'
    SDLK_SEMICOLON                  = 0x3B    # ';'
    SDLK_LESS                       = 0x3C    # '<'
    SDLK_EQUALS                     = 0x3D    # '='
    SDLK_GREATER                    = 0x3E    # '>'
    SDLK_QUESTION                   = 0x3F    # '?'
    SDLK_AT                         = 0x40    # '@'

    SDLK_LEFTBRACKET                = 0x5B    # '['
    SDLK_BACKSLASH                  = 0x5C    # '\\'
    SDLK_RIGHTBRACKET               = 0x5D    # ']'
    SDLK_CARET                      = 0x5E    # '^'
    SDLK_UNDERSCORE                 = 0x5F    # '_'
    SDLK_BACKQUOTE                  = 0x60    # '`'

    SDLK_a                          = 0x61    # 'a'
    SDLK_b                          = 0x62    # 'b'
    SDLK_c                          = 0x63    # 'c'
    SDLK_d                          = 0x64    # 'd'
    SDLK_e                          = 0x65    # 'e'
    SDLK_f                          = 0x66    # 'f'
    SDLK_g                          = 0x67    # 'g'
    SDLK_h                          = 0x68    # 'h'
    SDLK_i                          = 0x69    # 'i'
    SDLK_j                          = 0x6A    # 'j'
    SDLK_k                          = 0x6B    # 'k'
    SDLK_l                          = 0x6C    # 'l'
    SDLK_m                          = 0x6D    # 'm'
    SDLK_n                          = 0x6E    # 'n'
    SDLK_o                          = 0x6F    # 'o'
    SDLK_p                          = 0x70    # 'p'
    SDLK_q                          = 0x71    # 'q'
    SDLK_r                          = 0x72    # 'r'
    SDLK_s                          = 0x73    # 's'
    SDLK_t                          = 0x74    # 't'
    SDLK_u                          = 0x75    # 'u'
    SDLK_v                          = 0x76    # 'v'
    SDLK_w                          = 0x77    # 'w'
    SDLK_x                          = 0x78    # 'x'
    SDLK_y                          = 0x79    # 'y'
    SDLK_z                          = 0x7A    # 'z'

    SDLK_CAPSLOCK                   = 0x40000039    # SDL_SCANCODE_CAPSLOCK=57

    SDLK_F1                         = 0x4000003A    # 58
    SDLK_F2                         = 0x4000003B    # 59
    SDLK_F3                         = 0x4000003C    # 60
    SDLK_F4                         = 0x4000003D    # 61
    SDLK_F5                         = 0x4000003E    # 62
    SDLK_F6                         = 0x4000003F    # 63
    SDLK_F7                         = 0x40000040    # 64
    SDLK_F8                         = 0x40000041    # 65
    SDLK_F9                         = 0x40000042    # 66
    SDLK_F10                        = 0x40000043    # 67
    SDLK_F11                        = 0x40000044    # 68
    SDLK_F12                        = 0x40000045    # 69

    SDLK_PRINTSCREEN                = 0x40000046    # 70
    SDLK_SCROLLLOCK                 = 0x40000047    # 71
    SDLK_PAUSE                      = 0x40000048    # 72
    SDLK_INSERT                     = 0x40000049    # 73
    SDLK_HOME                       = 0x4000004A    # 74
    SDLK_PAGEUP                     = 0x4000004B    # 75
    SDLK_DELETE                     = 0x7F          # '\x7F' — ASCII!
    SDLK_END                        = 0x4000004D    # 77
    SDLK_PAGEDOWN                   = 0x4000004E    # 78
    SDLK_RIGHT                      = 0x4000004F    # 79
    SDLK_LEFT                       = 0x40000050    # 80
    SDLK_DOWN                       = 0x40000051    # 81
    SDLK_UP                         = 0x40000052    # 82

    SDLK_NUMLOCKCLEAR               = 0x40000053    # 83
    SDLK_KP_DIVIDE                  = 0x40000054    # 84
    SDLK_KP_MULTIPLY                = 0x40000055    # 85
    SDLK_KP_MINUS                   = 0x40000056    # 86
    SDLK_KP_PLUS                    = 0x40000057    # 87
    SDLK_KP_ENTER                   = 0x40000058    # 88
    SDLK_KP_1                       = 0x40000059    # 89
    SDLK_KP_2                       = 0x4000005A    # 90
    SDLK_KP_3                       = 0x4000005B    # 91
    SDLK_KP_4                       = 0x4000005C    # 92
    SDLK_KP_5                       = 0x4000005D    # 93
    SDLK_KP_6                       = 0x4000005E    # 94
    SDLK_KP_7                       = 0x4000005F    # 95
    SDLK_KP_8                       = 0x40000060    # 96
    SDLK_KP_9                       = 0x40000061    # 97
    SDLK_KP_0                       = 0x40000062    # 98
    SDLK_KP_PERIOD                  = 0x40000063    # 99

    SDLK_APPLICATION                = 0x40000065    # 101
    SDLK_POWER                      = 0x40000066    # 102
    SDLK_KP_EQUALS                  = 0x40000067    # 103
    SDLK_F13                        = 0x40000068    # 104
    SDLK_F14                        = 0x40000069    # 105
    SDLK_F15                        = 0x4000006A    # 106
    SDLK_F16                        = 0x4000006B    # 107
    SDLK_F17                        = 0x4000006C    # 108
    SDLK_F18                        = 0x4000006D    # 109
    SDLK_F19                        = 0x4000006E    # 110
    SDLK_F20                        = 0x4000006F    # 111
    SDLK_F21                        = 0x40000070    # 112
    SDLK_F22                        = 0x40000071    # 113
    SDLK_F23                        = 0x40000072    # 114
    SDLK_F24                        = 0x40000073    # 115
    SDLK_EXECUTE                    = 0x40000074    # 116
    SDLK_HELP                       = 0x40000075    # 117
    SDLK_MENU                       = 0x40000076    # 118
    SDLK_SELECT                     = 0x40000077    # 119
    SDLK_STOP                       = 0x40000078    # 120
    SDLK_AGAIN                      = 0x40000079    # 121
    SDLK_UNDO                       = 0x4000007A    # 122
    SDLK_CUT                        = 0x4000007B    # 123
    SDLK_COPY                       = 0x4000007C    # 124
    SDLK_PASTE                      = 0x4000007D    # 125
    SDLK_FIND                       = 0x4000007E    # 126
    SDLK_MUTE                       = 0x4000007F    # 127
    SDLK_VOLUMEUP                   = 0x40000080    # 128
    SDLK_VOLUMEDOWN                 = 0x40000081    # 129
    SDLK_KP_COMMA                   = 0x40000085    # 133
    SDLK_KP_EQUALSAS400             = 0x40000086    # 134

    SDLK_ALTERASE                   = 0x40000099    # 153
    SDLK_SYSREQ                     = 0x4000009A    # 154
    SDLK_CANCEL                     = 0x4000009B    # 155
    SDLK_CLEAR                      = 0x4000009C    # 156
    SDLK_PRIOR                      = 0x4000009D    # 157
    SDLK_RETURN2                    = 0x4000009E    # 158
    SDLK_SEPARATOR                  = 0x4000009F    # 159
    SDLK_OUT                        = 0x400000A0    # 160
    SDLK_OPER                       = 0x400000A1    # 161
    SDLK_CLEARAGAIN                 = 0x400000A2    # 162
    SDLK_CRSEL                      = 0x400000A3    # 163
    SDLK_EXSEL                      = 0x400000A4    # 164

    SDLK_KP_00                      = 0x400000B0    # 176
    SDLK_KP_000                     = 0x400000B1    # 177
    SDLK_THOUSANDSSEPARATOR         = 0x400000B2    # 178
    SDLK_DECIMALSEPARATOR           = 0x400000B3    # 179
    SDLK_CURRENCYUNIT               = 0x400000B4    # 180
    SDLK_CURRENCYSUBUNIT            = 0x400000B5    # 181
    SDLK_KP_LEFTPAREN               = 0x400000B6    # 182
    SDLK_KP_RIGHTPAREN              = 0x400000B7    # 183
    SDLK_KP_LEFTBRACE               = 0x400000B8    # 184
    SDLK_KP_RIGHTBRACE              = 0x400000B9    # 185
    SDLK_KP_TAB                     = 0x400000BA    # 186
    SDLK_KP_BACKSPACE               = 0x400000BB    # 187
    SDLK_KP_A                       = 0x400000BC    # 188
    SDLK_KP_B                       = 0x400000BD    # 189
    SDLK_KP_C                       = 0x400000BE    # 190
    SDLK_KP_D                       = 0x400000BF    # 191
    SDLK_KP_E                       = 0x400000C0    # 192
    SDLK_KP_F                       = 0x400000C1    # 193
    SDLK_KP_XOR                     = 0x400000C2    # 194
    SDLK_KP_POWER                   = 0x400000C3    # 195
    SDLK_KP_PERCENT                 = 0x400000C4    # 196
    SDLK_KP_LESS                    = 0x400000C5    # 197
    SDLK_KP_GREATER                 = 0x400000C6    # 198
    SDLK_KP_AMPERSAND               = 0x400000C7    # 199
    SDLK_KP_DBLAMPERSAND            = 0x400000C8    # 200
    SDLK_KP_VERTICALBAR             = 0x400000C9    # 201
    SDLK_KP_DBLVERTICALBAR          = 0x400000CA    # 202
    SDLK_KP_COLON                   = 0x400000CB    # 203
    SDLK_KP_HASH                    = 0x400000CC    # 204
    SDLK_KP_SPACE                   = 0x400000CD    # 205
    SDLK_KP_AT                      = 0x400000CE    # 206
    SDLK_KP_EXCLAM                  = 0x400000CF    # 207
    SDLK_KP_MEMSTORE                = 0x400000D0    # 208
    SDLK_KP_MEMRECALL               = 0x400000D1    # 209
    SDLK_KP_MEMCLEAR                = 0x400000D2    # 210
    SDLK_KP_MEMADD                  = 0x400000D3    # 211
    SDLK_KP_MEMSUBTRACT             = 0x400000D4    # 212
    SDLK_KP_MEMMULTIPLY             = 0x400000D5    # 213
    SDLK_KP_MEMDIVIDE               = 0x400000D6    # 214
    SDLK_KP_PLUSMINUS               = 0x400000D7    # 215
    SDLK_KP_CLEAR                   = 0x400000D8    # 216
    SDLK_KP_CLEARENTRY              = 0x400000D9    # 217
    SDLK_KP_BINARY                  = 0x400000DA    # 218
    SDLK_KP_OCTAL                   = 0x400000DB    # 219
    SDLK_KP_DECIMAL                 = 0x400000DC    # 220
    SDLK_KP_HEXADECIMAL             = 0x400000DD    # 221

    SDLK_LCTRL                      = 0x400000E0    # 224
    SDLK_LSHIFT                     = 0x400000E1    # 225
    SDLK_LALT                       = 0x400000E2    # 226
    SDLK_LGUI                       = 0x400000E3    # 227
    SDLK_RCTRL                      = 0x400000E4    # 228
    SDLK_RSHIFT                     = 0x400000E5    # 229
    SDLK_RALT                       = 0x400000E6    # 230
    SDLK_RGUI                       = 0x400000E7    # 231

    SDLK_MODE                       = 0x40000101    # 257

    SDLK_AUDIONEXT                  = 0x40000102    # 258
    SDLK_AUDIOPREV                  = 0x40000103    # 259
    SDLK_AUDIOSTOP                  = 0x40000104    # 260
    SDLK_AUDIOPLAY                  = 0x40000105    # 261
    SDLK_AUDIOMUTE                  = 0x40000106    # 262
    SDLK_MEDIASELECT                = 0x40000107    # 263
    SDLK_WWW                        = 0x40000108    # 264
    SDLK_MAIL                       = 0x40000109    # 265
    SDLK_CALCULATOR                 = 0x4000010A    # 266
    SDLK_COMPUTER                   = 0x4000010B    # 267
    SDLK_AC_SEARCH                  = 0x4000010C    # 268
    SDLK_AC_HOME                    = 0x4000010D    # 269
    SDLK_AC_BACK                    = 0x4000010E    # 270
    SDLK_AC_FORWARD                 = 0x4000010F    # 271
    SDLK_AC_STOP                    = 0x40000110    # 272
    SDLK_AC_REFRESH                 = 0x40000111    # 273
    SDLK_AC_BOOKMARKS               = 0x40000112    # 274
    SDLK_BRIGHTNESSDOWN             = 0x40000113    # 275
    SDLK_BRIGHTNESSUP               = 0x40000114    # 276
    SDLK_DISPLAYSWITCH              = 0x40000115    # 277
    SDLK_KBDILLUMTOGGLE             = 0x40000116    # 278
    SDLK_KBDILLUMDOWN               = 0x40000117    # 279
    SDLK_KBDILLUMUP                 = 0x40000118    # 280
    SDLK_EJECT                      = 0x40000119    # 281
    SDLK_SLEEP                      = 0x4000011A    # 282
    SDLK_APP1                       = 0x4000011B    # 283
    SDLK_APP2                       = 0x4000011C    # 284

    SDLK_AUDIOREWIND                = 0x4000011D    # 285
    SDLK_AUDIOFASTFORWARD           = 0x4000011E    # 286

    SDLK_SOFTLEFT                   = 0x4000011F    # 287
    SDLK_SOFTRIGHT                  = 0x40000120    # 288
    SDLK_CALL                       = 0x40000121    # 289
    SDLK_ENDCALL                    = 0x40000122    # 290

    # SDL_Keymod
    KMOD_NONE       = 0x0000
    KMOD_LSHIFT     = 0x0001
    KMOD_RSHIFT     = 0x0002
    KMOD_LCTRL      = 0x0040
    KMOD_RCTRL      = 0x0080
    KMOD_LALT       = 0x0100
    KMOD_RALT       = 0x0200
    KMOD_LGUI       = 0x0400
    KMOD_RGUI       = 0x0800
    KMOD_NUM        = 0x1000
    KMOD_CAPS       = 0x2000
    KMOD_MODE       = 0x4000
    KMOD_SCROLL     = 0x8000

    KMOD_CTRL       = 0x00C0    # KMOD_LCTRL | KMOD_RCTRL
    KMOD_SHIFT      = 0x0003    # KMOD_LSHIFT | KMOD_RSHIFT
    KMOD_ALT        = 0x0300    # KMOD_LALT | KMOD_RALT
    KMOD_GUI        = 0x0C00    # KMOD_LGUI | KMOD_RGUI

    KMOD_RESERVED   = 0x8000    # = KMOD_SCROLL


    # SDLK_SCANCODE_MASK = 1<<30 = 0x40000000
    SDLK_SCANCODE_MASK = 0x40000000


cpdef uint32_t SDL_SCANCODE_TO_KEYCODE(uint32_t x)