#ifndef __EXCEPTIONS__
#define __EXCEPTIONS__

#include <exception>
#include <string>
#include <string_view>

#include "../abi/abi.h"

class ApplicationPoteryBridgeBaseException : public std::exception {
private:
  std::string name;
  std::string message;
  std::string description;
  potery_exception_code code;

public:
  ApplicationPoteryBridgeBaseException(std::string_view exception_name,
                                       std::string_view exception_message,
                                       potery_exception_code exception_code)
      : name(exception_name), message(exception_message),
        description(name + ": " + message), code(exception_code) {}

  const std::string &get_name() const { return name; }
  const std::string &get_message() const { return message; }
  const char *what() const noexcept override { return description.c_str(); }
  potery_exception_code get_code() const { return code; }
};

class DeviceNotFoundException : public ApplicationPoteryBridgeBaseException {
public:
  DeviceNotFoundException(std::string_view message)
      : ApplicationPoteryBridgeBaseException(
            "Device Not found", message, POTERY_EXCEPTION_DEVICE_NOT_FOUND) {}
};

class LibraryNotFoundException : public ApplicationPoteryBridgeBaseException {
public:
  LibraryNotFoundException(std::string_view library_name)
      : ApplicationPoteryBridgeBaseException(
            "Library Not found", library_name,
            POTERY_EXCEPTION_LIBRARY_NOT_FOUND) {}
};

class FunctionNotFoundException : public ApplicationPoteryBridgeBaseException {
public:
  FunctionNotFoundException(std::string_view function_name)
      : ApplicationPoteryBridgeBaseException(
            "Function Not found", function_name,
            POTERY_EXCEPTION_FUNCTION_NOT_FOUND) {}
};

class InvalidArgumentException : public ApplicationPoteryBridgeBaseException {
public:
  InvalidArgumentException(std::string_view message)
      : ApplicationPoteryBridgeBaseException(
            "Invalid Argument", message, POTERY_EXCEPTION_INVALID_ARGUMENT) {}
};

class LibraryLoadFailureException
    : public ApplicationPoteryBridgeBaseException {
public:
  LibraryLoadFailureException(std::string_view message)
      : ApplicationPoteryBridgeBaseException(
            "Library Load Failure", message,
            POTERY_EXCEPTION_LIBRARY_LOAD_FAILURE) {}
};

class FunctionLoadFailureException
    : public ApplicationPoteryBridgeBaseException {
public:
  FunctionLoadFailureException(std::string_view message)
      : ApplicationPoteryBridgeBaseException(
            "Function Load Failure", message,
            POTERY_EXCEPTION_FUNCTION_LOAD_FAILURE) {}
};

class ComputeException : public ApplicationPoteryBridgeBaseException {
public:
  ComputeException(std::string_view message)
      : ApplicationPoteryBridgeBaseException("Compute Failure", message,
                                             POTERY_EXCEPTION_COMPUTE_FAILURE) {
  }
};

class BufferOverflowException : public ApplicationPoteryBridgeBaseException {
public:
  BufferOverflowException()
      : ApplicationPoteryBridgeBaseException("Buffer Overflow",
                                             "Buffer size has been surpassed",
                                             POTERY_EXCEPTION_BUFFER_OVERFLOW) {
  }
};

class BufferSliceOutOfBoundsException
    : public ApplicationPoteryBridgeBaseException {
public:
  BufferSliceOutOfBoundsException()
      : ApplicationPoteryBridgeBaseException(
            "Buffer Slice Out of Bounds",
            "Buffer slice is out of bounds of the buffer",
            POTERY_EXCEPTION_BUFFER_SLICE_OUT_OF_BOUNDS) {}
};

class BufferAllocationException : public ApplicationPoteryBridgeBaseException {
public:
  BufferAllocationException(std::string_view message)
      : ApplicationPoteryBridgeBaseException(
            "Buffer Allocation Failure", message,
            POTERY_EXCEPTION_BUFFER_ALLOCATION_FAILURE) {}
};

class BufferNotAllocatedException
    : public ApplicationPoteryBridgeBaseException {
public:
  BufferNotAllocatedException()
      : ApplicationPoteryBridgeBaseException(
            "Buffer Not Allocated", "Buffer has not been allocated yet",
            POTERY_EXCEPTION_BUFFER_NOT_ALLOCATED) {}
};

class BufferNotSharedException : public ApplicationPoteryBridgeBaseException {
public:
  BufferNotSharedException()
      : ApplicationPoteryBridgeBaseException(
            "Buffer Not Shared", "Buffer is not in shared storage mode",
            POTERY_EXCEPTION_BUFFER_NOT_SHARED) {}
};

#endif
