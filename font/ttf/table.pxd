cimport cython

@cython.dataclasses.dataclass
cdef class FontDirectory:
    cdef public str tag         # 4 байта, 4 символа ASCII
    cdef public long long checkSum    # 4 байта, uint32
    cdef public long long offset      # 4 байта, uint32
    cdef public long long length      # 4 байта, uint32

@cython.dataclasses.dataclass
cdef class head:                        # заголовок шрифта
    cdef public long long version             # 0x00010000
    cdef public int fontRevision        # 0x00010000
    cdef public long long checkSumAdjustment  
    cdef public int magicNumber         # 0x5F0F3CF5
    cdef public int flags   
    cdef public int unitsPerEm          # 1024 или 2048 (иногда 1000, 2000)
    cdef public long long created
    cdef public long long modified
    cdef public int xMin
    cdef public int yMin
    cdef public int xMax
    cdef public int yMax
    cdef public int macStyle
    cdef public int lowestRecPPEM
    cdef public int fontDirectionHint
    cdef public int indexToLocFormat   # 0 или 1
    cdef public int glyphDataFormat    # 0
    @staticmethod
    cdef head _from(bytes datahead)
    cdef bytes _to(self)

@cython.dataclasses.dataclass
cdef class maxp: #максимумы
    cdef public long long version
    cdef public int numGlyphs
    cdef public int maxPoints
    cdef public int maxContours
    cdef public int maxCompositePoints
    cdef public int maxCompositeContours
    cdef public int maxZones
    cdef public int maxTwilightPoints
    cdef public int maxStorage
    cdef public int maxFunctionDefs
    cdef public int maxInstructionDefs
    cdef public int maxStackElements
    cdef public int maxSizeOfInstructions
    cdef public int maxComponentElements
    cdef public int maxComponentDepth
    @staticmethod
    cdef maxp _from(bytes datamaxp)

@cython.dataclasses.dataclass
cdef class loca:
    cdef public list offsets
    @staticmethod
    cdef loca _from(bytes data, int num_glyphs, int index_to_loc_format)

cdef class glyph:
    cdef public int numberOfContours
    cdef public int xMin
    cdef public int yMin
    cdef public int xMax
    cdef public int yMax
    cdef public list endPtsOfContours   # [int, ...] - конец каждого контура
    cdef public list xCoordinates       # [int, ...] - все X-координаты
    cdef public list yCoordinates       # [int, ...] - все Y-координаты
    cdef public list flags              # [int, ...] - биты on_curve и т.д.
    @staticmethod
    cdef glyph _from(bytes data)

@cython.dataclasses.dataclass
cdef class glyf:
    cdef public list glyphs         # list[glyph | None]
    @staticmethod
    cdef glyf _from(bytes data, list loca_offsets, int num_glyphs)

@cython.dataclasses.dataclass
cdef class EncodingRecords:
    cdef public int platformID
    cdef public int encodingID
    cdef public int subtableOffset

@cython.dataclasses.dataclass
cdef class Format4:
    cdef public int offset              # позиция подтаблицы внутри cmap (для приоритета)
    cdef public int format
    cdef public int length
    cdef public int language
    cdef public int segCountX2
    cdef public int searchRange
    cdef public int entrySelector
    cdef public int rangeShift
    cdef public list endCode            # list[int], длина = segCount
    cdef public int reservedPad
    cdef public list startCode          # list[int], длина = segCount
    cdef public list idDelta            # list[int], длина = segCount (signed)
    cdef public list idRangeOffset      # list[int], длина = segCount
    cdef public list glyphIdArray       # list[int]
    cpdef int lookup(self, int char_code)
    @staticmethod
    cdef Format4 _parse_format4(bytes sub, int cmap_offset)

@cython.dataclasses.dataclass
cdef class Format12:
    cdef public int offset
    cdef public int format
    cdef public long long length
    cdef public long long language
    cdef public long long numGroups
    cdef public list groups                # list[(start, end, start_gid)]
    cpdef int lookup(self, int char_code)
    @staticmethod
    cdef Format12 _parse_format12(bytes sub, int cmap_offset)

@cython.dataclasses.dataclass
cdef class cmap:
    cdef public int version
    cdef public int numTables
    cdef public list encodingRecords    # list[EncodingRecords]
    cdef public list format4            # list[Format4] - все Format 4 в cmap
    cdef public list format12
    cpdef int lookup(self, int char_code)
    @staticmethod
    cdef cmap _from(bytes data)

@cython.dataclasses.dataclass
cdef class hhea:
    cdef public long long version
    cdef public int ascender
    cdef public int descender
    cdef public int lineGap
    cdef public int advanceWidthMax
    cdef public int minLeftSideBearing
    cdef public int minRightSideBearing
    cdef public int xMaxExtent
    cdef public int caretSlopeRise
    cdef public int caretSlopeRun
    cdef public int caretOffset
    cdef public int reserved
    cdef public int metricDataFormat
    cdef public int numberOfHMetrics
    @staticmethod
    cdef hhea _from(data: bytes)

@cython.dataclasses.dataclass
cdef class hmtx:
    cdef public list advanceWidth       # list[int], длина = numGlyphs
    cdef public list leftSideBearing    # list[int], длина = numGlyphs
    @staticmethod
    cdef hmtx _from(bytes data, int number_of_h_metrics, int num_glyphs)

@cython.dataclasses.dataclass
cdef class NameRecord:
    cdef public int platform_id
    cdef public int encoding_id
    cdef public int language_id
    cdef public int name_id
    cdef public int length
    cdef public int offset
    cdef public str text          # уже декодированная строка

@cython.dataclasses.dataclass
cdef class name:
    cdef public int format
    cdef public int count
    cdef public int string_offset
    cdef public list records          # list[NameRecord]
    cdef public dict by_name_id       # {nameID: str}, только (3,1) и (0,*) - для удобства
    @staticmethod
    cdef name _from(bytes data)

@cython.dataclasses.dataclass
cdef class post:
    cdef public int version
    cdef public int italicAngle
    cdef public int underlinePosition
    cdef public int underlineThickness
    cdef public long long isFixedPitch
    cdef public int minMemType42
    cdef public int maxMemType42
    cdef public int minMemType1
    cdef public int maxMemType1
    cdef public bytes tail
    @staticmethod
    cdef post _from(bytes data)

@cython.dataclasses.dataclass
cdef class OSH2:                                    # OS/2
    cdef public int version
    cdef public int xAvgCharWidth
    cdef public int usWeightClass                   # 400 = normal, 700 = bold
    cdef public int usWidthClass                    # 1..9, 5 = normal
    cdef public int fsType
    cdef public int ySubscriptXSize
    cdef public int ySubscriptYSize
    cdef public int ySubscriptXOffset
    cdef public int ySubscriptYOffset
    cdef public int ySuperscriptXSize
    cdef public int ySuperscriptYSize
    cdef public int ySuperscriptXOffset
    cdef public int ySuperscriptYOffset
    cdef public int yStrikeoutSize
    cdef public int yStrikeoutPosition
    cdef public int sFamilyClass
    cdef public bytes panose                        # 10 байт
    cdef public long long ulUnicodeRange1
    cdef public long long ulUnicodeRange2
    cdef public long long ulUnicodeRange3
    cdef public long long ulUnicodeRange4
    cdef public str achVendID                       # 4 символа
    cdef public int fsSelection                     # bit0 italic, bit5 bold, bit6 regular
    cdef public int usFirstCharIndex
    cdef public int usLastCharIndex
    cdef public int sTypoAscender
    cdef public int sTypoDescender
    cdef public int sTypoLineGap
    cdef public int usWinAscent
    cdef public int usWinDescent
    # v1+
    cdef public long long ulCodePageRange1
    cdef public long long ulCodePageRange2
    # v2+
    cdef public int sxHeight
    cdef public int sCapHeight
    cdef public int usDefaultChar
    cdef public int usBreakChar
    cdef public int usMaxContext
    # v5+
    cdef public int usLowerOpticalPointSize
    cdef public int usUpperOpticalPointSize
    @staticmethod
    cdef OSH2 _from(bytes data)


@cython.dataclasses.dataclass
cdef class kern:
    cdef public int version
    cdef public int n_tables
    cdef public dict pairs                         # {(left_gid, right_gid): int16}
    cpdef int lookup(self, int left, int right)
    @staticmethod
    cdef kern _from(bytes data)

@cython.dataclasses.dataclass
cdef class GPOS:                                   # только header
    cdef public int major_version
    cdef public int minor_version
    cdef public int script_list_offset
    cdef public int feature_list_offset
    cdef public int lookup_list_offset
    @staticmethod
    cdef GPOS _from(bytes data)


@cython.dataclasses.dataclass
cdef class GSUB:                                   # только header
    cdef public int major_version
    cdef public int minor_version
    cdef public int script_list_offset
    cdef public int feature_list_offset
    cdef public int lookup_list_offset
    @staticmethod
    cdef GSUB _from(bytes data)

@cython.dataclasses.dataclass
cdef class GDEF:                                   # только header
    cdef public int major_version
    cdef public int minor_version
    cdef public int glyph_class_def_offset
    cdef public int attach_list_offset
    cdef public int lig_caret_list_offset
    cdef public int mark_attach_class_def_offset
    cdef public int mark_glyph_sets_def_offset
    @staticmethod
    cdef GDEF _from(bytes data)

@cython.dataclasses.dataclass
cdef class cvt:                                    # Control Values (int16[])
    cdef public list values
    @staticmethod
    cdef cvt _from(bytes data)

@cython.dataclasses.dataclass
cdef class fpgm:                                   # Font Program (bytecode)
    cdef public bytes code
    @staticmethod
    cdef fpgm _from(bytes data)

@cython.dataclasses.dataclass
cdef class prep:                                   # Pre-Program (bytecode)
    cdef public bytes code
    @staticmethod
    cdef prep _from(bytes data)

@cython.dataclasses.dataclass
cdef class gasp:
    cdef public int version
    cdef public list ranges                       # list[(ppem, flags)]
    @staticmethod
    cdef gasp _from(bytes data)

@cython.dataclasses.dataclass
cdef class DSIG:
    cdef public long long version
    cdef public int num_signatures
    cdef public int flags
    cdef public list records                      # list[(format, length, offset)]
    @staticmethod
    cdef DSIG _from(bytes data)

@cython.dataclasses.dataclass
cdef class hdmx:
    cdef public int version
    cdef public int num_records
    cdef public list records                      # list[(pixel_size, max_width, list[int])]
    @staticmethod
    cdef hdmx _from(bytes data, int num_glyphs)

@cython.dataclasses.dataclass
cdef class LTSH:
    cdef public int version
    cdef public list y_pels                       # list[int] длины numGlyphs
    @staticmethod
    cdef LTSH _from(bytes data)

@cython.dataclasses.dataclass
cdef class VDMX:
    cdef public int version
    cdef public list ratios                       # list[(charset, x, yStart, yEnd)]
    cdef public list groups                       # list[dict] с ключами start/end/entries
    @staticmethod
    cdef VDMX _from(bytes data)

@cython.dataclasses.dataclass
cdef class ttcf:                                   # описание коллекции
    cdef public long long version
    cdef public int num_fonts
    cdef public list offsets
    @staticmethod
    cdef ttcf _from(bytes data)

@cython.dataclasses.dataclass
cdef class EBLC:                                   # только header (bitmap)
    cdef public long long version
    cdef public long long num_sizes
    @staticmethod
    cdef EBLC _from(bytes data)

@cython.dataclasses.dataclass
cdef class SVG:                                    # только header
    cdef public int version
    cdef public long long doc_list_offset
    @staticmethod
    cdef SVG _from(bytes data)

@cython.dataclasses.dataclass
cdef class COLR:                                   # v0 header
    cdef public int version
    cdef public int num_base_glyph_records
    cdef public int num_layer_records
    @staticmethod
    cdef COLR _from(bytes data)