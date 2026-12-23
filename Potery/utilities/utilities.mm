#include "utilities.h"
#include <string_view>
#include <array>
#include "../buffer/buffer.h"
#include "../device/device.h"
#include "../exceptions/exceptions.h"

const std::array<std::string_view, 2> split_function_name_at_point(std::string_view name)
{
    const size_t dot_position = name.find_first_of(".");
    if (dot_position == name.npos) {
        throw InvalidArgumentException("Function name missing '.' delimiter");
    }
    return {
        name.substr(0, dot_position),
        name.substr(dot_position + 1)
    };
}

void record_failure(potery_exception_code code, const char* name, const char* message) noexcept
{
    try {
        handle_exception(ApplicationPoteryBridgeBaseException(name, message ? message : "", code));
    } catch (...) {
    }
}

MetalDevice& to_device_manager(potery_device_manager* device_manager)
{
    require(device_manager, "device_manager");
    return *reinterpret_cast<MetalDevice*>(device_manager);
}

id<MTLBuffer> to_buffer(potery_buffer* buffer)
{
    return (__bridge id<MTLBuffer>)static_cast<void*>(buffer);
}

BufferSlice to_slice(const potery_buffer_slice& slice)
{
    return BufferBuilder(to_buffer(slice.buffer), slice.offset).build(slice.size);
}
