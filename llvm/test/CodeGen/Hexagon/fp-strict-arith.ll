; Constrained (strict) floating-point arithmetic is selected to the same
; instructions as the non-constrained operations, and an unused strict
; operation is not removed, because it may raise a floating-point exception.

; RUN: llc -mtriple=hexagon -mcpu=hexagonv68 < %s | FileCheck %s --check-prefixes=CHECK,V68
; RUN: llc -mtriple=hexagon -mcpu=hexagonv65 < %s | FileCheck %s --check-prefixes=CHECK,V65

declare float @llvm.experimental.constrained.fadd.f32(float, float, metadata, metadata)
declare float @llvm.experimental.constrained.fsub.f32(float, float, metadata, metadata)
declare float @llvm.experimental.constrained.fmul.f32(float, float, metadata, metadata)
declare float @llvm.experimental.constrained.fma.f32(float, float, float, metadata, metadata)
declare double @llvm.experimental.constrained.fadd.f64(double, double, metadata, metadata)
declare double @llvm.experimental.constrained.fsub.f64(double, double, metadata, metadata)
declare double @llvm.experimental.constrained.fmul.f64(double, double, metadata, metadata)

; CHECK-LABEL: fadd_f32:
; CHECK: r0 = sfadd(r0,r1)
define float @fadd_f32(float %a, float %b) {
  %r = call float @llvm.experimental.constrained.fadd.f32(float %a, float %b, metadata !"round.dynamic", metadata !"fpexcept.strict")
  ret float %r
}

; CHECK-LABEL: fsub_f32:
; CHECK: r0 = sfsub(r0,r1)
define float @fsub_f32(float %a, float %b) {
  %r = call float @llvm.experimental.constrained.fsub.f32(float %a, float %b, metadata !"round.dynamic", metadata !"fpexcept.strict")
  ret float %r
}

; CHECK-LABEL: fmul_f32:
; CHECK: r0 = sfmpy(r0,r1)
define float @fmul_f32(float %a, float %b) {
  %r = call float @llvm.experimental.constrained.fmul.f32(float %a, float %b, metadata !"round.dynamic", metadata !"fpexcept.strict")
  ret float %r
}

; CHECK-LABEL: fma_f32:
; CHECK: r2 += sfmpy(r0,r1)
define float @fma_f32(float %a, float %b, float %c) {
  %r = call float @llvm.experimental.constrained.fma.f32(float %a, float %b, float %c, metadata !"round.dynamic", metadata !"fpexcept.strict")
  ret float %r
}

; V68-LABEL: fadd_f64:
; V68: dfadd(r1:0,r3:2)
; V65-LABEL: fadd_f64:
; V65: call __hexagon_adddf3
define double @fadd_f64(double %a, double %b) {
  %r = call double @llvm.experimental.constrained.fadd.f64(double %a, double %b, metadata !"round.dynamic", metadata !"fpexcept.strict")
  ret double %r
}

; V68-LABEL: fmul_f64:
; V68: dfmpyfix(r1:0,r3:2)
; V65-LABEL: fmul_f64:
; V65: call __hexagon_muldf3
define double @fmul_f64(double %a, double %b) {
  %r = call double @llvm.experimental.constrained.fmul.f64(double %a, double %b, metadata !"round.dynamic", metadata !"fpexcept.strict")
  ret double %r
}

; An unused strict operation keeps its instruction, so that its exception flags
; are raised.
; CHECK-LABEL: dead_fmul:
; CHECK: sfmpy(r0,r1)
define void @dead_fmul(float %a, float %b) {
  %r = call float @llvm.experimental.constrained.fmul.f32(float %a, float %b, metadata !"round.dynamic", metadata !"fpexcept.strict")
  ret void
}

; An unused operation that is not constrained is still removed.
; CHECK-LABEL: dead_plain_fmul:
; CHECK-NOT: sfmpy
define void @dead_plain_fmul(float %a, float %b) {
  %r = fmul float %a, %b
  ret void
}
