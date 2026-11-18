// RUN: %clang_cc1 -triple hexagon-unknown-linux-elf -emit-llvm -o - -verify %s | FileCheck %s
// RUN: %clang_cc1 -triple hexagon-unknown-linux-elf -emit-llvm -o - -verify -ffp-exception-behavior=strict %s | FileCheck %s --check-prefix=STRICT
// expected-no-diagnostics

// Floating-point operations are not constrained unless FP exceptions are
// enabled.
// CHECK-LABEL: define{{.*}} float @plain_mul(
// CHECK: fmul float
// STRICT-LABEL: define{{.*}} float @plain_mul(
// STRICT: call float @llvm.experimental.constrained.fmul.f32(
float plain_mul(float a, float b) { return a * b; }

// The FENV_ACCESS pragma is honored on Hexagon, so the operation is not
// speculated past control flow.
#pragma STDC FENV_ACCESS ON

// CHECK-LABEL: define{{.*}} float @fenv_mul(
// CHECK: call float @llvm.experimental.constrained.fmul.f32(
float fenv_mul(float a, float b) { return a * b; }
