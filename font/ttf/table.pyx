"""
Ниже dataclasses для всех таблиц, которые нужны для рендера. 
Каждое поле снабжено комментарием: что это и зачем оно. 
В конце - зачем вообще нужен сам файл шрифта.

"""

cimport cython

@cython.dataclasses.dataclass
cdef class FontDirectory:
    pass


@cython.dataclasses.dataclass
cdef class head: # заголовок шрифта
    @staticmethod
    cdef head _from(bytes datahead):
        return head(
                int.from_bytes(datahead[0x00 : 0x04], "big"),
                int.from_bytes(datahead[0x04 : 0x08], "big"),
                int.from_bytes(datahead[0x08 : 0x0C], "big"),
                int.from_bytes(datahead[0x0C : 0x10], "big"),
                int.from_bytes(datahead[0x10 : 0x12], "big"),
                int.from_bytes(datahead[0x12 : 0x14], "big"),
                int.from_bytes(datahead[0x14 : 0x1C], "big", signed=True),
                int.from_bytes(datahead[0x1C : 0x24], "big", signed=True),
                int.from_bytes(datahead[0x24 : 0x26], "big", signed=True),
                int.from_bytes(datahead[0x26 : 0x28], "big", signed=True),
                int.from_bytes(datahead[0x28 : 0x2A], "big", signed=True),
                int.from_bytes(datahead[0x2A : 0x2C], "big", signed=True),
                int.from_bytes(datahead[0x2C : 0x2E], "big"),
                int.from_bytes(datahead[0x2E : 0x30], "big"),
                int.from_bytes(datahead[0x30 : 0x32], "big", signed=True),
                int.from_bytes(datahead[0x32 : 0x34], "big", signed=True),
                int.from_bytes(datahead[0x34 : 0x36], "big", signed=True),
            )

    cdef bytes _to(self):
        return (
            self.version.to_bytes(4) +
            self.fontRevision.to_bytes(4) +
            self.checkSumAdjustment.to_bytes(4) +
            self.magicNumber.to_bytes(4) +
            self.flags.to_bytes(2) +
            self.unitsPerEm.to_bytes(2) +
            self.created.to_bytes(8) +
            self.modified.to_bytes(8) +
            self.xMin.to_bytes(2) +
            self.yMin.to_bytes(2) +
            self.xMax.to_bytes(2) +
            self.yMax.to_bytes(2) +
            self.macStyle.to_bytes(2) +
            self.lowestRecPPEM.to_bytes(2) +
            self.fontDirectionHint.to_bytes(2) +
            self.indexToLocFormat.to_bytes(2) + 
            self.glyphDataFormat.to_bytes(2)
        )


@cython.dataclasses.dataclass
cdef class maxp: # максимумы
    @staticmethod
    cdef maxp _from(bytes datamaxp):
        return maxp(
            int.from_bytes(datamaxp[0x00 : 0x04], "big"),
            int.from_bytes(datamaxp[0x04 : 0x06], "big"),
            int.from_bytes(datamaxp[0x06 : 0x08], "big"),
            int.from_bytes(datamaxp[0x08 : 0x0A], "big"),
            int.from_bytes(datamaxp[0x0A : 0x0C], "big"),
            int.from_bytes(datamaxp[0x0C : 0x0E], "big"),
            int.from_bytes(datamaxp[0x0E : 0x10], "big"),
            int.from_bytes(datamaxp[0x10 : 0x12], "big"),
            int.from_bytes(datamaxp[0x12 : 0x14], "big"),
            int.from_bytes(datamaxp[0x14 : 0x16], "big"),
            int.from_bytes(datamaxp[0x16 : 0x18], "big"),
            int.from_bytes(datamaxp[0x18 : 0x1A], "big"),
            int.from_bytes(datamaxp[0x1A : 0x1C], "big"),
            int.from_bytes(datamaxp[0x1C : 0x1E], "big"),
            int.from_bytes(datamaxp[0x1E : 0x20], "big"),
        )

@cython.dataclasses.dataclass
cdef class loca: # индекс местоположений глифов
    @staticmethod
    cdef loca _from(bytes data, int num_glyphs, int index_to_loc_format):
        cdef int count = num_glyphs + 1
        cdef list offsets = []
        cdef int i
        cdef int raw

        if index_to_loc_format == 0:
            if len(data) < count * 2:
                raise ValueError("loca: недостаточно байт для короткого формата")
            for i in range(count):
                offsets.append(int.from_bytes(data[i*2 : i*2 + 2], "big") * 2)
        elif index_to_loc_format == 1:
            if len(data) < count * 4:
                raise ValueError("loca: недостаточно байт для длинного формата")
            for i in range(count):
                offsets.append(int.from_bytes(data[i*4 : i*4 + 4], "big"))
        else:
            raise ValueError(f"loca: неизвестный index_to_loc_format = {index_to_loc_format}")
        return loca(offsets)

cdef class glyph:
    @staticmethod
    cdef glyph _from(bytes data):
        """
        Парсит TrueType glyph (simple или composite).

        Composite: numberOfContours = -1,
                   endPtsOfContours = [(comp_gid, flags, arg1, arg2, matrix), ...]
        Simple:    numberOfContours = N,
                   endPtsOfContours = [end0, end1, ...]
        """
        cdef glyph g
        cdef int n_contours, pos, i, off
        cdef int instr_len, flag, repeat, num_points
        cdef int x, dx, y, dy

        if len(data) < 10:
            return None

        n_contours = int.from_bytes(data[0x00:0x02], "big", signed=True)

        g = glyph()
        g.xMin = int.from_bytes(data[0x02:0x04], "big", signed=True)
        g.yMin = int.from_bytes(data[0x04:0x06], "big", signed=True)
        g.xMax = int.from_bytes(data[0x06:0x08], "big", signed=True)
        g.yMax = int.from_bytes(data[0x08:0x0A], "big", signed=True)
        g.flags = []
        g.xCoordinates = []
        g.yCoordinates = []

        cdef list components = []
        cdef int flags, comp_gid, arg1, arg2, b0, b1
        cdef bint more = True
        cdef list matrix
        cdef double sc, sx, sy, a, b, c, d

        if n_contours < 0:
            g.numberOfContours = -1

            pos = 0x0A
            while more:
                if pos + 4 > len(data):
                    break
                flags    = int.from_bytes(data[pos    :pos + 2], "big")
                comp_gid = int.from_bytes(data[pos + 2:pos + 4], "big")
                pos += 4

                if flags & 0x0001:          # ARG_1_AND_2_ARE_WORDS
                    if pos + 4 > len(data): break
                    arg1 = int.from_bytes(data[pos    :pos + 2], "big", signed=True)
                    arg2 = int.from_bytes(data[pos + 2:pos + 4], "big", signed=True)
                    pos += 4
                else:
                    if pos + 2 > len(data): break
                    if flags & 0x0002:      # ARGS_ARE_XY_VALUES (знаковые int8)
                        b0 = data[pos]; b1 = data[pos + 1]
                        arg1 = b0 - 256 if b0 >= 128 else b0
                        arg2 = b1 - 256 if b1 >= 128 else b1
                    else:
                        arg1 = data[pos]
                        arg2 = data[pos + 1]
                    pos += 2

                matrix = [1.0, 0.0, 0.0, 1.0]
                if flags & 0x0008:          # WE_HAVE_A_SCALE
                    if pos + 2 > len(data): break
                    sc = int.from_bytes(data[pos:pos + 2], "big", signed=True) / 16384.0
                    matrix = [sc, 0.0, 0.0, sc]
                    pos += 2
                elif flags & 0x0040:        # WE_HAVE_AN_X_AND_Y_SCALE
                    if pos + 4 > len(data): break
                    sx = int.from_bytes(data[pos    :pos + 2], "big", signed=True) / 16384.0
                    sy = int.from_bytes(data[pos + 2:pos + 4], "big", signed=True) / 16384.0
                    matrix = [sx, 0.0, 0.0, sy]
                    pos += 4
                elif flags & 0x0080:        # WE_HAVE_A_TWO_BY_TWO
                    if pos + 8 > len(data): break
                    a = int.from_bytes(data[pos    :pos + 2], "big", signed=True) / 16384.0
                    b = int.from_bytes(data[pos + 2:pos + 4], "big", signed=True) / 16384.0
                    c = int.from_bytes(data[pos + 4:pos + 6], "big", signed=True) / 16384.0
                    d = int.from_bytes(data[pos + 6:pos + 8], "big", signed=True) / 16384.0
                    matrix = [a, b, c, d]
                    pos += 8

                components.append((comp_gid, flags, arg1, arg2, matrix))
                more = bool(flags & 0x0020)  # MORE_COMPONENTS

            g.endPtsOfContours = components
            return g

        g.numberOfContours = n_contours
        g.endPtsOfContours = []
        for i in range(n_contours):
            off = 0x0A + 2 * i
            if off + 2 > len(data):
                return None
            g.endPtsOfContours.append(int.from_bytes(data[off:off + 2], "big"))

        if n_contours == 0:
            num_points = 0
        else:
            num_points = g.endPtsOfContours[-1] + 1

        # skip instructionLength + instructions
        pos = 0x0A + 2 * n_contours
        if pos + 2 > len(data):
            return None
        instr_len = int.from_bytes(data[pos:pos + 2], "big")
        pos += 2 + instr_len

        # flags
        while len(g.flags) < num_points:
            if pos >= len(data):
                return None
            flag = data[pos]
            pos += 1
            g.flags.append(flag)
            if flag & 0x08: # REPEAT_FLAG
                if pos >= len(data):
                    return None
                repeat = data[pos]
                pos += 1
                g.flags.extend([flag] * repeat)

        # X
        x = 0
        for i in range(num_points):
            flag = g.flags[i]
            if flag & 0x02: # X_SHORT_VECTOR
                if pos >= len(data): return None
                dx = data[pos]; pos += 1
                if not (flag & 0x10): # not X_IS_SAME_OR_POSITIVE
                    dx = -dx
            else:
                if flag & 0x10: # X_IS_SAME
                    dx = 0
                else:
                    if pos + 2 > len(data): return None
                    dx = int.from_bytes(data[pos:pos + 2], "big", signed=True)
                    pos += 2
            x += dx
            g.xCoordinates.append(x)


        y = 0
        for i in range(num_points):
            flag = g.flags[i]
            if flag & 0x04: # Y_SHORT_VECTOR
                if pos >= len(data): return None
                dy = data[pos]; pos += 1
                if not (flag & 0x20): # not Y_IS_SAME_OR_POSITIVE
                    dy = -dy
            else:
                if flag & 0x20: # Y_IS_SAME
                    dy = 0
                else:
                    if pos + 2 > len(data): return None
                    dy = int.from_bytes(data[pos:pos + 2], "big", signed=True)
                    pos += 2
            y += dy
            g.yCoordinates.append(y)

        return g

@cython.dataclasses.dataclass
cdef class glyf: # контуры глифов
    @staticmethod
    cdef glyf _from(bytes data, list loca_offsets, int num_glyphs):
        cdef list glyphs = []
        cdef int i, start, end
        cdef glyph g

        for i in range(num_glyphs):
            start = loca_offsets[i]
            end   = loca_offsets[i + 1]
            if start == end:
                glyphs.append(None)
                continue
            g = glyph._from(data[start:end])
            glyphs.append(g)
        return  glyf(glyphs)

@cython.dataclasses.dataclass
cdef class EncodingRecords:
    pass

@cython.dataclasses.dataclass
cdef class Format4:
    @property
    def segCount(self):
        return self.segCountX2 // 2

    cpdef int lookup(self, int char_code):
        cdef int seg_count = <int>self.segCount
        cdef int i, gid, idx

        for i in range(seg_count):
            if self.startCode[i] <= char_code <= self.endCode[i]:
                if self.idRangeOffset[i] == 0:
                    gid = (char_code + self.idDelta[i]) & 0xFFFF
                else:
                    idx = (self.idRangeOffset[i] // 2 + (char_code - self.startCode[i]) - (seg_count - i))
                    if 0 <= idx < len(self.glyphIdArray):
                        gid = self.glyphIdArray[idx]
                        if gid != 0:
                            gid = (gid + self.idDelta[i]) & 0xFFFF
                    else:
                        gid = 0
                return gid if gid != 0 else 0
        return 0

    @staticmethod
    cdef Format4 _parse_format4(bytes sub, int cmap_offset):
        cdef int fmt           = int.from_bytes(sub[0x00:0x02], "big")
        cdef int length        = int.from_bytes(sub[0x02:0x04], "big")
        cdef int language      = int.from_bytes(sub[0x04:0x06], "big")
        cdef int segCountX2    = int.from_bytes(sub[0x06:0x08], "big")
        cdef int searchRange   = int.from_bytes(sub[0x08:0x0A], "big")
        cdef int entrySelector = int.from_bytes(sub[0x0A:0x0C], "big")
        cdef int rangeShift    = int.from_bytes(sub[0x0C:0x0E], "big")
        cdef int seg_count     = <int>(segCountX2//2)

        cdef list end_code = []
        cdef list start_code = []
        cdef list id_delta = []
        cdef list id_range_offset = []
        cdef list glyph_id_array = []

        cdef int gia_base = 0x10 + 8 * seg_count
        cdef int pos = gia_base
        cdef int iro_base = 0x10 + 6 * seg_count
        cdef int id_base = 0x10 + 4 * seg_count
        cdef int sc_base = 0x10 + 2 * seg_count
        cdef int reserved_pad_off = 0x0E + 2 * seg_count
        cdef int reserved_pad = int.from_bytes(sub[reserved_pad_off:reserved_pad_off + 2], "big")
        cdef int off
        cdef int i

        for i in range(seg_count):
            off = 0x0E + 2 * i
            end_code.append(int.from_bytes(sub[off:off + 2], "big"))

        for i in range(seg_count):
            off = sc_base + 2 * i
            start_code.append(int.from_bytes(sub[off:off + 2], "big"))

        for i in range(seg_count):
            off = id_base + 2 * i
            id_delta.append(int.from_bytes(sub[off:off + 2], "big", signed=True))

        for i in range(seg_count):
            off = iro_base + 2 * i
            id_range_offset.append(int.from_bytes(sub[off:off + 2], "big"))
    
        while pos + 2 <= length:
            glyph_id_array.append(int.from_bytes(sub[pos:pos + 2], "big"))
            pos += 2

        return Format4(offset=cmap_offset, format=fmt, length=length, language=language, segCountX2=segCountX2, searchRange=searchRange, entrySelector=entrySelector, rangeShift=rangeShift, endCode=end_code, reservedPad=reserved_pad, startCode=start_code, idDelta=id_delta, idRangeOffset=id_range_offset, glyphIdArray=glyph_id_array, )

@cython.dataclasses.dataclass
cdef class Format12:
    cpdef int lookup(self, int char_code):
        cdef int lo = 0
        cdef int hi = <int>self.numGroups - 1
        cdef int mid
        cdef tuple g
        cdef long long start, end, start_gid

        while lo <= hi:
            mid = (lo + hi) // 2
            g = self.groups[mid]
            start     = g[0]
            end       = g[1]
            start_gid = g[2]

            if char_code < start:
                hi = mid - 1
            elif char_code > end:
                lo = mid + 1
            else:
                return <int>(start_gid + (char_code - start))
        return 0

    @staticmethod
    cdef Format12 _parse_format12(bytes sub, int cmap_offset):
        cdef int fmt          = int.from_bytes(sub[0x00:0x02], "big")
        cdef long long length = int.from_bytes(sub[0x04:0x08], "big")
        cdef long long lang   = int.from_bytes(sub[0x08:0x0C], "big")
        cdef long long ng     = int.from_bytes(sub[0x0C:0x10], "big")

        cdef list groups = []
        cdef long long i, off
        for i in range(ng):
            off = 0x10 + i * 12
            if off + 12 > len(sub):
                break
            groups.append((
                int.from_bytes(sub[off    :off + 4], "big"),   # startCharCode
                int.from_bytes(sub[off + 4:off + 8], "big"),   # endCharCode
                int.from_bytes(sub[off + 8:off + 12], "big"),  # startGlyphID
            ))
        return Format12(cmap_offset, fmt, length, lang, ng, groups)

@cython.dataclasses.dataclass
cdef class cmap: # сопоставление символов и глифов
    cpdef int lookup(self, int char_code):
        cdef EncodingRecords rec
        cdef Format4 f4
        cdef Format12 f12
        cdef int gid

        # (3, 1) Windows BMP -> Format 4
        for rec in self.encodingRecords:
            if rec.platformID == 3 and rec.encodingID == 1:
                for f4 in self.format4:
                    if f4.offset == rec.subtableOffset:
                        gid = f4.lookup(char_code)
                        if gid != 0:
                            return gid

        # (3, 10) Windows UCS-4 -> Format 12
        for rec in self.encodingRecords:
            if rec.platformID == 3 and rec.encodingID == 10:
                for f12 in self.format12:
                    if f12.offset == rec.subtableOffset:
                        gid = f12.lookup(char_code)
                        if gid != 0:
                            return gid

        # (0, *) Unicode
        for rec in self.encodingRecords:
            if rec.platformID == 0:
                for f4 in self.format4:
                    if f4.offset == rec.subtableOffset:
                        gid = f4.lookup(char_code)
                        if gid != 0:
                            return gid
                for f12 in self.format12:
                    if f12.offset == rec.subtableOffset:
                        gid = f12.lookup(char_code)
                        if gid != 0: return gid

        # Fallback: любой формат
        for f4 in self.format4:
            gid = f4.lookup(char_code)
            if gid != 0: return gid
        for f12 in self.format12:
            gid = f12.lookup(char_code)
            if gid != 0: return gid
        return 0

    @staticmethod
    cdef cmap _from(bytes data):
        cdef int version   = int.from_bytes(data[0x00:0x02], "big")
        cdef int numTables = int.from_bytes(data[0x02:0x04], "big")

        cdef list records = []
        cdef list format4_list = []
        cdef list format12_list  = []
        cdef set seen_offsets = set()

        cdef int base, i
        cdef int platform_id, encoding_id, offset

        for i in range(numTables):
            base = 0x04 + 8 * i
            platform_id = int.from_bytes(data[base  : base+2], "big")
            encoding_id = int.from_bytes(data[base+2: base+4], "big")
            offset      = int.from_bytes(data[base+4: base+8], "big")
            records.append(EncodingRecords(platform_id, encoding_id, offset))
            if offset in seen_offsets: continue
            seen_offsets.add(offset)
            if offset + 2 > len(data): continue
            fmt = int.from_bytes(data[offset:offset + 2], "big")
            if fmt == 4:
                format4_list.append(Format4._parse_format4(data[offset:], offset))
            elif fmt == 12:
                format12_list.append(Format12._parse_format12(data[offset:], offset))
        return cmap(version, numTables, records, format4_list, format12_list)

@cython.dataclasses.dataclass
cdef class hhea: # горизонтальный заголовок
    @staticmethod
    cdef hhea _from(bytes data):
        return hhea(int.from_bytes(data[0x00:0x04], "big"),
                    int.from_bytes(data[0x04:0x06], "big", signed=True),
                    int.from_bytes(data[0x06:0x08], "big", signed=True),
                    int.from_bytes(data[0x08:0x0A], "big", signed=True),
                    int.from_bytes(data[0x0A:0x0C], "big"),
                    int.from_bytes(data[0x0C:0x0E], "big", signed=True),
                    int.from_bytes(data[0x0E:0x10], "big", signed=True),
                    int.from_bytes(data[0x10:0x12], "big", signed=True),
                    int.from_bytes(data[0x12:0x14], "big", signed=True),
                    int.from_bytes(data[0x14:0x16], "big", signed=True),
                    int.from_bytes(data[0x16:0x18], "big", signed=True),
                    int.from_bytes(data[0x18:0x20], "big", signed=True),
                    int.from_bytes(data[0x20:0x22], "big", signed=True),
                    int.from_bytes(data[0x22:0x24], "big"))

@cython.dataclasses.dataclass
cdef class hmtx: # горизонтальные метрики
    @staticmethod
    cdef hmtx _from(bytes data, int number_of_h_metrics, int num_glyphs):
        cdef int N = number_of_h_metrics
        cdef list advances = []
        cdef list lsbs = []
        cdef int i, off
        cdef int last_advance = 0
        for i in range(N):
            off = 4 * i
            if off + 4 > len(data): break
            advance = int.from_bytes(data[off    : off + 2], 'big')
            lsb     = int.from_bytes(data[off + 2: off + 4], 'big', signed=True)
            advances.append(advance)
            lsbs.append(lsb)
            last_advance = advance

        cdef int extra_base = 4 * N
        for i in range(N, num_glyphs):
            off = extra_base + 2 * (i - N)
            lsb = 0 if off + 2 > len(data) else  int.from_bytes(data[off: off + 2], 'big', signed=True)
            advances.append(last_advance)
            lsbs.append(lsb)

        return hmtx(advances, lsbs)

@cython.dataclasses.dataclass
cdef class NameRecord:
    pass

@cython.dataclasses.dataclass
cdef class name: # имена
    def get(self, int name_id, str default = None):
        """Быстрый доступ по nameID. Вернёт первую найденную строку."""
        return self.by_name_id.get(name_id, default)
    @staticmethod
    cdef name _from(bytes data):
        cdef int fmt      = int.from_bytes(data[0x00:0x02], "big")
        cdef int cnt      = int.from_bytes(data[0x02:0x04], "big")
        cdef int str_off  = int.from_bytes(data[0x04:0x06], "big")

        cdef list records = []
        cdef dict by_id   = {}
        cdef int i, base, pid, eid, lid, nid, ln, off, start, end
        cdef bytes raw
        cdef str text
        cdef NameRecord rec

        for i in range(cnt):
            base = 0x06 + 12 * i
            pid = int.from_bytes(data[base    : base + 2], "big")
            eid = int.from_bytes(data[base + 2: base + 4], "big")
            lid = int.from_bytes(data[base + 4: base + 6], "big")
            nid = int.from_bytes(data[base + 6: base + 8], "big")
            ln  = int.from_bytes(data[base + 8: base + 10], "big")
            off = int.from_bytes(data[base + 10: base + 12], "big")

            start = str_off + off
            end   = start + ln
            if end > len(data):
                continue
            raw = data[start:end]
            if pid == 0 or pid == 3:
                # Unicode / Windows -> UTF-16BE
                try:
                    text = raw.decode('utf-16-be')
                except UnicodeDecodeError:
                    text = ''
            elif pid == 1:
                try:
                    text = raw.decode('latin-1')
                except UnicodeDecodeError:
                    text = ''
            else:
                text = ''

            rec = NameRecord(pid, eid, lid, nid, ln, off, text)
            records.append(rec)
            if text and nid not in by_id:
                by_id[nid] = text
            elif text and pid == 3 and eid == 1:
                by_id[nid] = text
        return name(fmt, cnt, str_off, records, by_id)

@cython.dataclasses.dataclass
cdef class post: # PostScript-информация
    @staticmethod
    cdef post _from(bytes data):
        return post(int.from_bytes(data[0x00:0x04], "big"),
                    int.from_bytes(data[0x04:0x08], "big"),
                    int.from_bytes(data[0x08:0x0A], "big", signed=True),
                    int.from_bytes(data[0x0A:0x0C], "big", signed=True),
                    int.from_bytes(data[0x0C:0x10], "big"),
                    int.from_bytes(data[0x10:0x14], "big"),
                    int.from_bytes(data[0x14:0x18], "big"),
                    int.from_bytes(data[0x18:0x1C], "big"),
                    int.from_bytes(data[0x1C:0x20], "big"))

# Опциональные, но почти всегда присутствуют

@cython.dataclasses.dataclass
cdef class OSH2:
    @staticmethod
    cdef OSH2 _from(bytes data):
        cdef int n = len(data)
        if n < 78: raise ValueError(f"OS/2: too short ({n} bytes)")
        cdef int version = int.from_bytes(data[0x00:0x02], "big")
        cdef OSH2 o = OSH2(
            version,
            int.from_bytes(data[0x02:0x04], "big", signed=True),
            int.from_bytes(data[0x04:0x06], "big"),
            int.from_bytes(data[0x06:0x08], "big"),
            int.from_bytes(data[0x08:0x0A], "big"),
            int.from_bytes(data[0x0A:0x0C], "big", signed=True),
            int.from_bytes(data[0x0C:0x0E], "big", signed=True),
            int.from_bytes(data[0x0E:0x10], "big", signed=True),
            int.from_bytes(data[0x10:0x12], "big", signed=True),
            int.from_bytes(data[0x12:0x14], "big", signed=True),
            int.from_bytes(data[0x14:0x16], "big", signed=True),
            int.from_bytes(data[0x16:0x18], "big", signed=True),
            int.from_bytes(data[0x18:0x1A], "big", signed=True),
            int.from_bytes(data[0x1A:0x1C], "big", signed=True),
            int.from_bytes(data[0x1C:0x1E], "big", signed=True),
            int.from_bytes(data[0x1E:0x20], "big", signed=True),
            data[0x20:0x2A],
            int.from_bytes(data[0x2A:0x2E], "big"),
            int.from_bytes(data[0x2E:0x32], "big"),
            int.from_bytes(data[0x32:0x36], "big"),
            int.from_bytes(data[0x36:0x3A], "big"),
            data[0x3A:0x3E].decode("ASCII", errors="replace"),
            int.from_bytes(data[0x3E:0x40], "big"),
            int.from_bytes(data[0x40:0x42], "big"),
            int.from_bytes(data[0x42:0x44], "big"),
            int.from_bytes(data[0x44:0x46], "big", signed=True),
            int.from_bytes(data[0x46:0x48], "big", signed=True),
            int.from_bytes(data[0x48:0x4A], "big", signed=True),
            int.from_bytes(data[0x4A:0x4C], "big"),
            int.from_bytes(data[0x4C:0x4E], "big"),
            (int.from_bytes(data[0x4E:0x52], "big") if version >= 1 and n >= 0x56 else 0),
            (int.from_bytes(data[0x52:0x56], "big") if version >= 1 and n >= 0x56 else 0),
            (int.from_bytes(data[0x56:0x58], "big", signed=True) if version >= 2 and n >= 0x60 else 0),
            (int.from_bytes(data[0x58:0x5A], "big", signed=True) if version >= 2 and n >= 0x60 else 0),
            (int.from_bytes(data[0x5A:0x5C], "big") if version >= 2 and n >= 0x60 else 0),
            (int.from_bytes(data[0x5C:0x5E], "big") if version >= 2 and n >= 0x60 else 0),
            (int.from_bytes(data[0x5E:0x60], "big") if version >= 2 and n >= 0x60 else 0),
            (int.from_bytes(data[0x60:0x62], "big") if version >= 5 and n >= 0x64 else 0),
            (int.from_bytes(data[0x62:0x64], "big") if version >= 5 and n >= 0x64 else 0),
        )
        return o

@cython.dataclasses.dataclass
cdef class kern:
    cpdef int lookup(self, int left, int right):
        return self.pairs.get((left, right), 0)

    @staticmethod
    cdef kern _from(bytes data):
        cdef kern k
        version = int.from_bytes(data[0x00:0x02], "big")
        n_tables = int.from_bytes(data[0x02:0x04], "big")
        pairs = {}
        cdef int pos = 0x04, i, length, coverage, fmt, n_pairs, pairs_pos, p
        cdef int left, right, value
        
        for i in range(n_tables):
            if pos + 6 > len(data): break
            length   = int.from_bytes(data[pos+2:pos+4], "big")
            coverage = int.from_bytes(data[pos+4:pos+6], "big")
            fmt = coverage & 0xFF
            if fmt == 0 and length >= 14 and pos + 14 <= len(data):
                n_pairs = int.from_bytes(data[pos+6:pos+8], "big")
                pairs_pos = pos + 14
                for p in range(n_pairs):
                    if pairs_pos + 6 > len(data): break
                    left  = int.from_bytes(data[pairs_pos:pairs_pos+2], "big")
                    right = int.from_bytes(data[pairs_pos+2:pairs_pos+4], "big")
                    value = int.from_bytes(data[pairs_pos+4:pairs_pos+6], "big", signed=True)
                    pairs[(left, right)] = value
                    pairs_pos += 6
            if length <= 0: break
            pos += length
        return kern(version, n_tables, pairs)

@cython.dataclasses.dataclass
cdef class GPOS: # OpenType-позиционирование
    @staticmethod
    cdef GPOS _from(bytes data):
        return GPOS(
            int.from_bytes(data[0x00:0x02], "big"),
            int.from_bytes(data[0x02:0x04], "big"),
            int.from_bytes(data[0x04:0x06], "big"),
            int.from_bytes(data[0x06:0x08], "big"),
            int.from_bytes(data[0x08:0x0A], "big"),
        )
@cython.dataclasses.dataclass
cdef class GSUB: # OpenType-подстановки
    @staticmethod
    cdef GSUB _from(bytes data):
        return GSUB(
            int.from_bytes(data[0x00:0x02], "big"),
            int.from_bytes(data[0x02:0x04], "big"),
            int.from_bytes(data[0x04:0x06], "big"),
            int.from_bytes(data[0x06:0x08], "big"),
            int.from_bytes(data[0x08:0x0A], "big"),
        )

@cython.dataclasses.dataclass
cdef class GDEF: # классы глифов
    @staticmethod
    cdef GDEF _from(bytes data):
        return GDEF(
            int.from_bytes(data[0x00:0x02], "big"),
            int.from_bytes(data[0x02:0x04], "big"),
            int.from_bytes(data[0x04:0x06], "big"),
            int.from_bytes(data[0x06:0x08], "big"),
            int.from_bytes(data[0x08:0x0A], "big"),
            int.from_bytes(data[0x0A:0x0C], "big"),
            int.from_bytes(data[0x0C:0x0E], "big") if len(data) >= 0x0E else 0,
        )

# Опциональные, для хинтинга
#
# Хинтинг - это подсказки рендереру, как правильно округлять глифы при мелких размерах. 
# Реализовать его очень сложно (это интерпретатор байт-кода). 

@cython.dataclasses.dataclass
cdef class cvt:
    @staticmethod
    cdef cvt _from(bytes data):
        cdef int n = len(data) // 2
        cdef list vals = []
        cdef int i
        for i in range(n):
            vals.append(int.from_bytes(data[i*2:i*2+2], "big", signed=True))
        return cvt(vals)

@cython.dataclasses.dataclass
cdef class fpgm:
    @staticmethod
    cdef fpgm _from(bytes data):
        return fpgm(bytes(data))

@cython.dataclasses.dataclass
cdef class prep:
    @staticmethod
    cdef prep _from(bytes data):
        return prep(bytes(data))

@cython.dataclasses.dataclass
cdef class gasp:
    @staticmethod
    cdef gasp _from(bytes data):
        cdef int v = int.from_bytes(data[0x00:0x02], "big")
        cdef int n = int.from_bytes(data[0x02:0x04], "big")
        cdef list r = []
        cdef int i, off
        for i in range(n):
            off = 0x04 + i * 4
            if off + 4 > len(data): break
            r.append((
                int.from_bytes(data[off:off+2], "big"),
                int.from_bytes(data[off+2:off+4], "big"),
            ))
        return gasp(v, r)

# Опциональные, специальные

@cython.dataclasses.dataclass
cdef class DSIG:
    @staticmethod
    cdef DSIG _from(bytes data):
        cdef long long v = int.from_bytes(data[0x00:0x04], "big")
        cdef int n      = int.from_bytes(data[0x04:0x06], "big")
        cdef int fl     = int.from_bytes(data[0x06:0x08], "big")
        cdef list recs = []
        cdef int i, off
        for i in range(n):
            off = 0x08 + i * 12
            if off + 12 > len(data): break
            recs.append((
                int.from_bytes(data[off    :off + 4], "big"),
                int.from_bytes(data[off + 4:off + 8], "big"),
                int.from_bytes(data[off + 8:off + 12], "big"),
            ))
        return DSIG(v, n, fl, recs)

@cython.dataclasses.dataclass
cdef class hdmx:
    @staticmethod
    cdef hdmx _from(bytes data, int num_glyphs):
        cdef int v = int.from_bytes(data[0x00:0x02], "big")
        cdef int n = int.from_bytes(data[0x02:0x04], "big", signed=True)
        if n < 0: n = 0
        cdef int rec_size = int.from_bytes(data[0x04:0x08], "big", signed=True)
        cdef list recs = []
        cdef int i, j, base, pix, mw
        cdef list widths
        for i in range(n):
            base = 0x08 + i * rec_size
            if base + rec_size > len(data): break
            pix = data[base]
            mw  = data[base + 1]
            widths = []
            for j in range(num_glyphs):
                if base + 2 + j >= len(data): break
                widths.append(data[base + 2 + j])
            recs.append((pix, mw, widths))
        return hdmx(v, n, recs)

@cython.dataclasses.dataclass
cdef class LTSH: # Linear Threshold
    @staticmethod
    cdef LTSH _from(bytes data):
        cdef int v = int.from_bytes(data[0x00:0x02], "big")
        cdef int n = int.from_bytes(data[0x02:0x04], "big")
        cdef list y = []
        cdef int i
        for i in range(n):
            if 0x04 + i >= len(data): break
            y.append(data[0x04 + i])
        return LTSH(v, y)

@cython.dataclasses.dataclass
cdef class VDMX: #  Vertical Device Metrics
    @staticmethod
    cdef VDMX _from(bytes data):
        cdef int v         = int.from_bytes(data[0x00:0x02], "big")
        cdef int num_recs  = int.from_bytes(data[0x02:0x04], "big")
        cdef int num_rat   = int.from_bytes(data[0x04:0x06], "big")
        cdef list ratios = []
        cdef int i, off, start, end, recs, ent_off, j
        cdef list groups = []
        for i in range(num_rat):
            off = 0x06 + 4 * i
            if off + 4 > len(data): break
            ratios.append((data[off], data[off+1], data[off+2], data[off+3]))
        for i in range(num_rat):
            off = 0x06 + 4 * num_rat + 2 * i
            if off + 2 > len(data): break
            start = int.from_bytes(data[off:off+2], "big")
            if start + 4 > len(data): continue
            recs = int.from_bytes(data[start  :start+2], "big")
            end  = data[start + 2]
            # start уже содержит: recs(2), startsz(1), endsz(1) -> entries с offset+4
            entries = []
            ent_off = start + 4
            for j in range(recs):
                if ent_off + 6 > len(data): break
                entries.append((
                    data[ent_off],                                                     # yPelHeight
                    int.from_bytes(data[ent_off+1:ent_off+3], "big", signed=True),     # yMax
                    int.from_bytes(data[ent_off+3:ent_off+5], "big", signed=True),     # yMin
                ))
                ent_off += 6
            groups.append({"start": end, "entries": entries})
        return VDMX(v, ratios, groups)

@cython.dataclasses.dataclass
cdef class ttcf: # TTC / ttcf - TrueType Collection
    @staticmethod
    cdef ttcf _from(bytes data):
        cdef long long v = int.from_bytes(data[0x04:0x08], "big")
        cdef int n       = int.from_bytes(data[0x08:0x0C], "big")
        cdef list offs = []
        cdef int i
        for i in range(n):
            if 0x0C + 4*i + 4 > len(data): break
            offs.append(int.from_bytes(data[0x0C + 4*i : 0x10 + 4*i], "big"))
        return ttcf(v, n, offs)
        
@cython.dataclasses.dataclass
cdef class EBLC: # EBLC / EBDT - встроенные bitmap-глифы
    @staticmethod
    cdef EBLC _from(bytes data):
        return EBLC(
            int.from_bytes(data[0x00:0x04], "big"),
            int.from_bytes(data[0x04:0x08], "big"),
        )

@cython.dataclasses.dataclass
cdef class SVG: # SVG-глифы
    @staticmethod
    cdef SVG _from(bytes data):
        return SVG(
            int.from_bytes(data[0x00:0x02], "big"),
            int.from_bytes(data[0x02:0x06], "big"),
        )

@cython.dataclasses.dataclass
cdef class COLR: # COLR / CPAL - цветные глифы
    @staticmethod
    cdef COLR _from(bytes data):
        return COLR(
            int.from_bytes(data[0x00:0x02], "big"),
            int.from_bytes(data[0x02:0x04], "big"),
            int.from_bytes(data[0x0C:0x0E], "big"),
        )

#   Минимум для базового рендера текста:
#   Таблица	    Зачем
#   head	    unitsPerEm, indexToLocFormat
#   maxp	    numGlyphs
#   loca	    границы глифов
#   glyf	    контуры
#   cmap	    символ -> glyph_id
#   hhea	    numberOfHMetrics, метрики строки
#   hmtx	    ширины глифов
#
#   Добавь потом, для качества:
#   Таблица	    Что даёт
#   kern	    попарный кернинг
#   OS/2	    альтернативные метрики, вес/стиль
#
#   Игнорируй полностью:
#   Таблица	                    Почему
#   cvt, fpgm, prep, gasp, LTSH	хинтинг - очень сложно, не критично
#   GPOS, GSUB, GDEF	        продвинутая типографика
#   DSIG, hdmx, VDMX	        служебные
#   name, post	                метаданные
#   EBLC, EBDT, SVG, COLR	    спец-случаи (bitmap, цветные)