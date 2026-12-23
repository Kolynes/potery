#import <Metal/Metal.h>

#include <cstdint>
#include <vector>

#include "abi.h"
#include "../buffer/buffer.h"
#include "../device/device.h"
#include "../utilities/utilities.h"

extern "C" {

potery_device_manager* potery_make_device_manager(void)
{
    potery_device_manager* device_manager = nullptr;
    guarded([&] {
        device_manager = reinterpret_cast<potery_device_manager*>(new MetalDevice());
    });
    return device_manager;
}

void potery_device_manager_destroy(potery_device_manager* device_manager)
{
    guarded([&] {
        delete reinterpret_cast<MetalDevice*>(device_manager);
    });
}

bool potery_device_manager_load_library(potery_device_manager* device_manager, const char* name, const char* source_code)
{
    return guarded([&] {
        require(name, "name");
        require(source_code, "source_code");
        to_device_manager(device_manager).load_library(name, source_code);
    });
}

potery_buffer* potery_device_manager_create_buffer(potery_device_manager* device_manager, size_t length)
{
    potery_buffer* buffer = nullptr;
    guarded([&] {
        id<MTLBuffer> metal_buffer = to_device_manager(device_manager).create_buffer(length);
        buffer = static_cast<potery_buffer*>((__bridge_retained void*)metal_buffer);
    });
    return buffer;
}

bool potery_device_manager_compute(potery_device_manager* device_manager,
                                   const char* function_name,
                                   const potery_buffer_slice* arguments,
                                   size_t argument_count,
                                   potery_vector_value thread_groups,
                                   potery_vector_value threads_per_group)
{
    return guarded([&] {
        require(function_name, "function_name");
        if (argument_count > 0) {
            require(arguments, "arguments");
        }
        MetalDevice& metal_device = to_device_manager(device_manager);

        std::vector<BufferSlice> slices;
        slices.reserve(argument_count);
        for (size_t index = 0; index < argument_count; ++index) {
            slices.push_back(to_slice(arguments[index]));
        }

        metal_device.compute(function_name,
                             slices,
                             VectorValue<uint32_t>(thread_groups.x, thread_groups.y, thread_groups.z),
                             VectorValue<uint32_t>(threads_per_group.x, threads_per_group.y, threads_per_group.z));
    });
}

}
