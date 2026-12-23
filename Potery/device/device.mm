#import <Foundation/Foundation.h>
#include <memory>
#include <unordered_map>
#include <cstring>
#include <stdexcept>
#include <string>
#include <string_view>
#include <cmath>
#include <algorithm>
#include <tuple>

#import <Metal/Metal.h>
#include "device.h"
#include "../exceptions/exceptions.h"
#include "../utilities/utilities.h"

static constexpr size_t max_buffer_arguments = 31;

static NSString* to_nsstring(std::string_view text)
{
    return [[NSString alloc] initWithBytes:text.data()
                                    length:text.size()
                                  encoding:NSUTF8StringEncoding];
}

MetalDevice::MetalDevice()
{
    id<MTLDevice> device = MTLCreateSystemDefaultDevice();
    if (!device) {
        throw DeviceNotFoundException("No Metal device available");
    }
    id<MTLCommandQueue> queue = [device newCommandQueue];
    if (!queue) {
        throw DeviceNotFoundException("Failed to create Metal command queue");
    }
    this->device = device;
    this->command_queue = queue;
}

id<MTLBuffer> MetalDevice::create_buffer(size_t length)
{
    auto full_length = device.maxBufferLength;
    if (full_length == 0) {
        throw BufferAllocationException("Device does not support buffer allocation");
    }
    if (length > full_length) {
        throw BufferAllocationException("Requested buffer length exceeds maximum allowed length");
    }
    id<MTLBuffer> buffer = [device newBufferWithLength:length options:MTLResourceStorageModeShared];
    if (!buffer) {
        throw BufferAllocationException("Failed to allocate Metal buffer");
    }
    return buffer;
}

const id<MTLDevice> MetalDevice::get_device() const
{
    return device;
}

const id<MTLLibrary> MetalDevice::get_library(std::string_view key) const
{
    try {
        return libraries.at(std::string(key));
    } catch (const std::out_of_range& e) {
        throw LibraryNotFoundException(key);
    }
}

ComputeFunction MetalDevice::get_function(std::string_view name) const
{
    auto [library_name, function_name] = split_function_name_at_point(name);
    get_library(library_name);

    try {
        return functions.at(std::string(library_name)).at(std::string(function_name));
    } catch (const std::out_of_range& e) {
        throw FunctionNotFoundException(name);
    }
}

void MetalDevice::load_library(std::string_view name, std::string_view source_code)
{
    NSString *sourceCode = to_nsstring(source_code);
    if (!sourceCode) {
        throw LibraryLoadFailureException("Source code is not valid UTF-8");
    }
    NSError* error = nil;

    id<MTLLibrary> library = [device newLibraryWithSource: sourceCode
                                                  options: nil
                                                    error: &error];

    if (!library) {
        throw LibraryLoadFailureException(error != nil ? [error.localizedDescription UTF8String] : "Library is null");
    }

    std::unordered_map<std::string, ComputeFunction> new_functions;

    for (NSString *functionName in library.functionNames) {
        try {
            const auto new_function = load_function(library, [functionName UTF8String]);
            if (new_function.pipeline_state != nil) {
                new_functions[std::string([functionName UTF8String])] = new_function;
            }
        } catch (const FunctionLoadFailureException& e) {
            throw LibraryLoadFailureException(std::string("Failed to load function '") + [functionName UTF8String] + "': " + e.what());
        }
    }

    functions[std::string(name)] = new_functions;
    libraries[std::string(name)] = library;
}

ComputeFunction MetalDevice::load_function(id<MTLLibrary> library, std::string_view function_name)
{
    NSString *functionName = to_nsstring(function_name);

    if (!functionName) {
        throw FunctionLoadFailureException("Function name is not valid UTF-8");
    }

    if (functionName.length == 0) {
        throw FunctionLoadFailureException("Function name cannot be empty");
    }

    auto function = [library newFunctionWithName: functionName];

    if (!function) {
        return {};
    }

    NSError *error = nil;

    if ([function functionType] != MTLFunctionTypeKernel) {
        return {};
    }

    MTLComputePipelineReflection *reflection = nil;
    id<MTLComputePipelineState> pipelineState = [device newComputePipelineStateWithFunction:function
                                                                                    options:MTLPipelineOptionBindingInfo
                                                                                 reflection:&reflection
                                                                                      error:&error];

    if (!pipelineState) {
        throw FunctionLoadFailureException(std::string("Failed to create compute pipeline state: ") + (error != nil ? [error.localizedDescription UTF8String] : ""));
    }

    size_t required_buffer_count = 0;
    for (id<MTLBinding> binding in reflection.bindings) {
        if (binding.type == MTLBindingTypeBuffer && binding.used) {
            required_buffer_count = std::max(required_buffer_count, static_cast<size_t>(binding.index) + 1);
        }
    }
    return {pipelineState, required_buffer_count};
}

void MetalDevice::compute(std::string_view name, const std::span<BufferSlice> arguments, VectorValue<uint32_t> thread_groups, VectorValue<uint32_t> threads_per_group)
{
    @autoreleasepool {
        const auto function = get_function(name);
        const id<MTLComputePipelineState> pipeline_state = function.pipeline_state;

        if (arguments.size() > max_buffer_arguments) {
            throw ComputeException("Too many buffer arguments: " + std::to_string(arguments.size())
                                   + " given, Metal allows " + std::to_string(max_buffer_arguments));
        }

        if (arguments.size() < function.required_buffer_count) {
            throw ComputeException("Too few buffer arguments: " + std::to_string(arguments.size())
                                   + " given, the kernel uses " + std::to_string(function.required_buffer_count));
        }

        for (const BufferSlice& argument : arguments) {
            if (!argument.get_buffer()) {
                throw BufferNotAllocatedException();
            }
        }

        if (thread_groups.x == 0 || thread_groups.y == 0 || thread_groups.z == 0) {
            throw ComputeException("Thread groups dimensions must be greater than zero");
        }

        if (threads_per_group.x == 0 || threads_per_group.y == 0 || threads_per_group.z == 0) {
            throw ComputeException("Threads per group dimensions must be greater than zero");
        }

        const NSUInteger max_threads = pipeline_state.maxTotalThreadsPerThreadgroup;
        if (threads_per_group.x > max_threads
            || threads_per_group.y > max_threads / threads_per_group.x
            || threads_per_group.z > max_threads / (static_cast<NSUInteger>(threads_per_group.x) * threads_per_group.y)) {
            throw ComputeException("Threads per group exceed the kernel's limit of "
                                   + std::to_string(max_threads) + " threads in total");
        }

        id<MTLCommandBuffer> command_buffer = [command_queue commandBuffer];
        if (!command_buffer) {
            throw ComputeException("Failed to create command buffer");
        }
        id<MTLComputeCommandEncoder> command_encoder = [command_buffer computeCommandEncoder];
        if (!command_encoder) {
            throw ComputeException("Failed to create command encoder");
        }

        [command_encoder setComputePipelineState:pipeline_state];

        for (size_t index = 0; index < arguments.size(); ++index) {
            const BufferSlice& argument = arguments[index];
            [command_encoder setBuffer:argument.get_buffer()
                                offset:argument.get_offset()
                               atIndex:index];
        }

        [command_encoder dispatchThreadgroups:MTLSizeMake(thread_groups.x, thread_groups.y, thread_groups.z)
                        threadsPerThreadgroup:MTLSizeMake(threads_per_group.x, threads_per_group.y, threads_per_group.z)];

        [command_encoder endEncoding];
        [command_buffer commit];
        [command_buffer waitUntilCompleted];

        if (command_buffer.error) {
            throw ComputeException([[command_buffer.error description] UTF8String]);
        }
    }
}
