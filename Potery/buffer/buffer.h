#ifndef __BUFFER_H
#define __BUFFER_H

#include <vector>
#include <span>
#include <cstdint>
#include <memory>
#import <Metal/Metal.h>

 id<MTLBuffer> asserted_buffer( id<MTLBuffer> buffer, const size_t offset, const size_t size);

class BufferSlice {
   id<MTLBuffer> buffer;
    size_t offset;
    size_t size;
    BufferSlice(
       id<MTLBuffer> buffer,
        size_t offset,
        size_t size
    ) : buffer(asserted_buffer(buffer, offset, size)), offset(offset), size(size) {
    }
public:
    BufferSlice() : buffer(nullptr), offset(0), size(0) {}
    friend class BufferBuilder;
    size_t get_offset() const { return offset; }
    size_t get_size() const { return size; }
   id<MTLBuffer> get_buffer() const { return buffer; }

    void operator=(std::span<const uint8_t>);
    std::span<uint8_t> data() const;
};

class BufferBuilder{
   id<MTLBuffer> buffer;
    size_t offset;
public:
    BufferBuilder(id<MTLBuffer> buffer, size_t offset = 0) :
        buffer(buffer),
        offset(offset) {}

    BufferSlice build(size_t size);
};

#endif
