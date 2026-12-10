from .table cimport (FontDirectory, head, maxp, loca, glyf, cmap, hhea, hmtx, name,
                     OSH2, kern, cvt, fpgm, prep, gasp, DSIG, hdmx, LTSH, VDMX,
                     GPOS, GSUB, GDEF, COLR, SVG, EBLC, ttcf)


cdef class Font:
    # таблицы
    cdef public head _head
    cdef public maxp _maxp
    cdef public loca _loca
    cdef public glyf _glyf
    cdef public cmap _cmap
    cdef public hhea _hhea
    cdef public hmtx _hmtx
    cdef public name _name
    cdef public bytes _data   # кэш сырых байтов файла
    cdef public OSH2 _osh2
    cdef public kern _kern
    cdef public cvt  _cvt
    cdef public fpgm _fpgm
    cdef public prep _prep
    cdef public gasp _gasp
    cdef public DSIG _dsig
    cdef public hdmx _hdmx
    cdef public LTSH _ltsh
    cdef public VDMX _vdmx
    cdef public GPOS _gpos
    cdef public GSUB _gsub
    cdef public GDEF _gdef
    cdef public COLR _colr
    cdef public SVG  _svg
    cdef public EBLC _eblc

    cdef public bytes _cblc_bytes
    cdef public bytes _cbdt_bytes

    cdef public int collection_index
    cdef public int collection_size

    cdef public str file

    cdef public long long sfntVersion           # 0x00010000 — TrueType, 'OTTO' — CFF/OpenType
    cdef public int numTables                   # Сколько таблиц в файле
    cdef public int searchRange                 # 2^floor(log2(numTables)) × 16
    cdef public int entrySelector               # log2(searchRange / 16)
    cdef public int rangeShift                  # numTables × 16 − searchRange

    cdef public dict tableRecord                # dict[FontDirectory] 16*numTables
    
    cpdef tuple layout(self, str text, double font_size, double start_x)

    cpdef void load(self, str file)
