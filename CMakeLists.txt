cmake_minimum_required(VERSION 3.26)

# Use clang for C/C++ (Swift is compiled by swiftc). Must precede project().
find_program(CLANG_C clang)
find_program(CLANG_CXX clang++)
if(CLANG_C)
    set(CMAKE_C_COMPILER "${CLANG_C}" CACHE FILEPATH "")
endif()
if(CLANG_CXX)
    set(CMAKE_CXX_COMPILER "${CLANG_CXX}" CACHE FILEPATH "")
endif()

project(AdventOfCode LANGUAGES C CXX Swift)

if(NOT CMAKE_GENERATOR MATCHES "Ninja|Xcode")
    message(FATAL_ERROR "CMake's Swift support requires the Ninja or Xcode generator. "
                        "Configure with: cmake -G Ninja -B build")
endif()

include(cmake/GenerateSwiftPackage.cmake)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")

# Layout:  <year>/<day>/*.swift | *.cpp   -> one executable per source file
#          <year>/<day>/part1.swift, part2.swift + dependencies.json   -> SwiftPM day (flat), or
#          <year>/<day>/Sources/<part>/                                -> SwiftPM day (dirs);
#                                  one target per part; Package.swift is
#          generated (gitignored) from <year>/<day>/dependencies.json + packages.json
#
# Targets are named <year>-<day>-<stem|part>, e.g. 2022-02-part1, 2026-01-part2.
# Build: cmake --build build --target 2026-01-part1   (or 2026-01 for both parts)
# Run a single day's binary with:  build/bin/2022-02-part1 < 2022/02/input.txt

file(GLOB year_dirs RELATIVE "${CMAKE_SOURCE_DIR}" CONFIGURE_DEPENDS "${CMAKE_SOURCE_DIR}/[0-9][0-9][0-9][0-9]")
add_custom_target(all_days)

foreach(year IN LISTS year_dirs)
    file(GLOB day_dirs RELATIVE "${CMAKE_SOURCE_DIR}/${year}" CONFIGURE_DEPENDS "${CMAKE_SOURCE_DIR}/${year}/[0-9][0-9]")
    foreach(day IN LISTS day_dirs)
        set(dir "${CMAKE_SOURCE_DIR}/${year}/${day}")
        if(NOT IS_DIRECTORY "${dir}")
            continue()
        endif()

        swift_day_layout("${dir}" layout part_names)
        if(layout)
            generate_swift_package("${dir}")
            # SwiftPM day: Package.swift is generated from dependencies.json; delegate to `swift build`.
            # One target per part (<year>-<day>-<part>) plus an aggregate <year>-<day>.
            # Binaries are copied to build/bin/<year>-<day>-<part>.
            set(scratch "${CMAKE_BINARY_DIR}/swiftpm/${year}/${day}")
            add_custom_target(${year}-${day})
            foreach(part IN LISTS part_names)
                set(target "${year}-${day}-${part}")
                if(layout STREQUAL "dirs")
                    file(GLOB_RECURSE part_srcs CONFIGURE_DEPENDS "${dir}/Sources/${part}/*.swift")
                else()
                    set(part_srcs "${dir}/${part}.swift")
                endif()
                add_custom_target(${target}
                    COMMAND swift build --package-path "${dir}" --scratch-path "${scratch}" -c release --product ${part}
                    COMMAND ${CMAKE_COMMAND} -E copy "${scratch}/release/${part}" "${CMAKE_RUNTIME_OUTPUT_DIRECTORY}/${target}"
                    COMMENT "swift build ${year}/${day} ${part}"
                    SOURCES "${dir}/Package.swift" ${part_srcs}
                    USES_TERMINAL)
                add_dependencies(${year}-${day} ${target})
            endforeach()
            add_dependencies(all_days ${year}-${day})
            continue()
        endif()

        file(GLOB swift_srcs CONFIGURE_DEPENDS "${dir}/*.swift")
        file(GLOB cpp_srcs CONFIGURE_DEPENDS "${dir}/*.cpp")
        foreach(src IN LISTS swift_srcs cpp_srcs)
            get_filename_component(stem "${src}" NAME_WE)
            set(target "${year}-${day}-${stem}")
            if(TARGET ${target})
                set(target "${target}-cpp")  # e.g. 2022/01 has both main.swift and main.cpp
            endif()
            add_executable(${target} "${src}")
            if(src MATCHES "\\.swift$")
                set_target_properties(${target} PROPERTIES Swift_MODULE_NAME "t${year}_${day}_${stem}")
            endif()
            set_target_properties(${target} PROPERTIES OUTPUT_NAME "${target}")
            add_dependencies(all_days ${target})
        endforeach()
    endforeach()
endforeach()
