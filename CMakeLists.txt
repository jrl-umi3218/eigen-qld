#
# Copyright 2012-2026 CNRS-UM LIRMM, CNRS-AIST JRL
#

cmake_minimum_required(VERSION 3.22)

if(NOT DEFINED CMAKE_CXX_STANDARD)
  set(CMAKE_CXX_STANDARD 17)
endif()
set(CMAKE_CXX_STANDARD_REQUIRED ON)

project(
  eigen-qld
  VERSION 1.2.7
  DESCRIPTION "QLD QP solver through Eigen3 library."
  HOMEPAGE_URL "https://github.com/jrl-umi3218/eigen-qld"
  LANGUAGES C CXX)

include(cmake/get-jrl-cmakemodules.cmake)
jrl_configure_defaults()

jrl_option(PYTHON_BINDING "Build nanobind Python bindings" ON)
jrl_option(
  PYTHON_DOCUMENTATION
  "Build Python binding documentation"
  OFF
  CONDITION
  PYTHON_BINDING
  FALLBACK
  OFF)
jrl_option(BUILD_TESTING "Build unit tests." ON)
jrl_option(BUILD_DOCUMENTATION "Whether doxygen documentation should be built"
           OFF)
jrl_option(
  INSTALL_DOCUMENTATION
  "Generate and install the doxygen documentation"
  OFF
  CONDITION
  BUILD_DOCUMENTATION
  FALLBACK
  OFF)
jrl_option(USE_F2C "Use f2c converted code (usually slower)." OFF)

set(CXX_DISABLE_WERROR True)
set(DOXYGEN_USE_MATHJAX "YES")

if(WIN32)
  set(USE_FORTRAN_SUBDIRECTORY_DEFAULT ON)
else()
  set(USE_FORTRAN_SUBDIRECTORY_DEFAULT OFF)
endif()
jrl_option(
  USE_FORTRAN_SUBDIRECTORY
  "Use cmake to generate sub project for fortran parts"
  ${USE_FORTRAN_SUBDIRECTORY_DEFAULT})

jrl_find_package(Eigen3 REQUIRED EXPECTED_TARGETS Eigen3::Eigen)
if(BUILD_DOCUMENTATION)
  jrl_find_package(Doxygen REQUIRED COMPONENTS dot)
endif()

# For MSVC, set local environment variable to enable finding the built dll of
# the main library when launching ctest with RUN_TESTS
if(MSVC)
  if(USE_FORTRAN_SUBDIRECTORY)
    set(CMAKE_MSVCIDE_RUN_PATH
        "\$(SolutionDir)/src/\$(Configuration);\$(SolutionDir)/src/qld_fortran")
  else()
    set(CMAKE_MSVCIDE_RUN_PATH "\$(SolutionDir)/src/\$(Configuration)")
  endif()
endif(MSVC)

add_subdirectory(src)

if(BUILD_TESTING)
  enable_testing()
  add_subdirectory(tests)
endif()

if(PYTHON_BINDING)
  if(PYTHON_DOCUMENTATION)
    include(cmake/get-sphinx-cmake.cmake)
  endif()
  add_subdirectory(binding/nanobind)
endif()

if(BUILD_DOCUMENTATION)
  set(DOXYGEN_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/share/doc/eigen-qld/doxygen)
  set(DOXYGEN_USE_MDFILE_AS_MAINPAGE "${CMAKE_CURRENT_SOURCE_DIR}/README.md")
  doxygen_add_docs(doc ${PROJECT_SOURCE_DIR} ALL
                   COMMENT "Generating API documentation with Doxygen")

  if(INSTALL_DOCUMENTATION)
    install(
      DIRECTORY ${CMAKE_BINARY_DIR}/share/doc/eigen-qld/doxygen/html
      DESTINATION ${CMAKE_INSTALL_PREFIX}/share/doc/eigen-qld/doxygen
      COMPONENT doc)
  endif()
endif()

jrl_export_package()
jrl_print_options_summary()
