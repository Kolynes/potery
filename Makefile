LIB     := build/libpotery.dylib
OBJ     := build/libpotery.o
SOURCES := $(wildcard Potery/*/*.mm)
HEADERS := $(wildcard Potery/*/*.h)
TESTS   := $(wildcard test/*.cpp)

CLANG_REPL ?= /opt/homebrew/opt/llvm/bin/clang-repl

REPL := DYLD_INSERT_LIBRARIES=$(LIB) $(CLANG_REPL) \
        -Xcc -isysroot -Xcc $(shell xcrun --sdk macosx --show-sdk-path) \
        -Xcc -IPotery -Xcc -include -Xcc abi/abi.h

.PHONY: dylib object test repl clean

dylib: $(LIB)

$(LIB): $(SOURCES) $(HEADERS)
	@mkdir -p build
	xcrun --sdk macosx clang++ -std=gnu++20 -fobjc-arc -g -IPotery -dynamiclib \
		$(SOURCES) -framework Metal -framework Foundation -o $@

object: $(OBJ)

$(OBJ): $(SOURCES) $(HEADERS)
	@mkdir -p build
	xcrun --sdk macosx clang++ -std=gnu++20 -fobjc-arc -g -IPotery -r -nostdlib \
		$(SOURCES) -o $@

test: $(LIB)
	@for t in $(TESTS); do \
		echo "== $$t"; \
		$(REPL) -Xcc -I$$(dirname $$t) < $$t 2> build/test.log; status=$$?; \
		cat build/test.log >&2; \
		if [ $$status -ne 0 ] || grep -q 'error:' build/test.log; then echo "FAILED: $$t"; exit 1; fi; \
		echo "passed: $$t"; \
	done

repl: $(LIB)
	@$(REPL)

clean:
	rm -rf build/libpotery.o build/libpotery.dylib build/libpotery.dylib.dSYM build/test.log
