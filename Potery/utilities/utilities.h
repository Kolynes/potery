#ifndef __UTILITIES__
#define __UTILITIES__

#import <Foundation/Foundation.h>
#import <Metal/Metal.h>

#include <array>
#include <cstdint>
#include <exception>
#include <string>
#include <string_view>

#include "../abi/abi.h"
#include "../exceptions/exceptions.h"

class MetalDevice;
class BufferSlice;

template<typename T>
struct VectorValue {
    T x, y, z;

    VectorValue(T x, T y, T z): x(x), y(y), z(z) {}
};

const std::array<std::string_view, 2> split_function_name_at_point(std::string_view);


void record_failure(potery_exception_code code, const char* name, const char* message) noexcept;

template <typename Body>
bool guarded(Body&& body) noexcept
{
    try {
        @autoreleasepool {
            @try {
                body();
                return true;
            } @catch (NSException* exception) {
                record_failure(POTERY_EXCEPTION_OBJECTIVE_C, "Objective-C Exception", exception.reason.UTF8String);
            }
        }
    } catch (const ApplicationPoteryBridgeBaseException& e) {
        handle_exception(e);
    } catch (const std::exception& e) {
        record_failure(POTERY_EXCEPTION_UNEXPECTED, "Unexpected Failure", e.what());
    } catch (...) {
        record_failure(POTERY_EXCEPTION_UNEXPECTED, "Unexpected Failure", "Unknown exception");
    }
    return false;
}

template <typename Pointer>
void require(Pointer* pointer, const char* argument_name)
{
    if (!pointer) {
        throw InvalidArgumentException(std::string(argument_name) + " is NULL");
    }
}

MetalDevice& to_device_manager(potery_device_manager* device_manager);

id<MTLBuffer> to_buffer(potery_buffer* buffer);

BufferSlice to_slice(const potery_buffer_slice& slice);

#endif
