# Unix specific settings (this includes macOS and emscripten)

if(NOT UNIX)
    return()
endif()

list(APPEND SYSTEM_PLATFORM_SOURCES ${SOURCE_DIR}/sys/sys_unix.c)

if(EMSCRIPTEN)
    list(APPEND SYSTEM_PLATFORM_SOURCES ${SOURCE_DIR}/sys/con_passive.c)
else()
    list(APPEND SYSTEM_PLATFORM_SOURCES ${SOURCE_DIR}/sys/con_tty.c)
endif()

if(USE_HTTP)
    list(APPEND CLIENT_PLATFORM_SOURCES ${SOURCE_DIR}/client/cl_http_curl.c)
endif()

list(APPEND COMMON_LIBRARIES
    ${CMAKE_DL_LIBS}    # Dynamic loader
    m                   # Math library
)

# QNX has dlopen/dlsym in libc (no libdl) and sockets in libsocket.
if(CMAKE_C_COMPILER MATCHES "qnx")
    list(REMOVE_ITEM COMMON_LIBRARIES dl)
    list(APPEND COMMON_LIBRARIES socket)
    # QNX libc exports mq_* stubs that return ENOSYS. libmq must be a direct
    # dependency of the executable so its implementations win over the libc
    # stubs for libs3input/SDL (which arrive via transitive NEEDED entries).
    list(APPEND COMMON_LIBRARIES -Wl,--no-as-needed -l:libmq.so.1 -Wl,--as-needed)
endif()
