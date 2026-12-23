#ifndef __DEVICE__
#define __DEVICE__

#include <unordered_map>
#include <string>
#include <string_view>
#include <list>
#include <functional>
#include <cstdint>

#include "../utilities/utilities.h"
#include "../buffer/buffer.h"

#import <Metal/Metal.h>


struct ComputeFunction
{
    id<MTLComputePipelineState> pipeline_state = nil;
    size_t required_buffer_count = 0;
};

class MetalDevice
{
private:
    id<MTLDevice> device;
    id<MTLCommandQueue> command_queue;

    std::unordered_map<std::string, id<MTLLibrary>> libraries;
    std::unordered_map<std::string, std::unordered_map<std::string, ComputeFunction>> functions;

    ComputeFunction load_function(id<MTLLibrary> library, std::string_view function_name);
    const id<MTLLibrary> get_library(std::string_view name) const;
    ComputeFunction get_function(std::string_view name) const;
    const id<MTLDevice> get_device() const;
public:
    MetalDevice();
    MetalDevice(const MetalDevice&) = delete;
    MetalDevice& operator=(const MetalDevice&) = delete;
    ~MetalDevice() = default;


    id<MTLBuffer> create_buffer(size_t length);

    void load_library(std::string_view name, std::string_view source_code);

    void compute(std::string_view name, const std::span<BufferSlice> arguments, VectorValue<uint32_t> thread_groups, VectorValue<uint32_t> threads_per_group);
};

#endif
