from libc.stdint cimport uint8_t, uint16_t, uint32_t, uint64_t, int16_t, int32_t, int64_t
from .keyboard cimport c_SDL_Keysym, SDL_Keysym
from .syswm cimport c_SDL_SysWMmsg, SDL_SysWMmsg


cdef extern from "SDL_joystick.h":
    ctypedef int32_t c_SDL_JoystickID         "SDL_JoystickID"
    ctypedef int     c_SDL_JoystickPowerLevel "SDL_JoystickPowerLevel"

cdef extern from "SDL_touch.h":
    ctypedef int64_t c_SDL_TouchID  "SDL_TouchID"
    ctypedef int64_t c_SDL_FingerID "SDL_FingerID"

cdef extern from "SDL_gesture.h":
    ctypedef int64_t c_SDL_GestureID "SDL_GestureID"

cdef extern from "SDL_events.h":

    ctypedef struct c_SDL_CommonEvent "SDL_CommonEvent":
        uint32_t type
        uint32_t timestamp

    ctypedef struct c_SDL_DisplayEvent "SDL_DisplayEvent":
        uint32_t type
        uint32_t timestamp
        uint32_t display
        uint8_t  event
        uint8_t  padding1
        uint8_t  padding2
        uint8_t  padding3
        int32_t  data1

    ctypedef struct c_SDL_WindowEvent "SDL_WindowEvent":
        uint32_t type
        uint32_t timestamp
        uint32_t windowID
        uint8_t  event
        uint8_t  padding1
        uint8_t  padding2
        uint8_t  padding3
        int32_t  data1
        int32_t  data2

    ctypedef struct c_SDL_KeyboardEvent "SDL_KeyboardEvent":
        uint32_t type
        uint32_t timestamp
        uint32_t windowID
        uint8_t  state
        uint8_t  repeat
        uint8_t  padding2
        uint8_t  padding3
        c_SDL_Keysym keysym

    ctypedef struct c_SDL_TextEditingEvent "SDL_TextEditingEvent":
        uint32_t type
        uint32_t timestamp
        uint32_t windowID
        char     text[32]
        int32_t  start
        int32_t  length

    ctypedef struct c_SDL_TextEditingExtEvent "SDL_TextEditingExtEvent":
        uint32_t type
        uint32_t timestamp
        uint32_t windowID
        char*    text
        int32_t  start
        int32_t  length

    ctypedef struct c_SDL_TextInputEvent "SDL_TextInputEvent":
        uint32_t type
        uint32_t timestamp
        uint32_t windowID
        char     text[32]

    ctypedef struct c_SDL_MouseMotionEvent "SDL_MouseMotionEvent":
        uint32_t type
        uint32_t timestamp
        uint32_t windowID
        uint32_t which
        uint32_t state
        int32_t  x
        int32_t  y
        int32_t  xrel
        int32_t  yrel

    ctypedef struct c_SDL_MouseButtonEvent "SDL_MouseButtonEvent":
        uint32_t type
        uint32_t timestamp
        uint32_t windowID
        uint32_t which
        uint8_t  button
        uint8_t  state
        uint8_t  clicks
        uint8_t  padding1
        int32_t  x
        int32_t  y

    ctypedef struct c_SDL_MouseWheelEvent "SDL_MouseWheelEvent":
        uint32_t type
        uint32_t timestamp
        uint32_t windowID
        uint32_t which
        int32_t  x
        int32_t  y
        uint32_t direction
        float    preciseX
        float    preciseY
        int32_t  mouseX
        int32_t  mouseY

    ctypedef struct c_SDL_JoyAxisEvent "SDL_JoyAxisEvent":
        uint32_t         type
        uint32_t         timestamp
        c_SDL_JoystickID which
        uint8_t          axis
        uint8_t          padding1
        uint8_t          padding2
        uint8_t          padding3
        int16_t          value
        uint16_t         padding4

    ctypedef struct c_SDL_JoyBallEvent "SDL_JoyBallEvent":
        uint32_t         type
        uint32_t         timestamp
        c_SDL_JoystickID which
        uint8_t          ball
        uint8_t          padding1
        uint8_t          padding2
        uint8_t          padding3
        int16_t          xrel
        int16_t          yrel

    ctypedef struct c_SDL_JoyHatEvent "SDL_JoyHatEvent":
        uint32_t         type
        uint32_t         timestamp
        c_SDL_JoystickID which
        uint8_t          hat
        uint8_t          value
        uint8_t          padding1
        uint8_t          padding2

    ctypedef struct c_SDL_JoyButtonEvent "SDL_JoyButtonEvent":
        uint32_t         type
        uint32_t         timestamp
        c_SDL_JoystickID which
        uint8_t          button
        uint8_t          state
        uint8_t          padding1
        uint8_t          padding2

    ctypedef struct c_SDL_JoyDeviceEvent "SDL_JoyDeviceEvent":
        uint32_t type
        uint32_t timestamp
        int32_t  which

    ctypedef struct c_SDL_JoyBatteryEvent "SDL_JoyBatteryEvent":
        uint32_t                 type
        uint32_t                 timestamp
        c_SDL_JoystickID         which
        c_SDL_JoystickPowerLevel level

    ctypedef struct c_SDL_ControllerAxisEvent "SDL_ControllerAxisEvent":
        uint32_t         type
        uint32_t         timestamp
        c_SDL_JoystickID which
        uint8_t          axis
        uint8_t          padding1
        uint8_t          padding2
        uint8_t          padding3
        int16_t          value
        uint16_t         padding4

    ctypedef struct c_SDL_ControllerButtonEvent "SDL_ControllerButtonEvent":
        uint32_t         type
        uint32_t         timestamp
        c_SDL_JoystickID which
        uint8_t          button
        uint8_t          state
        uint8_t          padding1
        uint8_t          padding2

    ctypedef struct c_SDL_ControllerDeviceEvent "SDL_ControllerDeviceEvent":
        uint32_t type
        uint32_t timestamp
        int32_t  which

    ctypedef struct c_SDL_ControllerTouchpadEvent "SDL_ControllerTouchpadEvent":
        uint32_t         type
        uint32_t         timestamp
        c_SDL_JoystickID which
        int32_t          touchpad
        int32_t          finger
        float            x
        float            y
        float            pressure

    ctypedef struct c_SDL_ControllerSensorEvent "SDL_ControllerSensorEvent":
        uint32_t         type
        uint32_t         timestamp
        c_SDL_JoystickID which
        int32_t          sensor
        float            data[3]
        uint64_t         timestamp_us

    ctypedef struct c_SDL_AudioDeviceEvent "SDL_AudioDeviceEvent":
        uint32_t type
        uint32_t timestamp
        uint32_t which
        uint8_t  iscapture
        uint8_t  padding1
        uint8_t  padding2
        uint8_t  padding3

    ctypedef struct c_SDL_TouchFingerEvent "SDL_TouchFingerEvent":
        uint32_t       type
        uint32_t       timestamp
        c_SDL_TouchID  touchId
        c_SDL_FingerID fingerId
        float          x
        float          y
        float          dx
        float          dy
        float          pressure
        uint32_t       windowID

    ctypedef struct c_SDL_MultiGestureEvent "SDL_MultiGestureEvent":
        uint32_t      type
        uint32_t      timestamp
        c_SDL_TouchID touchId
        float         dTheta
        float         dDist
        float         x
        float         y
        uint16_t      numFingers
        uint16_t      padding

    ctypedef struct c_SDL_DollarGestureEvent "SDL_DollarGestureEvent":
        uint32_t        type
        uint32_t        timestamp
        c_SDL_TouchID   touchId
        c_SDL_GestureID gestureId
        uint32_t        numFingers
        float           error
        float           x
        float           y

    ctypedef struct c_SDL_DropEvent "SDL_DropEvent":
        uint32_t type
        uint32_t timestamp
        char*    file
        uint32_t windowID

    ctypedef struct c_SDL_SensorEvent "SDL_SensorEvent":
        uint32_t type
        uint32_t timestamp
        int32_t  which
        float    data[6]
        uint64_t timestamp_us

    ctypedef struct c_SDL_QuitEvent "SDL_QuitEvent":
        uint32_t type
        uint32_t timestamp

    ctypedef struct c_SDL_UserEvent "SDL_UserEvent":
        uint32_t type
        uint32_t timestamp
        uint32_t windowID
        int32_t  code
        void*    data1
        void*    data2

    ctypedef struct c_SDL_SysWMEvent "SDL_SysWMEvent":
        uint32_t        type
        uint32_t        timestamp
        c_SDL_SysWMmsg* msg

    ctypedef union c_SDL_Event "SDL_Event":
        uint32_t                     type
        c_SDL_CommonEvent            common
        c_SDL_DisplayEvent           display
        c_SDL_WindowEvent            window
        c_SDL_KeyboardEvent          key
        c_SDL_TextEditingEvent       edit
        c_SDL_TextEditingExtEvent    editExt
        c_SDL_TextInputEvent         text
        c_SDL_MouseMotionEvent       motion
        c_SDL_MouseButtonEvent       button
        c_SDL_MouseWheelEvent        wheel
        c_SDL_JoyAxisEvent           jaxis
        c_SDL_JoyBallEvent           jball
        c_SDL_JoyHatEvent            jhat
        c_SDL_JoyButtonEvent         jbutton
        c_SDL_JoyDeviceEvent         jdevice
        c_SDL_JoyBatteryEvent        jbattery
        c_SDL_ControllerAxisEvent    caxis
        c_SDL_ControllerButtonEvent  cbutton
        c_SDL_ControllerDeviceEvent  cdevice
        c_SDL_ControllerTouchpadEvent ctouchpad
        c_SDL_ControllerSensorEvent  csensor
        c_SDL_AudioDeviceEvent       adevice
        c_SDL_SensorEvent            sensor
        c_SDL_QuitEvent              quit
        c_SDL_UserEvent              user
        c_SDL_SysWMEvent             syswm
        c_SDL_TouchFingerEvent       tfinger
        c_SDL_MultiGestureEvent      mgesture
        c_SDL_DollarGestureEvent     dgesture
        c_SDL_DropEvent              drop
        uint8_t                      padding[56]

    void      c_SDL_PumpEvents        "SDL_PumpEvents"        ()
    int       c_SDL_PeepEvents        "SDL_PeepEvents"        (c_SDL_Event *events, int numevents, int action, uint32_t minType, uint32_t maxType)
    int       c_SDL_HasEvent          "SDL_HasEvent"          (uint32_t type)
    int       c_SDL_HasEvents         "SDL_HasEvents"         (uint32_t minType, uint32_t maxType)
    void      c_SDL_FlushEvent        "SDL_FlushEvent"        (uint32_t type)
    void      c_SDL_FlushEvents       "SDL_FlushEvents"       (uint32_t minType, uint32_t maxType)
    int       c_SDL_PollEvent         "SDL_PollEvent"         (c_SDL_Event *event)
    int       c_SDL_WaitEvent         "SDL_WaitEvent"         (c_SDL_Event *event)
    int       c_SDL_WaitEventTimeout  "SDL_WaitEventTimeout"  (c_SDL_Event *event, int timeout)
    int       c_SDL_PushEvent         "SDL_PushEvent"         (c_SDL_Event *event)
    uint8_t   c_SDL_EventState        "SDL_EventState"        (uint32_t type, int state)
    uint32_t  c_SDL_RegisterEvents    "SDL_RegisterEvents"    (int numevents)

cdef enum _EventKind:
    _EVK_NONE        = 0
    _EVK_COMMON      = 1
    _EVK_DISPLAY     = 2
    _EVK_WINDOW      = 3
    _EVK_KEY         = 4
    _EVK_EDIT        = 5
    _EVK_EDIT_EXT    = 6
    _EVK_TEXT        = 7
    _EVK_MOTION      = 8
    _EVK_BUTTON      = 9
    _EVK_WHEEL       = 10
    _EVK_JAXIS       = 11
    _EVK_JBALL       = 12
    _EVK_JHAT        = 13
    _EVK_JBUTTON     = 14
    _EVK_JDEVICE     = 15
    _EVK_JBATTERY    = 16
    _EVK_CAXIS       = 17
    _EVK_CBUTTON     = 18
    _EVK_CDEVICE     = 19
    _EVK_CTOUCHPAD   = 20
    _EVK_CSENSOR     = 21
    _EVK_ADEVICE     = 22
    _EVK_SENSOR      = 23
    _EVK_QUIT        = 24
    _EVK_USER        = 25
    _EVK_SYSWM       = 26
    _EVK_TFINGER     = 27
    _EVK_MGESTURE    = 28
    _EVK_DGESTURE    = 29
    _EVK_DROP        = 30

cpdef enum:
    SDL_RELEASED = 0
    SDL_PRESSED  = 1

    SDL_ADDEVENT  = 0
    SDL_PEEKEVENT = 1
    SDL_GETEVENT  = 2

    SDL_QUERY   = -1
    SDL_IGNORE  = 0
    SDL_DISABLE = 0
    SDL_ENABLE  = 1

    SDL_FIRSTEVENT    = 0
    SDL_QUIT          = 0x100
    SDL_APP_TERMINATING         = 0x101
    SDL_APP_LOWMEMORY           = 0x102
    SDL_APP_WILLENTERBACKGROUND = 0x103
    SDL_APP_DIDENTERBACKGROUND  = 0x104
    SDL_APP_WILLENTERFOREGROUND = 0x105
    SDL_APP_DIDENTERFOREGROUND  = 0x106
    SDL_LOCALECHANGED           = 0x107

    SDL_DISPLAYEVENT   = 0x150
    SDL_WINDOWEVENT    = 0x200
    SDL_SYSWMEVENT     = 0x201

    SDL_KEYDOWN        = 0x300
    SDL_KEYUP          = 0x301
    SDL_TEXTEDITING    = 0x302
    SDL_TEXTINPUT      = 0x303
    SDL_KEYMAPCHANGED  = 0x304
    SDL_TEXTEDITING_EXT = 0x305

    SDL_MOUSEMOTION     = 0x400
    SDL_MOUSEBUTTONDOWN = 0x401
    SDL_MOUSEBUTTONUP   = 0x402
    SDL_MOUSEWHEEL      = 0x403

    SDL_JOYAXISMOTION     = 0x600
    SDL_JOYBALLMOTION     = 0x601
    SDL_JOYHATMOTION      = 0x602
    SDL_JOYBUTTONDOWN     = 0x603
    SDL_JOYBUTTONUP       = 0x604
    SDL_JOYDEVICEADDED    = 0x605
    SDL_JOYDEVICEREMOVED  = 0x606
    SDL_JOYBATTERYUPDATED = 0x607

    SDL_CONTROLLERAXISMOTION         = 0x650
    SDL_CONTROLLERBUTTONDOWN         = 0x651
    SDL_CONTROLLERBUTTONUP           = 0x652
    SDL_CONTROLLERDEVICEADDED        = 0x653
    SDL_CONTROLLERDEVICEREMOVED      = 0x654
    SDL_CONTROLLERDEVICEREMAPPED     = 0x655
    SDL_CONTROLLERTOUCHPADDOWN       = 0x656
    SDL_CONTROLLERTOUCHPADMOTION     = 0x657
    SDL_CONTROLLERTOUCHPADUP         = 0x658
    SDL_CONTROLLERSENSORUPDATE       = 0x659
    SDL_CONTROLLERUPDATECOMPLETE_RESERVED_FOR_SDL3 = 0x65A
    SDL_CONTROLLERSTEAMHANDLEUPDATED = 0x65B

    SDL_FINGERDOWN   = 0x700
    SDL_FINGERUP     = 0x701
    SDL_FINGERMOTION = 0x702

    SDL_DOLLARGESTURE = 0x800
    SDL_DOLLARRECORD  = 0x801
    SDL_MULTIGESTURE  = 0x802

    SDL_CLIPBOARDUPDATE = 0x900

    SDL_DROPFILE     = 0x1000
    SDL_DROPTEXT     = 0x1001
    SDL_DROPBEGIN    = 0x1002
    SDL_DROPCOMPLETE = 0x1003

    SDL_AUDIODEVICEADDED   = 0x1100
    SDL_AUDIODEVICEREMOVED = 0x1101

    SDL_SENSORUPDATE = 0x1200

    SDL_RENDER_TARGETS_RESET = 0x2000
    SDL_RENDER_DEVICE_RESET  = 0x2001

    SDL_POLLSENTINEL = 0x7F00
    SDL_USEREVENT    = 0x8000
    SDL_LASTEVENT = 0xFFFF

    SDL_WINDOWEVENT_NONE            = 0
    SDL_WINDOWEVENT_SHOWN           = 1
    SDL_WINDOWEVENT_HIDDEN          = 2
    SDL_WINDOWEVENT_EXPOSED         = 3
    SDL_WINDOWEVENT_MOVED           = 4
    SDL_WINDOWEVENT_RESIZED         = 5
    SDL_WINDOWEVENT_SIZE_CHANGED    = 6
    SDL_WINDOWEVENT_MINIMIZED       = 7
    SDL_WINDOWEVENT_MAXIMIZED       = 8
    SDL_WINDOWEVENT_RESTORED        = 9
    SDL_WINDOWEVENT_ENTER           = 10
    SDL_WINDOWEVENT_LEAVE           = 11
    SDL_WINDOWEVENT_FOCUS_GAINED    = 12
    SDL_WINDOWEVENT_FOCUS_LOST      = 13
    SDL_WINDOWEVENT_CLOSE           = 14
    SDL_WINDOWEVENT_TAKE_FOCUS      = 15
    SDL_WINDOWEVENT_HIT_TEST        = 16
    SDL_WINDOWEVENT_ICCPROF_CHANGED = 17
    SDL_WINDOWEVENT_DISPLAY_CHANGED = 18

    SDL_DISPLAYEVENT_NONE         = 0
    SDL_DISPLAYEVENT_ORIENTATION  = 1
    SDL_DISPLAYEVENT_CONNECTED    = 2
    SDL_DISPLAYEVENT_DISCONNECTED = 3
    SDL_DISPLAYEVENT_MOVED        = 4

    SDL_ORIENTATION_UNKNOWN           = 0
    SDL_ORIENTATION_LANDSCAPE         = 1
    SDL_ORIENTATION_LANDSCAPE_FLIPPED = 2
    SDL_ORIENTATION_PORTRAIT          = 3
    SDL_ORIENTATION_PORTRAIT_FLIPPED  = 4
 
cdef class SDL_Event:
    cdef c_SDL_Event _ev
    cdef object _cached_view
    cdef int    _cached_kind

cdef class SDL_CommonEvent:
    cdef c_SDL_Event* _parent
    cdef object _owner

cdef class SDL_DisplayEvent:
    cdef c_SDL_Event* _parent
    cdef object _owner

cdef class SDL_WindowEvent:
    cdef c_SDL_Event* _parent
    cdef object _owner

cdef class SDL_KeyboardEvent:
    cdef c_SDL_Event* _parent
    cdef object _owner
    cdef object _keysym_view

cdef class SDL_TextEditingEvent:
    cdef c_SDL_Event* _parent
    cdef object _owner

cdef class SDL_TextEditingExtEvent:
    cdef c_SDL_Event* _parent
    cdef object _owner

cdef class SDL_TextInputEvent:
    cdef c_SDL_Event* _parent
    cdef object _owner

cdef class SDL_MouseMotionEvent:
    cdef c_SDL_Event* _parent
    cdef object _owner

cdef class SDL_MouseButtonEvent:
    cdef c_SDL_Event* _parent
    cdef object _owner

cdef class SDL_MouseWheelEvent:
    cdef c_SDL_Event* _parent
    cdef object _owner

cdef class SDL_JoyAxisEvent:
    cdef c_SDL_Event* _parent
    cdef object _owner

cdef class SDL_JoyBallEvent:
    cdef c_SDL_Event* _parent
    cdef object _owner

cdef class SDL_JoyHatEvent:
    cdef c_SDL_Event* _parent
    cdef object _owner

cdef class SDL_JoyButtonEvent:
    cdef c_SDL_Event* _parent
    cdef object _owner

cdef class SDL_JoyDeviceEvent:
    cdef c_SDL_Event* _parent
    cdef object _owner

cdef class SDL_JoyBatteryEvent:
    cdef c_SDL_Event* _parent
    cdef object _owner

cdef class SDL_ControllerAxisEvent:
    cdef c_SDL_Event* _parent
    cdef object _owner

cdef class SDL_ControllerButtonEvent:
    cdef c_SDL_Event* _parent
    cdef object _owner

cdef class SDL_ControllerDeviceEvent:
    cdef c_SDL_Event* _parent
    cdef object _owner

cdef class SDL_ControllerTouchpadEvent:
    cdef c_SDL_Event* _parent
    cdef object _owner

cdef class SDL_ControllerSensorEvent:
    cdef c_SDL_Event* _parent
    cdef object _owner

cdef class SDL_AudioDeviceEvent:
    cdef c_SDL_Event* _parent
    cdef object _owner

cdef class SDL_SensorEvent:
    cdef c_SDL_Event* _parent
    cdef object _owner

cdef class SDL_QuitEvent:
    cdef c_SDL_Event* _parent
    cdef object _owner

cdef class SDL_UserEvent:
    cdef c_SDL_Event* _parent
    cdef object _owner

cdef class SDL_SysWMEvent:
    cdef c_SDL_Event* _parent
    cdef object _owner
    cdef object _msg_view

cdef class SDL_TouchFingerEvent:
    cdef c_SDL_Event* _parent
    cdef object _owner

cdef class SDL_MultiGestureEvent:
    cdef c_SDL_Event* _parent
    cdef object _owner

cdef class SDL_DollarGestureEvent:
    cdef c_SDL_Event* _parent
    cdef object _owner

cdef class SDL_DropEvent:
    cdef c_SDL_Event* _parent
    cdef object _owner


# Python-visible API
cpdef void     SDL_PumpEvents()
cpdef int      SDL_PollEvent(SDL_Event event)
cpdef int      SDL_WaitEvent(SDL_Event event)
cpdef int      SDL_WaitEventTimeout(SDL_Event event, int timeout)
cpdef int      SDL_PushEvent(SDL_Event event)
cpdef bint     SDL_HasEvent(uint32_t type)
cpdef bint     SDL_HasEvents(uint32_t minType, uint32_t maxType)
cpdef void     SDL_FlushEvent(uint32_t type)
cpdef void     SDL_FlushEvents(uint32_t minType, uint32_t maxType)
cpdef uint8_t  SDL_EventState(uint32_t type, int state)
cpdef uint32_t SDL_RegisterEvents(int numevents)
cpdef list     SDL_PeepEvents(int numevents, int action, uint32_t minType, uint32_t maxType)
cpdef int SDL_PeepEventsAdd(list events_list, int action, uint32_t minType, uint32_t maxType)