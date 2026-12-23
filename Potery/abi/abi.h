#ifndef POTERY_ABI_H
#define POTERY_ABI_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif


typedef enum potery_exception_code {
    POTERY_EXCEPTION_NONE = 0,

    POTERY_EXCEPTION_DEVICE_NOT_FOUND = 1,
    POTERY_EXCEPTION_LIBRARY_NOT_FOUND = 2,
    POTERY_EXCEPTION_FUNCTION_NOT_FOUND = 3,
    POTERY_EXCEPTION_INVALID_ARGUMENT = 4,
    POTERY_EXCEPTION_LIBRARY_LOAD_FAILURE = 5,
    POTERY_EXCEPTION_FUNCTION_LOAD_FAILURE = 6,
    POTERY_EXCEPTION_COMPUTE_FAILURE = 7,
    POTERY_EXCEPTION_BUFFER_OVERFLOW = 8,
    POTERY_EXCEPTION_BUFFER_SLICE_OUT_OF_BOUNDS = 9,
    POTERY_EXCEPTION_BUFFER_ALLOCATION_FAILURE = 10,
    POTERY_EXCEPTION_BUFFER_NOT_ALLOCATED = 11,
    POTERY_EXCEPTION_BUFFER_NOT_SHARED = 12,

    POTERY_EXCEPTION_UNEXPECTED = 100,
    POTERY_EXCEPTION_OBJECTIVE_C = 101
} potery_exception_code;

const char* potery_last_exception_name(void);

const char* potery_last_exception_message(void);

size_t potery_last_exception_message_length(void);

uint32_t potery_last_exception_code(void);

void potery_clear_last_exception(void);


typedef struct potery_device_manager potery_device_manager;

typedef struct potery_vector_value {
    uint32_t x;
    uint32_t y;
    uint32_t z;
} potery_vector_value;

potery_device_manager* potery_make_device_manager(void);

void potery_device_manager_destroy(potery_device_manager* device_manager);

bool potery_device_manager_load_library(potery_device_manager* device_manager, const char* name, const char* source_code);


typedef struct potery_buffer potery_buffer;

typedef struct potery_buffer_slice {
    potery_buffer* buffer;
    size_t offset;
    size_t size;
} potery_buffer_slice;

typedef struct potery_buffer_builder {
    potery_buffer* buffer;
    size_t offset;
} potery_buffer_builder;

potery_buffer* potery_device_manager_create_buffer(potery_device_manager* device_manager, size_t length);

void potery_buffer_release(potery_buffer* buffer);

potery_buffer_builder potery_buffer_builder_create(potery_buffer* buffer, size_t offset);

bool potery_buffer_builder_build(potery_buffer_builder* builder, size_t size, potery_buffer_slice* out_slice);

bool potery_buffer_slice_write(const potery_buffer_slice* slice, const uint8_t* data, size_t data_length);

uint8_t* potery_buffer_slice_data(const potery_buffer_slice* slice);


bool potery_device_manager_compute(potery_device_manager* device_manager,
                                   const char* function_name,
                                   const potery_buffer_slice* arguments,
                                   size_t argument_count,
                                   potery_vector_value thread_groups,
                                   potery_vector_value threads_per_group);

#ifdef __cplusplus
}


class ApplicationPoteryBridgeBaseException;

void handle_exception(const ApplicationPoteryBridgeBaseException& e) noexcept;

#endif

#endif
