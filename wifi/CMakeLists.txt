# Wi-Fi control-plane loadable module.

get_filename_component(ASTIA_WIFI_SOURCE_DIR
        "${CMAKE_CURRENT_SOURCE_DIR}/../src" ABSOLUTE)
get_filename_component(ASTIA_WIFI_TESTS_DIR
        "${CMAKE_CURRENT_SOURCE_DIR}/../tests" ABSOLUTE)

set(ASTIA_WIFI_SOURCES
        core.cpp
        hwsim.cpp
        netlink.cpp
        wpa2.cpp
        aes.cpp
        eapol.cpp
        handshake.cpp
        module_main.cpp)

set(ASTIA_WIFI_LOCAL_HEADERS
        ${ASTIA_WIFI_SOURCE_DIR}/include/wifi.hpp
        ${ASTIA_WIFI_SOURCE_DIR}/hwsim.hpp
        ${ASTIA_WIFI_SOURCE_DIR}/netlink.hpp)

set(ASTIA_WIFI_ABI_HEADERS
        ${ASTIA_KERNEL_SOURCE_DIR}/include/astia/api/errno.h
        ${ASTIA_KERNEL_SOURCE_DIR}/include/astia/api/wifi.h
        ${ASTIA_KERNEL_SOURCE_DIR}/include/astia/arch/cpu.hpp
        ${ASTIA_KERNEL_SOURCE_DIR}/include/astia/arch/timer.hpp
        ${ASTIA_KERNEL_SOURCE_DIR}/include/astia/common.hpp
        ${ASTIA_KERNEL_SOURCE_DIR}/include/astia/core/task.hpp
        ${ASTIA_KERNEL_SOURCE_DIR}/include/astia/error.hpp
        ${ASTIA_KERNEL_SOURCE_DIR}/include/astia/log.hpp
        ${ASTIA_KERNEL_SOURCE_DIR}/include/astia/module.hpp
        ${ASTIA_KERNEL_SOURCE_DIR}/include/astia/net/netlink.hpp
        ${ASTIA_KERNEL_SOURCE_DIR}/include/astia/span.hpp)

set(ASTIA_WIFI_OBJECT ${CMAKE_CURRENT_BINARY_DIR}/wifi.km)
set(ASTIA_WIFI_OBJECTS)

foreach(_astia_wifi_source IN LISTS ASTIA_WIFI_SOURCES)
    get_filename_component(_astia_wifi_name ${_astia_wifi_source} NAME_WE)
    set(_astia_wifi_object ${CMAKE_CURRENT_BINARY_DIR}/${_astia_wifi_name}.module.o)
    astia_add_module_object(
            OUTPUT ${_astia_wifi_object}
            SOURCE ${ASTIA_WIFI_SOURCE_DIR}/${_astia_wifi_source}
            COMPILE_OPTIONS
                    -std=c++20 -O2
                    -ffreestanding -fno-builtin -fno-pic -fno-pie
                    -fno-exceptions -fno-rtti -fno-threadsafe-statics
                    -fno-stack-protector -fno-omit-frame-pointer -mno-red-zone
                    -mcmodel=large -fno-asynchronous-unwind-tables
                    -fno-use-cxa-atexit -DASTIA_MODULE_ET_REL=1
                    -Wall -Wextra -Werror -pedantic
                    -I${ASTIA_KERNEL_SOURCE_DIR}/include -I${ASTIA_ARCH_INCLUDE_DIR}
                    -I${ASTIA_WIFI_SOURCE_DIR}
                    -I${ASTIA_WIFI_SOURCE_DIR}/include
            DEPENDS ${ASTIA_WIFI_ABI_HEADERS}
                    ${ASTIA_WIFI_LOCAL_HEADERS}
            COMMENT "Compiling Wi-Fi module ${_astia_wifi_source}")
    list(APPEND ASTIA_WIFI_OBJECTS ${_astia_wifi_object})
endforeach()

add_custom_command(
        OUTPUT ${ASTIA_WIFI_OBJECT}
        COMMAND ${CMAKE_LINKER} -r ${ASTIA_WIFI_OBJECTS}
                -o ${ASTIA_WIFI_OBJECT}
        DEPENDS ${ASTIA_WIFI_OBJECTS}
        COMMENT "Linking Wi-Fi loadable module"
        VERBATIM)

add_custom_target(wifi_module ALL DEPENDS ${ASTIA_WIFI_OBJECT})

set(ASTIA_WIFI_UNIT ${CMAKE_CURRENT_BINARY_DIR}/wifi_unit)

astia_add_host_unit(
        OUTPUT ${ASTIA_WIFI_UNIT}
        COMPILE_OPTIONS
                -std=c++20 -Wall -Wextra -Werror -pedantic
                -I${ASTIA_KERNEL_SOURCE_DIR}/include -I${ASTIA_ARCH_INCLUDE_DIR}
                -I${ASTIA_WIFI_SOURCE_DIR}
                -I${ASTIA_WIFI_SOURCE_DIR}/include
        COMPILE_OPTIONS -DASTIA_WIFI_HOST_TEST=1
        SOURCES ${ASTIA_WIFI_TESTS_DIR}/wifi_test.cpp
                ${ASTIA_WIFI_TESTS_DIR}/netlink_stub.cpp
                ${ASTIA_WIFI_SOURCE_DIR}/core.cpp
                ${ASTIA_WIFI_SOURCE_DIR}/hwsim.cpp
                ${ASTIA_WIFI_SOURCE_DIR}/wpa2.cpp
                ${ASTIA_WIFI_SOURCE_DIR}/aes.cpp
                ${ASTIA_WIFI_SOURCE_DIR}/eapol.cpp
                ${ASTIA_WIFI_SOURCE_DIR}/handshake.cpp
        DEPENDS ${ASTIA_WIFI_LOCAL_HEADERS})

add_custom_target(wifi_unit_target ALL DEPENDS ${ASTIA_WIFI_UNIT})

set(ASTIA_WIFI_WPA2_UNIT ${CMAKE_CURRENT_BINARY_DIR}/wifi_wpa2_unit)

astia_add_host_unit(
        OUTPUT ${ASTIA_WIFI_WPA2_UNIT}
        COMPILE_OPTIONS
                -std=c++20 -Wall -Wextra -Werror -pedantic
                -I${ASTIA_KERNEL_SOURCE_DIR}/include -I${ASTIA_ARCH_INCLUDE_DIR}
                -I${ASTIA_WIFI_SOURCE_DIR}
        SOURCES ${ASTIA_WIFI_TESTS_DIR}/wpa2_test.cpp
                ${ASTIA_WIFI_SOURCE_DIR}/wpa2.cpp
                ${ASTIA_WIFI_SOURCE_DIR}/aes.cpp
                ${ASTIA_WIFI_SOURCE_DIR}/eapol.cpp
                ${ASTIA_WIFI_SOURCE_DIR}/handshake.cpp
        DEPENDS ${ASTIA_WIFI_SOURCE_DIR}/wpa2.hpp
                ${ASTIA_WIFI_SOURCE_DIR}/aes.hpp
                ${ASTIA_WIFI_SOURCE_DIR}/eapol.hpp)

add_custom_target(wifi_wpa2_unit_target ALL DEPENDS ${ASTIA_WIFI_WPA2_UNIT})

if(ASTIA_BUILD_TESTS)
    add_test(NAME wifi_unit COMMAND ${ASTIA_WIFI_UNIT})
    astia_add_test_label(wifi_unit "module;wifi;host;deterministic")
    astia_add_test_label(wifi_unit "sanitizer-host")

    add_test(NAME wifi_wpa2_unit COMMAND ${ASTIA_WIFI_WPA2_UNIT})
    astia_add_test_label(wifi_wpa2_unit "module;wifi;host;deterministic")
    astia_add_test_label(wifi_wpa2_unit "sanitizer-host")
endif()
