#include "buffer.h"
#include "../exceptions/exceptions.h"
#include <memory>
#include <cstring>
#import <Metal/Metal.h>

 id<MTLBuffer> asserted_buffer( id<MTLBuffer> buffer, const size_t offset, const size_t size)
{
    if (!buffer) { throw BufferNotAllocatedException(); }
    auto length = [buffer length];
    if (offset > length || size > length - offset) { throw BufferSliceOutOfBoundsException(); }
    if (buffer.storageMode != MTLStorageModeShared) { throw BufferNotSharedException(); }
    return buffer;
}


void BufferSlice::operator=(std::span<const uint8_t> data)
{
    if (data.size() > size) { throw BufferOverflowException(); }
    if (!buffer) { throw BufferNotAllocatedException(); }
    auto contents = (uint8_t*)[buffer contents];
    memmove(contents + offset, data.data(), data.size());
}

std::span<uint8_t> BufferSlice::data() const
{
    if (!buffer) { throw BufferNotAllocatedException(); }
    return std::span((uint8_t*)[buffer contents] + offset, size);
}

BufferSlice BufferBuilder::build(size_t size)
{
    auto slice = BufferSlice(buffer, offset, size);
    offset += size;
    return slice;
}
