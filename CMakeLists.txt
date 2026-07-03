cmake_minimum_required(VERSION 3.22)

project(davinci_resolve_x265_plugin LANGUAGES CXX)

if(NOT MSVC)
    message(FATAL_ERROR "This build is currently set up for MSVC on Windows.")
endif()

set(X265_SOURCE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/third_party/x265/source" CACHE PATH "x265 source directory")
set(X265_8BIT_BUILD_DIR "${CMAKE_CURRENT_SOURCE_DIR}/build/x265-8bit" CACHE PATH "8-bit x265 build directory")
set(X265_10BIT_BUILD_DIR "${CMAKE_CURRENT_SOURCE_DIR}/build/x265-10bit" CACHE PATH "10-bit x265 build directory")
set(X265_8BIT_LIB "" CACHE FILEPATH "8-bit x265 static library")
set(X265_10BIT_LIB "" CACHE FILEPATH "10-bit x265 static library")

function(add_resolve_x265_plugin target_name source_dir encoder_source x265_build_dir x265_lib)
    if(NOT EXISTS "${x265_lib}")
        message(FATAL_ERROR "x265 library not found: ${x265_lib}")
    endif()

    add_library(${target_name} MODULE
        "${source_dir}/plugin.cpp"
        "${source_dir}/${encoder_source}"
        "${source_dir}/wrapper/host_api.cpp"
        "${source_dir}/wrapper/plugin_api.cpp"
    )

    target_compile_features(${target_name} PRIVATE cxx_std_20)
    target_include_directories(${target_name} PRIVATE
        "${source_dir}"
        "${source_dir}/include"
        "${source_dir}/wrapper"
        "${X265_SOURCE_DIR}"
        "${x265_build_dir}"
    )
    target_link_libraries(${target_name} PRIVATE "${x265_lib}")

    set_target_properties(${target_name} PROPERTIES
        PREFIX ""
        SUFFIX ".dvcp"
        RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin/$<CONFIG>"
        LIBRARY_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin/$<CONFIG>"
    )
endfunction()

add_resolve_x265_plugin(
    x265_encoder
    "${CMAKE_CURRENT_SOURCE_DIR}/src/x265_encoder"
    "x265_encoder.cpp"
    "${X265_8BIT_BUILD_DIR}"
    "${X265_8BIT_LIB}"
)

add_resolve_x265_plugin(
    x265_encoder_10b
    "${CMAKE_CURRENT_SOURCE_DIR}/src/x265_encoder_10b"
    "x265_encoder_10b.cpp"
    "${X265_10BIT_BUILD_DIR}"
    "${X265_10BIT_LIB}"
)
