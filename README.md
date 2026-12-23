# Potery

Potery is a solo attempt at exposing a simple, language-agnostic C ABI for Metal devices. The direction is machine learning: the goal is a small, stable surface that any language with a C FFI can use to run compute work on Apple GPUs, without touching Objective-C or Swift.

It is early and experimental. The ABI will change.

## What it does today

- Opens a Metal device through a device manager.
- Compiles Metal Shading Language source into named libraries at runtime.
- Allocates shared GPU buffers and carves them into slices.
- Runs a compute function over a set of buffer slices.
- Reports errors through a last-exception API instead of throwing across the boundary.

The whole public surface is one header: [Potery/abi/abi.h](Potery/abi/abi.h).

## Example

Add two float arrays on the GPU. The shader is in [test/add.metal](test/add.metal).

```c
#include "abi/abi.h"

potery_device_manager* dm = potery_make_device_manager();
potery_device_manager_load_library(dm, "math", add_metal_source);

const size_t count = 4;
const size_t slice_size = count * sizeof(float);

potery_buffer* buffer = potery_device_manager_create_buffer(dm, 3 * slice_size);
potery_buffer_builder builder = potery_buffer_builder_create(buffer, 0);
potery_buffer_slice slices[3];
for (int i = 0; i < 3; ++i) potery_buffer_builder_build(&builder, slice_size, &slices[i]);

float a[] = {1, 2, 3, 4};
float b[] = {10, 20, 30, 40};
potery_buffer_slice_write(&slices[0], (const uint8_t*)a, sizeof a);
potery_buffer_slice_write(&slices[1], (const uint8_t*)b, sizeof b);

potery_vector_value thread_groups = {(uint32_t)count, 1, 1};
potery_vector_value threads_per_group = {1, 1, 1};
potery_device_manager_compute(dm, "math.add", slices, 3, thread_groups, threads_per_group);

float* out = (float*)potery_buffer_slice_data(&slices[2]);  // 11 22 33 44

potery_buffer_release(buffer);
potery_device_manager_destroy(dm);
```

Compute functions are addressed as `library.function`, and slices are bound to the shader's buffer arguments in order.

## Error handling

Calls that can fail return `false` or `NULL`. The details are then available from:

```c
uint32_t    potery_last_exception_code(void);
const char* potery_last_exception_name(void);
const char* potery_last_exception_message(void);
void        potery_clear_last_exception(void);
```

Codes are listed in `potery_exception_code` in the header.

## Building

Requires macOS with Xcode command line tools.

| Command | Result |
| --- | --- |
| `make dylib` | `build/libpotery.dylib` |
| `make object` | `build/libpotery.o`, a single relocatable object for static linking |
| `make test` | Runs the tests in `test/` |
| `make repl` | Opens a C++ REPL with the library loaded |
| `make clean` | Removes build outputs |

`make test` and `make repl` need `clang-repl` from Homebrew LLVM (`brew install llvm`). Set `CLANG_REPL` if it lives somewhere other than `/opt/homebrew/opt/llvm/bin/clang-repl`.

When linking against `libpotery.o`, also link `-framework Metal -framework Foundation -lc++ -lobjc`.

## Direction

The aim is to grow this into a foundation for machine learning workloads: tensor storage on top of buffer slices, a library of compute kernels, and bindings from other languages built on the C ABI.
