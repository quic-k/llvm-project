; Constrained (strict) conversions select the same instructions as the
; non-constrained conversions. Half-precision and bfloat16 conversions use the
; same library calls and sequences.

; RUN: llc -mtriple=hexagon -mcpu=hexagonv68 < %s | FileCheck %s

declare float @llvm.experimental.constrained.sitofp.f32.i32(i32, metadata, metadata)
declare double @llvm.experimental.constrained.uitofp.f64.i64(i64, metadata, metadata)
declare i32 @llvm.experimental.constrained.fptosi.i32.f32(float, metadata)
declare i64 @llvm.experimental.constrained.fptoui.i64.f64(double, metadata)
declare double @llvm.experimental.constrained.fpext.f64.f32(float, metadata)
declare float @llvm.experimental.constrained.fptrunc.f32.f64(double, metadata, metadata)
declare half @llvm.experimental.constrained.fptrunc.f16.f32(float, metadata, metadata)
declare float @llvm.experimental.constrained.fpext.f32.f16(half, metadata)
declare bfloat @llvm.experimental.constrained.fptrunc.bf16.f32(float, metadata, metadata)

; CHECK-LABEL: s2f:
; CHECK: convert_w2sf(r0)
define float @s2f(i32 %a) {
  %r = call float @llvm.experimental.constrained.sitofp.f32.i32(i32 %a, metadata !"round.dynamic", metadata !"fpexcept.strict")
  ret float %r
}

; CHECK-LABEL: u2d:
; CHECK: convert_ud2df(r1:0)
define double @u2d(i64 %a) {
  %r = call double @llvm.experimental.constrained.uitofp.f64.i64(i64 %a, metadata !"round.dynamic", metadata !"fpexcept.strict")
  ret double %r
}

; CHECK-LABEL: f2s:
; CHECK: convert_sf2w(r0):chop
define i32 @f2s(float %a) {
  %r = call i32 @llvm.experimental.constrained.fptosi.i32.f32(float %a, metadata !"fpexcept.strict")
  ret i32 %r
}

; CHECK-LABEL: d2u:
; CHECK: convert_df2ud(r1:0):chop
define i64 @d2u(double %a) {
  %r = call i64 @llvm.experimental.constrained.fptoui.i64.f64(double %a, metadata !"fpexcept.strict")
  ret i64 %r
}

; CHECK-LABEL: ext:
; CHECK: convert_sf2df(r0)
define double @ext(float %a) {
  %r = call double @llvm.experimental.constrained.fpext.f64.f32(float %a, metadata !"fpexcept.strict")
  ret double %r
}

; CHECK-LABEL: trunc:
; CHECK: convert_df2sf(r1:0)
define float @trunc(double %a) {
  %r = call float @llvm.experimental.constrained.fptrunc.f32.f64(double %a, metadata !"round.dynamic", metadata !"fpexcept.strict")
  ret float %r
}

; CHECK-LABEL: h1:
; CHECK: call __truncsfhf2
define half @h1(float %a) {
  %r = call half @llvm.experimental.constrained.fptrunc.f16.f32(float %a, metadata !"round.dynamic", metadata !"fpexcept.strict")
  ret half %r
}

; CHECK-LABEL: h2:
; CHECK: call __extendhfsf2
define float @h2(half %a) {
  %r = call float @llvm.experimental.constrained.fpext.f32.f16(half %a, metadata !"fpexcept.strict")
  ret float %r
}

; CHECK-LABEL: b1:
; CHECK: sfclass
define bfloat @b1(float %a) {
  %r = call bfloat @llvm.experimental.constrained.fptrunc.bf16.f32(float %a, metadata !"round.dynamic", metadata !"fpexcept.strict")
  ret bfloat %r
}

; CHECK-LABEL: bf2f:
; CHECK: call __extendbfsf2
define float @bf2f(bfloat %a) {
  %r = call float @llvm.experimental.constrained.fpext.f32.bf16(bfloat %a, metadata !"fpexcept.strict")
  ret float %r
}
