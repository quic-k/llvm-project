; A constrained multiply is only executed on the path that uses it. It is not
; speculated above the branch, so it does not raise its exception flags on the
; other path.

; RUN: llc -mtriple=hexagon -mcpu=hexagonv68 < %s | FileCheck %s

declare float @llvm.experimental.constrained.fmul.f32(float, float, metadata, metadata)

; CHECK-LABEL: spec:
; CHECK-NOT: sfmpy
; CHECK: cmp.eq(r1,#0)
; CHECK: jumpr:nt r31
; CHECK: sfmpy(r1,r1)
define float @spec(float %xf, i32 %big) {
entry:
  %c = icmp eq i32 %big, 0
  br i1 %c, label %slow, label %fast

fast:
  ret float 1.5

slow:
  %m = call float @llvm.experimental.constrained.fmul.f32(float %xf, float %xf, metadata !"round.dynamic", metadata !"fpexcept.strict")
  ret float %m
}
