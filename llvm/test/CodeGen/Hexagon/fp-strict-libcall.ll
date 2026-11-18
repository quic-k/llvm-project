; Constrained (strict) operations that Hexagon does not implement in hardware are
; expanded to the same library calls as the non-constrained operations.

; RUN: llc -mtriple=hexagon -mcpu=hexagonv68 < %s | FileCheck %s

declare float @llvm.experimental.constrained.frem.f32(float, float, metadata, metadata)
declare float @llvm.experimental.constrained.sqrt.f32(float, metadata, metadata)
declare float @llvm.experimental.constrained.ceil.f32(float, metadata)
declare float @llvm.experimental.constrained.minnum.f32(float, float, metadata)
declare float @llvm.experimental.constrained.fdiv.f32(float, float, metadata, metadata)
declare double @llvm.experimental.constrained.fdiv.f64(double, double, metadata, metadata)
declare double @llvm.experimental.constrained.fma.f64(double, double, double, metadata, metadata)

; CHECK-LABEL: rem_f32:
; CHECK: call fmodf
define float @rem_f32(float %a, float %b) {
  %r = call float @llvm.experimental.constrained.frem.f32(float %a, float %b, metadata !"round.dynamic", metadata !"fpexcept.strict")
  ret float %r
}

; CHECK-LABEL: sqrt_f32:
; CHECK: call __hexagon_sqrtf
define float @sqrt_f32(float %a) {
  %r = call float @llvm.experimental.constrained.sqrt.f32(float %a, metadata !"round.dynamic", metadata !"fpexcept.strict")
  ret float %r
}

; CHECK-LABEL: ceil_f32:
; CHECK: call ceilf
define float @ceil_f32(float %a) {
  %r = call float @llvm.experimental.constrained.ceil.f32(float %a, metadata !"fpexcept.strict")
  ret float %r
}

; CHECK-LABEL: minnum_f32:
; CHECK: call fminf
define float @minnum_f32(float %a, float %b) {
  %r = call float @llvm.experimental.constrained.minnum.f32(float %a, float %b, metadata !"fpexcept.strict")
  ret float %r
}

; CHECK-LABEL: div_f32:
; CHECK: call __hexagon_divsf3
define float @div_f32(float %a, float %b) {
  %r = call float @llvm.experimental.constrained.fdiv.f32(float %a, float %b, metadata !"round.dynamic", metadata !"fpexcept.strict")
  ret float %r
}

; CHECK-LABEL: div_f64:
; CHECK: call __hexagon_divdf3
define double @div_f64(double %a, double %b) {
  %r = call double @llvm.experimental.constrained.fdiv.f64(double %a, double %b, metadata !"round.dynamic", metadata !"fpexcept.strict")
  ret double %r
}

; CHECK-LABEL: fma_f64:
; CHECK: call fma
define double @fma_f64(double %a, double %b, double %c) {
  %r = call double @llvm.experimental.constrained.fma.f64(double %a, double %b, double %c, metadata !"round.dynamic", metadata !"fpexcept.strict")
  ret double %r
}
