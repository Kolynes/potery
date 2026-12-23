#include <cstdint>
#include <string>

#include "abi.h"
#include "../exceptions/exceptions.h"

namespace {
thread_local std::string last_exception_name;
thread_local std::string last_exception_message;
thread_local uint32_t last_exception_code = POTERY_EXCEPTION_NONE;
}

void handle_exception(const ApplicationPoteryBridgeBaseException& e) noexcept
{
    try {
        last_exception_name = e.get_name();
        last_exception_message = e.get_message();
        last_exception_code = e.get_code();
    } catch (...) {
        last_exception_name.clear();
        last_exception_message.clear();
        last_exception_code = e.get_code();
    }
}

extern "C" {

const char* potery_last_exception_name(void)
{
    return last_exception_name.c_str();
}

const char* potery_last_exception_message(void)
{
    return last_exception_message.c_str();
}

size_t potery_last_exception_message_length(void)
{
    return last_exception_message.length();
}

uint32_t potery_last_exception_code(void)
{
    return last_exception_code;
}

void potery_clear_last_exception(void)
{
    last_exception_name.clear();
    last_exception_message.clear();
    last_exception_code = POTERY_EXCEPTION_NONE;
}

}
