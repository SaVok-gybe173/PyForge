from libc.string cimport memset
from libc.stdint cimport uint8_t, uint32_t, int16_t, int32_t
from libc.stddef cimport size_t
from cpython.mem cimport PyMem_Malloc, PyMem_Free

from .error cimport SDL_GetError

cdef class SDL_Event:

    def __cinit__(self, uint32_t event_type=0):
        memset(&self._ev, 0, sizeof(self._ev))
        self._ev.type = event_type
        self._cached_view = None
        self._cached_kind = _EVK_NONE

    @property
    def type(self):
        return self._ev.type
    @type.setter
    def type(self, v):
        self._ev.type = <uint32_t>v

    @property
    def common(self):
        if self._cached_kind == _EVK_COMMON:
            return self._cached_view
        cdef SDL_CommonEvent v = SDL_CommonEvent.__new__(SDL_CommonEvent)
        v._parent = &self._ev; v._owner = self
        self._cached_view = v; self._cached_kind = _EVK_COMMON
        return v

    @property
    def display(self):
        if self._cached_kind == _EVK_DISPLAY:
            return self._cached_view
        cdef SDL_DisplayEvent v = SDL_DisplayEvent.__new__(SDL_DisplayEvent)
        v._parent = &self._ev; v._owner = self
        self._cached_view = v; self._cached_kind = _EVK_DISPLAY
        return v

    @property
    def window(self):
        if self._cached_kind == _EVK_WINDOW:
            return self._cached_view
        cdef SDL_WindowEvent v = SDL_WindowEvent.__new__(SDL_WindowEvent)
        v._parent = &self._ev; v._owner = self
        self._cached_view = v; self._cached_kind = _EVK_WINDOW
        return v

    @property
    def key(self):
        if self._cached_kind == _EVK_KEY:
            return self._cached_view
        cdef SDL_KeyboardEvent v = SDL_KeyboardEvent.__new__(SDL_KeyboardEvent)
        v._parent = &self._ev; v._owner = self; v._keysym_view = None
        self._cached_view = v; self._cached_kind = _EVK_KEY
        return v

    @property
    def edit(self):
        if self._cached_kind == _EVK_EDIT:
            return self._cached_view
        cdef SDL_TextEditingEvent v = SDL_TextEditingEvent.__new__(SDL_TextEditingEvent)
        v._parent = &self._ev; v._owner = self
        self._cached_view = v; self._cached_kind = _EVK_EDIT
        return v

    @property
    def editExt(self):
        if self._cached_kind == _EVK_EDIT_EXT:
            return self._cached_view
        cdef SDL_TextEditingExtEvent v = SDL_TextEditingExtEvent.__new__(SDL_TextEditingExtEvent)
        v._parent = &self._ev; v._owner = self
        self._cached_view = v; self._cached_kind = _EVK_EDIT_EXT
        return v

    @property
    def text(self):
        if self._cached_kind == _EVK_TEXT:
            return self._cached_view
        cdef SDL_TextInputEvent v = SDL_TextInputEvent.__new__(SDL_TextInputEvent)
        v._parent = &self._ev; v._owner = self
        self._cached_view = v; self._cached_kind = _EVK_TEXT
        return v

    @property
    def motion(self):
        if self._cached_kind == _EVK_MOTION:
            return self._cached_view
        cdef SDL_MouseMotionEvent v = SDL_MouseMotionEvent.__new__(SDL_MouseMotionEvent)
        v._parent = &self._ev; v._owner = self
        self._cached_view = v; self._cached_kind = _EVK_MOTION
        return v

    @property
    def button(self):
        if self._cached_kind == _EVK_BUTTON:
            return self._cached_view
        cdef SDL_MouseButtonEvent v = SDL_MouseButtonEvent.__new__(SDL_MouseButtonEvent)
        v._parent = &self._ev; v._owner = self
        self._cached_view = v; self._cached_kind = _EVK_BUTTON
        return v

    @property
    def wheel(self):
        if self._cached_kind == _EVK_WHEEL:
            return self._cached_view
        cdef SDL_MouseWheelEvent v = SDL_MouseWheelEvent.__new__(SDL_MouseWheelEvent)
        v._parent = &self._ev; v._owner = self
        self._cached_view = v; self._cached_kind = _EVK_WHEEL
        return v

    @property
    def jaxis(self):
        if self._cached_kind == _EVK_JAXIS:
            return self._cached_view
        cdef SDL_JoyAxisEvent v = SDL_JoyAxisEvent.__new__(SDL_JoyAxisEvent)
        v._parent = &self._ev; v._owner = self
        self._cached_view = v; self._cached_kind = _EVK_JAXIS
        return v

    @property
    def jball(self):
        if self._cached_kind == _EVK_JBALL:
            return self._cached_view
        cdef SDL_JoyBallEvent v = SDL_JoyBallEvent.__new__(SDL_JoyBallEvent)
        v._parent = &self._ev; v._owner = self
        self._cached_view = v; self._cached_kind = _EVK_JBALL
        return v

    @property
    def jhat(self):
        if self._cached_kind == _EVK_JHAT:
            return self._cached_view
        cdef SDL_JoyHatEvent v = SDL_JoyHatEvent.__new__(SDL_JoyHatEvent)
        v._parent = &self._ev; v._owner = self
        self._cached_view = v; self._cached_kind = _EVK_JHAT
        return v

    @property
    def jbutton(self):
        if self._cached_kind == _EVK_JBUTTON:
            return self._cached_view
        cdef SDL_JoyButtonEvent v = SDL_JoyButtonEvent.__new__(SDL_JoyButtonEvent)
        v._parent = &self._ev; v._owner = self
        self._cached_view = v; self._cached_kind = _EVK_JBUTTON
        return v

    @property
    def jdevice(self):
        if self._cached_kind == _EVK_JDEVICE:
            return self._cached_view
        cdef SDL_JoyDeviceEvent v = SDL_JoyDeviceEvent.__new__(SDL_JoyDeviceEvent)
        v._parent = &self._ev; v._owner = self
        self._cached_view = v; self._cached_kind = _EVK_JDEVICE
        return v

    @property
    def jbattery(self):
        if self._cached_kind == _EVK_JBATTERY:
            return self._cached_view
        cdef SDL_JoyBatteryEvent v = SDL_JoyBatteryEvent.__new__(SDL_JoyBatteryEvent)
        v._parent = &self._ev; v._owner = self
        self._cached_view = v; self._cached_kind = _EVK_JBATTERY
        return v

    @property
    def caxis(self):
        if self._cached_kind == _EVK_CAXIS:
            return self._cached_view
        cdef SDL_ControllerAxisEvent v = SDL_ControllerAxisEvent.__new__(SDL_ControllerAxisEvent)
        v._parent = &self._ev; v._owner = self
        self._cached_view = v; self._cached_kind = _EVK_CAXIS
        return v

    @property
    def cbutton(self):
        if self._cached_kind == _EVK_CBUTTON:
            return self._cached_view
        cdef SDL_ControllerButtonEvent v = SDL_ControllerButtonEvent.__new__(SDL_ControllerButtonEvent)
        v._parent = &self._ev; v._owner = self
        self._cached_view = v; self._cached_kind = _EVK_CBUTTON
        return v

    @property
    def cdevice(self):
        if self._cached_kind == _EVK_CDEVICE:
            return self._cached_view
        cdef SDL_ControllerDeviceEvent v = SDL_ControllerDeviceEvent.__new__(SDL_ControllerDeviceEvent)
        v._parent = &self._ev; v._owner = self
        self._cached_view = v; self._cached_kind = _EVK_CDEVICE
        return v

    @property
    def ctouchpad(self):
        if self._cached_kind == _EVK_CTOUCHPAD:
            return self._cached_view
        cdef SDL_ControllerTouchpadEvent v = SDL_ControllerTouchpadEvent.__new__(SDL_ControllerTouchpadEvent)
        v._parent = &self._ev; v._owner = self
        self._cached_view = v; self._cached_kind = _EVK_CTOUCHPAD
        return v

    @property
    def csensor(self):
        if self._cached_kind == _EVK_CSENSOR:
            return self._cached_view
        cdef SDL_ControllerSensorEvent v = SDL_ControllerSensorEvent.__new__(SDL_ControllerSensorEvent)
        v._parent = &self._ev; v._owner = self
        self._cached_view = v; self._cached_kind = _EVK_CSENSOR
        return v

    @property
    def adevice(self):
        if self._cached_kind == _EVK_ADEVICE:
            return self._cached_view
        cdef SDL_AudioDeviceEvent v = SDL_AudioDeviceEvent.__new__(SDL_AudioDeviceEvent)
        v._parent = &self._ev; v._owner = self
        self._cached_view = v; self._cached_kind = _EVK_ADEVICE
        return v

    @property
    def sensor(self):
        if self._cached_kind == _EVK_SENSOR:
            return self._cached_view
        cdef SDL_SensorEvent v = SDL_SensorEvent.__new__(SDL_SensorEvent)
        v._parent = &self._ev; v._owner = self
        self._cached_view = v; self._cached_kind = _EVK_SENSOR
        return v

    @property
    def quit(self):
        if self._cached_kind == _EVK_QUIT:
            return self._cached_view
        cdef SDL_QuitEvent v = SDL_QuitEvent.__new__(SDL_QuitEvent)
        v._parent = &self._ev; v._owner = self
        self._cached_view = v; self._cached_kind = _EVK_QUIT
        return v

    @property
    def user(self):
        if self._cached_kind == _EVK_USER:
            return self._cached_view
        cdef SDL_UserEvent v = SDL_UserEvent.__new__(SDL_UserEvent)
        v._parent = &self._ev; v._owner = self
        self._cached_view = v; self._cached_kind = _EVK_USER
        return v

    @property
    def syswm(self):
        if self._cached_kind == _EVK_SYSWM:
            return self._cached_view
        cdef SDL_SysWMEvent v = SDL_SysWMEvent.__new__(SDL_SysWMEvent)
        v._parent = &self._ev; v._owner = self; v._msg_view = None
        self._cached_view = v; self._cached_kind = _EVK_SYSWM
        return v

    @property
    def tfinger(self):
        if self._cached_kind == _EVK_TFINGER:
            return self._cached_view
        cdef SDL_TouchFingerEvent v = SDL_TouchFingerEvent.__new__(SDL_TouchFingerEvent)
        v._parent = &self._ev; v._owner = self
        self._cached_view = v; self._cached_kind = _EVK_TFINGER
        return v

    @property
    def mgesture(self):
        if self._cached_kind == _EVK_MGESTURE:
            return self._cached_view
        cdef SDL_MultiGestureEvent v = SDL_MultiGestureEvent.__new__(SDL_MultiGestureEvent)
        v._parent = &self._ev; v._owner = self
        self._cached_view = v; self._cached_kind = _EVK_MGESTURE
        return v

    @property
    def dgesture(self):
        if self._cached_kind == _EVK_DGESTURE:
            return self._cached_view
        cdef SDL_DollarGestureEvent v = SDL_DollarGestureEvent.__new__(SDL_DollarGestureEvent)
        v._parent = &self._ev; v._owner = self
        self._cached_view = v; self._cached_kind = _EVK_DGESTURE
        return v

    @property
    def drop(self):
        if self._cached_kind == _EVK_DROP:
            return self._cached_view
        cdef SDL_DropEvent v = SDL_DropEvent.__new__(SDL_DropEvent)
        v._parent = &self._ev; v._owner = self
        self._cached_view = v; self._cached_kind = _EVK_DROP
        return v

    def __repr__(self):
        return f"SDL_Event(type=0x{self._ev.type:x})"


cdef class SDL_CommonEvent:
    def __init__(self): raise TypeError("view: use SDL_Event().common")
    @property
    def type(self): return self._parent.common.type
    @property
    def timestamp(self): return self._parent.common.timestamp


cdef class SDL_DisplayEvent:
    def __init__(self): raise TypeError("view: use SDL_Event().display")
    @property
    def type(self): return self._parent.display.type
    @property
    def timestamp(self): return self._parent.display.timestamp
    @property
    def display(self): return self._parent.display.display
    @property
    def event(self): return self._parent.display.event
    @property
    def data1(self): return self._parent.display.data1


cdef class SDL_WindowEvent:
    def __init__(self): raise TypeError("view")

    @property
    def type(self): return self._parent.window.type
    @type.setter
    def type(self, v): self._parent.window.type = <uint32_t>v

    @property
    def timestamp(self): return self._parent.window.timestamp
    @timestamp.setter
    def timestamp(self, v): self._parent.window.timestamp = <uint32_t>v

    @property
    def windowID(self): return self._parent.window.windowID
    @windowID.setter
    def windowID(self, v): self._parent.window.windowID = <uint32_t>v

    @property
    def event(self): return self._parent.window.event
    @event.setter
    def event(self, v): self._parent.window.event = <uint8_t>v

    @property
    def data1(self): return self._parent.window.data1
    @data1.setter
    def data1(self, v): self._parent.window.data1 = <int32_t>v

    @property
    def data2(self): return self._parent.window.data2
    @data2.setter
    def data2(self, v): self._parent.window.data2 = <int32_t>v


cdef class SDL_KeyboardEvent:
    def __init__(self): raise TypeError("view: use SDL_Event().key")

    @property
    def type(self): return self._parent.key.type
    @property
    def timestamp(self): return self._parent.key.timestamp
    @property
    def windowID(self): return self._parent.key.windowID
    @property
    def state(self): return self._parent.key.state
    @property
    def repeat(self): return self._parent.key.repeat

    @property
    def keysym(self):
        """SDL_Keysym — view на event.key.keysym (кэшируется)."""
        cdef SDL_Keysym k
        if self._keysym_view is None:
            k = SDL_Keysym.__new__(SDL_Keysym)
            k._parent = &self._parent.key.keysym
            k._owner = self._owner
            self._keysym_view = k
        else:
            k = self._keysym_view
        return k


cdef class SDL_TextEditingEvent:
    def __init__(self): raise TypeError("view")
    @property
    def type(self): return self._parent.edit.type
    @property
    def timestamp(self): return self._parent.edit.timestamp
    @property
    def windowID(self): return self._parent.edit.windowID
    @property
    def text(self):
        cdef char* p = self._parent.edit.text
        return p.decode('utf-8', 'replace')
    @property
    def start(self): return self._parent.edit.start
    @property
    def length(self): return self._parent.edit.length


cdef class SDL_TextEditingExtEvent:
    def __init__(self): raise TypeError("view")
    @property
    def type(self): return self._parent.editExt.type
    @property
    def timestamp(self): return self._parent.editExt.timestamp
    @property
    def windowID(self): return self._parent.editExt.windowID
    @property
    def text(self):
        cdef char* p = self._parent.editExt.text
        if p == NULL: return ""
        return p.decode('utf-8', 'replace')
    @property
    def start(self): return self._parent.editExt.start
    @property
    def length(self): return self._parent.editExt.length


cdef class SDL_TextInputEvent:
    def __init__(self): raise TypeError("view")
    @property
    def type(self): return self._parent.text.type
    @property
    def timestamp(self): return self._parent.text.timestamp
    @property
    def windowID(self): return self._parent.text.windowID
    @property
    def text(self):
        cdef char* p = self._parent.text.text
        return p.decode('utf-8', 'replace')


cdef class SDL_MouseMotionEvent:
    def __init__(self): raise TypeError("view: use SDL_Event().motion")

    @property
    def type(self): return self._parent.motion.type
    @type.setter
    def type(self, v): self._parent.motion.type = <uint32_t>v

    @property
    def timestamp(self): return self._parent.motion.timestamp
    @timestamp.setter
    def timestamp(self, v): self._parent.motion.timestamp = <uint32_t>v

    @property
    def windowID(self): return self._parent.motion.windowID
    @windowID.setter
    def windowID(self, v): self._parent.motion.windowID = <uint32_t>v

    @property
    def which(self): return self._parent.motion.which
    @which.setter
    def which(self, v): self._parent.motion.which = <uint32_t>v

    @property
    def state(self): return self._parent.motion.state
    @state.setter
    def state(self, v): self._parent.motion.state = <uint32_t>v

    @property
    def x(self): return self._parent.motion.x
    @x.setter
    def x(self, v): self._parent.motion.x = <int32_t>v

    @property
    def y(self): return self._parent.motion.y
    @y.setter
    def y(self, v): self._parent.motion.y = <int32_t>v

    @property
    def xrel(self): return self._parent.motion.xrel
    @xrel.setter
    def xrel(self, v): self._parent.motion.xrel = <int32_t>v

    @property
    def yrel(self): return self._parent.motion.yrel
    @yrel.setter
    def yrel(self, v): self._parent.motion.yrel = <int32_t>v


cdef class SDL_MouseButtonEvent:
    def __init__(self): raise TypeError("view")

    @property
    def type(self): return self._parent.button.type
    @type.setter
    def type(self, v): self._parent.button.type = <uint32_t>v

    @property
    def timestamp(self): return self._parent.button.timestamp
    @timestamp.setter
    def timestamp(self, v): self._parent.button.timestamp = <uint32_t>v

    @property
    def windowID(self): return self._parent.button.windowID
    @windowID.setter
    def windowID(self, v): self._parent.button.windowID = <uint32_t>v

    @property
    def which(self): return self._parent.button.which
    @which.setter
    def which(self, v): self._parent.button.which = <uint32_t>v

    @property
    def button(self): return self._parent.button.button
    @button.setter
    def button(self, v): self._parent.button.button = <uint8_t>v

    @property
    def state(self): return self._parent.button.state
    @state.setter
    def state(self, v): self._parent.button.state = <uint8_t>v

    @property
    def clicks(self): return self._parent.button.clicks
    @clicks.setter
    def clicks(self, v): self._parent.button.clicks = <uint8_t>v

    @property
    def x(self): return self._parent.button.x
    @x.setter
    def x(self, v): self._parent.button.x = <int32_t>v

    @property
    def y(self): return self._parent.button.y
    @y.setter
    def y(self, v): self._parent.button.y = <int32_t>v


cdef class SDL_MouseWheelEvent:
    def __init__(self): raise TypeError("view")

    @property
    def type(self): return self._parent.wheel.type
    @type.setter
    def type(self, v): self._parent.wheel.type = <uint32_t>v

    @property
    def timestamp(self): return self._parent.wheel.timestamp
    @timestamp.setter
    def timestamp(self, v): self._parent.wheel.timestamp = <uint32_t>v

    @property
    def windowID(self): return self._parent.wheel.windowID
    @windowID.setter
    def windowID(self, v): self._parent.wheel.windowID = <uint32_t>v

    @property
    def which(self): return self._parent.wheel.which
    @which.setter
    def which(self, v): self._parent.wheel.which = <uint32_t>v

    @property
    def x(self): return self._parent.wheel.x
    @x.setter
    def x(self, v): self._parent.wheel.x = <int32_t>v

    @property
    def y(self): return self._parent.wheel.y
    @y.setter
    def y(self, v): self._parent.wheel.y = <int32_t>v

    @property
    def direction(self): return self._parent.wheel.direction
    @direction.setter
    def direction(self, v): self._parent.wheel.direction = <uint32_t>v

    @property
    def preciseX(self): return self._parent.wheel.preciseX
    @preciseX.setter
    def preciseX(self, v): self._parent.wheel.preciseX = <float>v

    @property
    def preciseY(self): return self._parent.wheel.preciseY
    @preciseY.setter
    def preciseY(self, v): self._parent.wheel.preciseY = <float>v

    @property
    def mouseX(self): return self._parent.wheel.mouseX
    @mouseX.setter
    def mouseX(self, v): self._parent.wheel.mouseX = <int32_t>v

    @property
    def mouseY(self): return self._parent.wheel.mouseY
    @mouseY.setter
    def mouseY(self, v): self._parent.wheel.mouseY = <int32_t>v


cdef class SDL_JoyAxisEvent:
    def __init__(self): raise TypeError("view")
    @property
    def type(self): return self._parent.jaxis.type
    @property
    def timestamp(self): return self._parent.jaxis.timestamp
    @property
    def which(self): return self._parent.jaxis.which
    @property
    def axis(self): return self._parent.jaxis.axis
    @property
    def value(self): return self._parent.jaxis.value


cdef class SDL_JoyBallEvent:
    def __init__(self): raise TypeError("view")
    @property
    def type(self): return self._parent.jball.type
    @property
    def timestamp(self): return self._parent.jball.timestamp
    @property
    def which(self): return self._parent.jball.which
    @property
    def ball(self): return self._parent.jball.ball
    @property
    def xrel(self): return self._parent.jball.xrel
    @property
    def yrel(self): return self._parent.jball.yrel


cdef class SDL_JoyHatEvent:
    def __init__(self): raise TypeError("view")
    @property
    def type(self): return self._parent.jhat.type
    @property
    def timestamp(self): return self._parent.jhat.timestamp
    @property
    def which(self): return self._parent.jhat.which
    @property
    def hat(self): return self._parent.jhat.hat
    @property
    def value(self): return self._parent.jhat.value


cdef class SDL_JoyButtonEvent:
    def __init__(self): raise TypeError("view")
    @property
    def type(self): return self._parent.jbutton.type
    @property
    def timestamp(self): return self._parent.jbutton.timestamp
    @property
    def which(self): return self._parent.jbutton.which
    @property
    def button(self): return self._parent.jbutton.button
    @property
    def state(self): return self._parent.jbutton.state


cdef class SDL_JoyDeviceEvent:
    def __init__(self): raise TypeError("view")
    @property
    def type(self): return self._parent.jdevice.type
    @property
    def timestamp(self): return self._parent.jdevice.timestamp
    @property
    def which(self): return self._parent.jdevice.which


cdef class SDL_JoyBatteryEvent:
    def __init__(self): raise TypeError("view")
    @property
    def type(self): return self._parent.jbattery.type
    @property
    def timestamp(self): return self._parent.jbattery.timestamp
    @property
    def which(self): return self._parent.jbattery.which
    @property
    def level(self): return self._parent.jbattery.level


cdef class SDL_ControllerAxisEvent:
    def __init__(self): raise TypeError("view")
    @property
    def type(self): return self._parent.caxis.type
    @property
    def timestamp(self): return self._parent.caxis.timestamp
    @property
    def which(self): return self._parent.caxis.which
    @property
    def axis(self): return self._parent.caxis.axis
    @property
    def value(self): return self._parent.caxis.value


cdef class SDL_ControllerButtonEvent:
    def __init__(self): raise TypeError("view")
    @property
    def type(self): return self._parent.cbutton.type
    @property
    def timestamp(self): return self._parent.cbutton.timestamp
    @property
    def which(self): return self._parent.cbutton.which
    @property
    def button(self): return self._parent.cbutton.button
    @property
    def state(self): return self._parent.cbutton.state


cdef class SDL_ControllerDeviceEvent:
    def __init__(self): raise TypeError("view")
    @property
    def type(self): return self._parent.cdevice.type
    @property
    def timestamp(self): return self._parent.cdevice.timestamp
    @property
    def which(self): return self._parent.cdevice.which


cdef class SDL_ControllerTouchpadEvent:
    def __init__(self): raise TypeError("view")
    @property
    def type(self): return self._parent.ctouchpad.type
    @property
    def timestamp(self): return self._parent.ctouchpad.timestamp
    @property
    def which(self): return self._parent.ctouchpad.which
    @property
    def touchpad(self): return self._parent.ctouchpad.touchpad
    @property
    def finger(self): return self._parent.ctouchpad.finger
    @property
    def x(self): return self._parent.ctouchpad.x
    @property
    def y(self): return self._parent.ctouchpad.y
    @property
    def pressure(self): return self._parent.ctouchpad.pressure


cdef class SDL_ControllerSensorEvent:
    def __init__(self): raise TypeError("view")
    @property
    def type(self): return self._parent.csensor.type
    @property
    def timestamp(self): return self._parent.csensor.timestamp
    @property
    def which(self): return self._parent.csensor.which
    @property
    def sensor(self): return self._parent.csensor.sensor
    @property
    def data(self):
        return (self._parent.csensor.data[0],
                self._parent.csensor.data[1],
                self._parent.csensor.data[2])
    @property
    def timestamp_us(self): return self._parent.csensor.timestamp_us


cdef class SDL_AudioDeviceEvent:
    def __init__(self): raise TypeError("view")
    @property
    def type(self): return self._parent.adevice.type
    @property
    def timestamp(self): return self._parent.adevice.timestamp
    @property
    def which(self): return self._parent.adevice.which
    @property
    def iscapture(self): return self._parent.adevice.iscapture != 0


cdef class SDL_SensorEvent:
    def __init__(self): raise TypeError("view")
    @property
    def type(self): return self._parent.sensor.type
    @property
    def timestamp(self): return self._parent.sensor.timestamp
    @property
    def which(self): return self._parent.sensor.which
    @property
    def data(self):
        return (self._parent.sensor.data[0],
                self._parent.sensor.data[1],
                self._parent.sensor.data[2],
                self._parent.sensor.data[3],
                self._parent.sensor.data[4],
                self._parent.sensor.data[5])
    @property
    def timestamp_us(self): return self._parent.sensor.timestamp_us


cdef class SDL_QuitEvent:
    def __init__(self): raise TypeError("view")
    @property
    def type(self): return self._parent.quit.type
    @property
    def timestamp(self): return self._parent.quit.timestamp


cdef class SDL_UserEvent:
    def __init__(self): raise TypeError("view")
    @property
    def type(self): return self._parent.user.type
    @type.setter
    def type(self, v): self._parent.user.type = <uint32_t>v
    @property
    def timestamp(self): return self._parent.user.timestamp
    @timestamp.setter
    def timestamp(self, v): self._parent.user.timestamp = <uint32_t>v
    @property
    def windowID(self): return self._parent.user.windowID
    @windowID.setter
    def windowID(self, v): self._parent.user.windowID = <uint32_t>v
    @property
    def code(self): return self._parent.user.code
    @code.setter
    def code(self, v): self._parent.user.code = <int32_t>v
    @property
    def data1(self): return <size_t>self._parent.user.data1
    @data1.setter
    def data1(self, v):
        if v is None: self._parent.user.data1 = NULL
        else: self._parent.user.data1 = <void*><size_t>int(v)
    @property
    def data2(self): return <size_t>self._parent.user.data2
    @data2.setter
    def data2(self, v):
        if v is None: self._parent.user.data2 = NULL
        else: self._parent.user.data2 = <void*><size_t>int(v)


cdef class SDL_SysWMEvent:
    def __init__(self): raise TypeError("view: use SDL_Event().syswm")

    @property
    def type(self): return self._parent.syswm.type
    @property
    def timestamp(self): return self._parent.syswm.timestamp

    @property
    def msg(self):
        """SDL_SysWMmsg или None (кэшируется)."""
        if self._parent.syswm.msg == NULL:
            return None
        
        cdef SDL_SysWMmsg m
        if self._msg_view is None:
            m = SDL_SysWMmsg.__new__(SDL_SysWMmsg)
            m._parent = self._parent.syswm.msg
            m._owner = self._owner
            self._msg_view = m
        else:
            m = self._msg_view
        return m


cdef class SDL_TouchFingerEvent:
    def __init__(self): raise TypeError("view")

    @property
    def type(self): return self._parent.tfinger.type
    @type.setter
    def type(self, v): self._parent.tfinger.type = <uint32_t>v

    @property
    def timestamp(self): return self._parent.tfinger.timestamp
    @timestamp.setter
    def timestamp(self, v): self._parent.tfinger.timestamp = <uint32_t>v

    @property
    def touchId(self): return self._parent.tfinger.touchId
    @touchId.setter
    def touchId(self, v): self._parent.tfinger.touchId = <int64_t>v

    @property
    def fingerId(self): return self._parent.tfinger.fingerId
    @fingerId.setter
    def fingerId(self, v): self._parent.tfinger.fingerId = <int64_t>v

    @property
    def x(self): return self._parent.tfinger.x
    @x.setter
    def x(self, v): self._parent.tfinger.x = <float>v

    @property
    def y(self): return self._parent.tfinger.y
    @y.setter
    def y(self, v): self._parent.tfinger.y = <float>v

    @property
    def dx(self): return self._parent.tfinger.dx
    @dx.setter
    def dx(self, v): self._parent.tfinger.dx = <float>v

    @property
    def dy(self): return self._parent.tfinger.dy
    @dy.setter
    def dy(self, v): self._parent.tfinger.dy = <float>v

    @property
    def pressure(self): return self._parent.tfinger.pressure
    @pressure.setter
    def pressure(self, v): self._parent.tfinger.pressure = <float>v

    @property
    def windowID(self): return self._parent.tfinger.windowID
    @windowID.setter
    def windowID(self, v): self._parent.tfinger.windowID = <uint32_t>v

cdef class SDL_MultiGestureEvent:
    def __init__(self): raise TypeError("view")
    @property
    def type(self): return self._parent.mgesture.type
    @property
    def timestamp(self): return self._parent.mgesture.timestamp
    @property
    def touchId(self): return self._parent.mgesture.touchId
    @property
    def dTheta(self): return self._parent.mgesture.dTheta
    @property
    def dDist(self): return self._parent.mgesture.dDist
    @property
    def x(self): return self._parent.mgesture.x
    @property
    def y(self): return self._parent.mgesture.y
    @property
    def numFingers(self): return self._parent.mgesture.numFingers


cdef class SDL_DollarGestureEvent:
    def __init__(self): raise TypeError("view")
    @property
    def type(self): return self._parent.dgesture.type
    @property
    def timestamp(self): return self._parent.dgesture.timestamp
    @property
    def touchId(self): return self._parent.dgesture.touchId
    @property
    def gestureId(self): return self._parent.dgesture.gestureId
    @property
    def numFingers(self): return self._parent.dgesture.numFingers
    @property
    def error(self): return self._parent.dgesture.error
    @property
    def x(self): return self._parent.dgesture.x
    @property
    def y(self): return self._parent.dgesture.y


cdef class SDL_DropEvent:
    def __init__(self): raise TypeError("view")
    @property
    def type(self): return self._parent.drop.type
    @property
    def timestamp(self): return self._parent.drop.timestamp
    @property
    def file(self):
        if self._parent.drop.file == NULL:
            return None
        return self._parent.drop.file.decode('utf-8', 'replace')
    @property
    def windowID(self): return self._parent.drop.windowID


cpdef void SDL_PumpEvents():
    c_SDL_PumpEvents()

cpdef int SDL_PollEvent(SDL_Event event):
    return c_SDL_PollEvent(&event._ev)

cpdef int SDL_WaitEvent(SDL_Event event):
    return c_SDL_WaitEvent(&event._ev)

cpdef int SDL_WaitEventTimeout(SDL_Event event, int timeout):
    return c_SDL_WaitEventTimeout(&event._ev, timeout)

cpdef int SDL_PushEvent(SDL_Event event):
    return c_SDL_PushEvent(&event._ev)

cpdef bint SDL_HasEvent(uint32_t type):
    return c_SDL_HasEvent(type) != 0

cpdef bint SDL_HasEvents(uint32_t minType, uint32_t maxType):
    return c_SDL_HasEvents(minType, maxType) != 0

cpdef void SDL_FlushEvent(uint32_t type):
    c_SDL_FlushEvent(type)

cpdef void SDL_FlushEvents(uint32_t minType, uint32_t maxType):
    c_SDL_FlushEvents(minType, maxType)

cpdef uint8_t SDL_EventState(uint32_t type, int state):
    return c_SDL_EventState(type, state)

cpdef uint32_t SDL_RegisterEvents(int numevents):
    return c_SDL_RegisterEvents(numevents)

cpdef list SDL_PeepEvents(int numevents, int action, uint32_t minType, uint32_t maxType):
    cdef c_SDL_Event* arr = <c_SDL_Event*>PyMem_Malloc(numevents * sizeof(c_SDL_Event))
    if arr == NULL:
        raise MemoryError()
    cdef int n, i
    cdef SDL_Event e
    try:
        n = c_SDL_PeepEvents(arr, numevents, action, minType, maxType)
        if n < 0:
            raise RuntimeError("SDL_PeepEvents: " + SDL_GetError())
        out = []
        for i in range(n):
            e = SDL_Event()
            e._ev = arr[i]
            out.append(e)
        return out
    finally:
        PyMem_Free(arr)

cpdef int SDL_PeepEventsAdd(list events_list, int action, uint32_t minType, uint32_t maxType):
    """PeepEvents в режиме ADD (добавляет события из list в очередь)."""
    cdef int n = len(events_list)
    if n == 0:
        return 0
    cdef c_SDL_Event* arr = <c_SDL_Event*>PyMem_Malloc(n * sizeof(c_SDL_Event))
    if arr == NULL:
        raise MemoryError()
    cdef int i
    cdef SDL_Event e
    try:
        for i in range(n):
            e = events_list[i]
            arr[i] = e._ev
        return c_SDL_PeepEvents(arr, n, action, minType, maxType)
    finally:
        PyMem_Free(arr)