# Select the NDK's libc++ metadata before CMake probes the host for import std.
if(CMAKE_VERSION VERSION_GREATER_EQUAL 4.5 AND NOT DEFINED CMAKE_CXX_STDLIB_MODULES_JSON)
    set(ndk_libcxx_json "${ANDROID_TOOLCHAIN_ROOT}/lib/x86_64-unknown-linux-gnu/libc++.modules.json")
    if(EXISTS "${ndk_libcxx_json}")
        set(CMAKE_CXX_STDLIB_MODULES_JSON "${ndk_libcxx_json}")
    endif()
endif()
