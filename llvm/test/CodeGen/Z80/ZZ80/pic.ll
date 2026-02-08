; RUN: llc -mtriple=z80 -mcpu=zz80 -relocation-model=pic < %s | FileCheck %s --check-prefix=PIC
; RUN: llc -mtriple=z80 -mcpu=zz80 < %s | FileCheck %s --check-prefix=STATIC
; RUN: llc -mtriple=z80 -mcpu=z80 -relocation-model=pic < %s | FileCheck %s --check-prefix=Z80

@g_val = internal global i16 42
@g_byte = internal global i8 7
%pair = type { i16, i16 }
@g_pair = internal global %pair { i16 1, i16 2 }

; 16-bit load from global
define i16 @pic_load16() {
; PIC-LABEL: _pic_load16:
; PIC:       ldw {{.*}}, (pc +
;
; STATIC-LABEL: _pic_load16:
; STATIC:    ldw {{.*}}, (_g_val)
;
; Z80-LABEL: _pic_load16:
; Z80-NOT:   (pc +
  %v = load i16, i16* @g_val
  ret i16 %v
}

; 16-bit store to global
define void @pic_store16(i16 %v) {
; PIC-LABEL: _pic_store16:
; PIC:       ldw (pc +
;
; STATIC-LABEL: _pic_store16:
; STATIC-NOT: (pc +
  store i16 %v, i16* @g_val
  ret void
}

; Address-of-global (LEA)
define i16* @pic_addr_field() {
; PIC-LABEL: _pic_addr_field:
; PIC:       lda {{.*}}, (pc +
;
; STATIC-LABEL: _pic_addr_field:
; STATIC-NOT: (pc +
  %p = getelementptr %pair, %pair* @g_pair, i32 0, i32 1
  ret i16* %p
}

; 8-bit load
define i8 @pic_load8() {
; PIC-LABEL: _pic_load8:
; PIC:       ld a, (pc +
;
; STATIC-LABEL: _pic_load8:
; STATIC-NOT: (pc +
  %v = load i8, i8* @g_byte
  ret i8 %v
}
