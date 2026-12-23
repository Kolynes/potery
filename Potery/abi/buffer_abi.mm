#import <Foundation/Foundation.h>
#import <Metal/Metal.h>

#include <cstdint>
#include <span>

#include "abi.h"
#include "../buffer/buffer.h"
#include "../utilities/utilities.h"

extern "C" {

void potery_buffer_release(potery_buffer* buffer)
{
    guarded([&] {
        (void)CFBridgingRelease(static_cast<void*>(buffer));
    });
}

potery_buffer_builder potery_buffer_builder_create(potery_buffer* buffer, size_t offset)
{
    return potery_buffer_builder{buffer, offset};
}

bool potery_buffer_builder_build(potery_buffer_builder* builder, size_t size, potery_buffer_slice* out_slice)
{
    return guarded([&] {
        require(builder, "builder");
        require(out_slice, "out_slice");
        const BufferSlice slice = BufferBuilder(to_buffer(builder->buffer), builder->offset).build(size);
        *out_slice = potery_buffer_slice{builder->buffer, slice.get_offset(), slice.get_size()};
        builder->offset = slice.get_offset() + slice.get_size();
    });
}

bool potery_buffer_slice_write(const potery_buffer_slice* slice, const uint8_t* data, size_t data_length)
{
    return guarded([&] {
        require(slice, "slice");
        if (data_length > 0) {
            require(data, "data");
        }
        BufferSlice target = to_slice(*slice);
        target = std::span<const uint8_t>(data, data_length);
    });
}

uint8_t* potery_buffer_slice_data(const potery_buffer_slice* slice)
{
    uint8_t* data = nullptr;
    guarded([&] {
        require(slice, "slice");
        data = to_slice(*slice).data().data();
    });
    return data;
}

}
