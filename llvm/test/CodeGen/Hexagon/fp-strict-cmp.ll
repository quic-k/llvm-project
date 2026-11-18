; Constrained (strict) floating-point compares are lowered to ordinary compares
; and select the same compare instructions.

; RUN: llc -mtriple=hexagon -mcpu=hexagonv68 < %s | FileCheck %s

declare i1 @llvm.experimental.constrained.fcmp.f32(float, float, metadata, metadata)
declare i1 @llvm.experimental.constrained.fcmps.f32(float, float, metadata, metadata)
declare i1 @llvm.experimental.constrained.fcmp.f64(double, double, metadata, metadata)
declare i1 @llvm.experimental.constrained.fcmps.f64(double, double, metadata, metadata)

; CHECK-LABEL: fcmp_oeq_f32:
; CHECK: p0 = sfcmp.eq(r0,r1)
define i32 @fcmp_oeq_f32(float %a, float %b) {
  %c = call i1 @llvm.experimental.constrained.fcmp.f32(float %a, float %b, metadata !"oeq", metadata !"fpexcept.strict")
  %r = zext i1 %c to i32
  ret i32 %r
}

; CHECK-LABEL: fcmps_ogt_f32:
; CHECK: p0 = sfcmp.gt(r0,r1)
define i32 @fcmps_ogt_f32(float %a, float %b) {
  %c = call i1 @llvm.experimental.constrained.fcmps.f32(float %a, float %b, metadata !"ogt", metadata !"fpexcept.strict")
  %r = zext i1 %c to i32
  ret i32 %r
}

; CHECK-LABEL: fcmps_olt_f32:
; CHECK: p0 = sfcmp.gt(r1,r0)
define i32 @fcmps_olt_f32(float %a, float %b) {
  %c = call i1 @llvm.experimental.constrained.fcmps.f32(float %a, float %b, metadata !"olt", metadata !"fpexcept.strict")
  %r = zext i1 %c to i32
  ret i32 %r
}

; CHECK-LABEL: fcmp_uno_f32:
; CHECK: p0 = sfcmp.uo(r0,r1)
define i32 @fcmp_uno_f32(float %a, float %b) {
  %c = call i1 @llvm.experimental.constrained.fcmp.f32(float %a, float %b, metadata !"uno", metadata !"fpexcept.strict")
  %r = zext i1 %c to i32
  ret i32 %r
}

; CHECK-LABEL: fcmps_oge_f64:
; CHECK: p0 = dfcmp.ge(r1:0,r3:2)
define i32 @fcmps_oge_f64(double %a, double %b) {
  %c = call i1 @llvm.experimental.constrained.fcmps.f64(double %a, double %b, metadata !"oge", metadata !"fpexcept.strict")
  %r = zext i1 %c to i32
  ret i32 %r
}

; Every predicate is lowered, for both the quiet and the signaling compare.
; CHECK-LABEL: fcmp_all_f32:
define i32 @fcmp_all_f32(float %a, float %b) {
  %c0 = call i1 @llvm.experimental.constrained.fcmp.f32(float %a, float %b, metadata !"ueq", metadata !"fpexcept.strict")
  %c1 = call i1 @llvm.experimental.constrained.fcmp.f32(float %a, float %b, metadata !"une", metadata !"fpexcept.strict")
  %c2 = call i1 @llvm.experimental.constrained.fcmps.f32(float %a, float %b, metadata !"ule", metadata !"fpexcept.strict")
  %c3 = call i1 @llvm.experimental.constrained.fcmps.f32(float %a, float %b, metadata !"ord", metadata !"fpexcept.strict")
  %z0 = zext i1 %c0 to i32
  %z1 = zext i1 %c1 to i32
  %z2 = zext i1 %c2 to i32
  %z3 = zext i1 %c3 to i32
  %s0 = add i32 %z0, %z1
  %s1 = add i32 %z2, %z3
  %r = add i32 %s0, %s1
  ret i32 %r
}
