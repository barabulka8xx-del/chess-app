cmake_minimum_required(VERSION 3.20)
project(chessfunk_audio LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

if(NOT EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/godot-cpp/CMakeLists.txt")
  message(FATAL_ERROR "godot-cpp missing. Clone godot-cpp 4.3 into native/audio/godot-cpp first.")
endif()

add_subdirectory(godot-cpp)
add_library(chessfunk_audio SHARED entry.cpp register_types.cpp phonk_synth.cpp)
target_link_libraries(chessfunk_audio PRIVATE godot-cpp)
target_include_directories(chessfunk_audio PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}")
set_target_properties(chessfunk_audio PROPERTIES
  PREFIX "lib"
  OUTPUT_NAME "chessfunk_audio"
  CXX_VISIBILITY_PRESET hidden
  VISIBILITY_INLINES_HIDDEN YES
)
