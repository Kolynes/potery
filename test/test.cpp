#include <stdio.h>
#include <stdlib.h>
#include "shaders.h"

potery_device_manager* device_manager = potery_make_device_manager();
if (!device_manager) printf("make_device_manager failed: %s: %s\n", potery_last_exception_name(), potery_last_exception_message());

if (!potery_device_manager_load_library(device_manager, "math", add_metal_source)) printf("load_library failed: %s: %s\n", potery_last_exception_name(), potery_last_exception_message());

const size_t count = 4;
const size_t slice_size = count * sizeof(float);
potery_buffer* buffer = potery_device_manager_create_buffer(device_manager, 3 * slice_size);
potery_buffer_builder builder = potery_buffer_builder_create(buffer, 0);
potery_buffer_slice slices[3];
for (int i = 0; i < 3; ++i) potery_buffer_builder_build(&builder, slice_size, &slices[i]);

float a[] = {1, 2, 3, 4};
float b[] = {10, 20, 30, 40};
potery_buffer_slice_write(&slices[0], (const uint8_t*)a, sizeof a);
potery_buffer_slice_write(&slices[1], (const uint8_t*)b, sizeof b);

potery_vector_value thread_groups = {(uint32_t)count, 1, 1};
potery_vector_value threads_per_group = {1, 1, 1};
if (!potery_device_manager_compute(device_manager, "math.add", slices, 3, thread_groups, threads_per_group)) printf("compute failed: %s: %s\n", potery_last_exception_name(), potery_last_exception_message());

float* out = (float*)potery_buffer_slice_data(&slices[2]);
printf("out = %g %g %g %g\n", out[0], out[1], out[2], out[3]);

if (out[0] != 11 || out[1] != 22 || out[2] != 33 || out[3] != 44) { printf("wrong result from math.add\n"); exit(1); }

if (potery_device_manager_compute(device_manager, "math.missing", slices, 3, thread_groups, threads_per_group)) { printf("math.missing should not exist\n"); exit(1); }
printf("expected failure: code %u, %s: %s\n", potery_last_exception_code(), potery_last_exception_name(), potery_last_exception_message());
if (potery_last_exception_code() != POTERY_EXCEPTION_FUNCTION_NOT_FOUND) { printf("wrong exception code\n"); exit(1); }

potery_clear_last_exception();
if (potery_last_exception_code() != POTERY_EXCEPTION_NONE) { printf("clear did not reset the code\n"); exit(1); }

potery_buffer_release(buffer);
potery_device_manager_destroy(device_manager);
%quit
