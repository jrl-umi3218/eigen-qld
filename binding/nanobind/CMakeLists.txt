message(STATUS "[${PROJECT_NAME}] Building nanobind Python bindings")

jrl_find_python(3.8 REQUIRED COMPONENTS Interpreter Development.Module)
jrl_find_nanobind(CONFIG QUIET)
jrl_find_package(nanoeigenpy CONFIG REQUIRED)

if(nanobind_ROOT AND NOT nanobind_FOUND)
  message(WARNING "nanobind found at ${nanobind_ROOT} but too old")
endif()

if(NOT nanobind_FOUND)
  set(nanobind_GIT_REPOSITORY "https://github.com/wjakob/nanobind")
  set(nanobind_GIT_TAG "v2.10.2")
  include(FetchContent)
  FetchContent_Declare(
    nanobind
    GIT_REPOSITORY ${nanobind_GIT_REPOSITORY}
    GIT_TAG ${nanobind_GIT_TAG}
    GIT_SHALLOW True)
  FetchContent_MakeAvailable(nanobind)
endif()

nanobind_add_module(eigen_qld_pywrap STABLE_ABI NB_STATIC LTO
                    NB_SUPPRESS_WARNINGS src/eigen_qld/eigen_qld_module.cpp)
jrl_check_python_module_name(eigen_qld_pywrap)
target_link_libraries(eigen_qld_pywrap PRIVATE eigen-qld
                                               nanoeigenpy::nanoeigenpy_headers)
if(APPLE)
  set(eigen_qld_python_rpath "@loader_path/../..;@loader_path/../../..")
else()
  set(eigen_qld_python_rpath "$ORIGIN/../..;$ORIGIN/../../..")
endif()
set_target_properties(
  eigen_qld_pywrap PROPERTIES BUILD_WITH_INSTALL_RPATH TRUE
                              INSTALL_RPATH "${eigen_qld_python_rpath}")
jrl_target_set_default_compile_options(eigen_qld_pywrap PRIVATE)
jrl_target_set_output_directory(eigen_qld_pywrap OUTPUT_DIRECTORY
                                ${CMAKE_BINARY_DIR}/lib/site-packages/eigen_qld)

configure_file(
  ${CMAKE_CURRENT_SOURCE_DIR}/__init__.conf.py
  ${CMAKE_BINARY_DIR}/lib/site-packages/eigen_qld/__init__.py COPYONLY)

file(WRITE ${CMAKE_BINARY_DIR}/lib/site-packages/eigen_qld/__init__.pyi
     "from .eigen_qld_pywrap import *\n")

set(CMAKE_EXECUTE_PROCESS_COMMAND_ECHO STDOUT)
nanobind_add_stub(
  eigen_qld_pywrap_stub
  MODULE
  eigen_qld.eigen_qld_pywrap
  OUTPUT
  ${CMAKE_BINARY_DIR}/lib/site-packages/eigen_qld/eigen_qld_pywrap.pyi
  PYTHON_PATH
  ${CMAKE_BINARY_DIR}/lib/site-packages
  MARKER_FILE
  ${CMAKE_BINARY_DIR}/lib/site-packages/eigen_qld/py.typed
  DEPENDS
  eigen_qld_pywrap
  VERBOSE)

jrl_python_compile_all(DIRECTORY
                       ${CMAKE_BINARY_DIR}/lib/site-packages/eigen_qld VERBOSE)
jrl_python_compute_install_dir(python_install_dir)
install(
  DIRECTORY ${CMAKE_BINARY_DIR}/lib/site-packages/eigen_qld
  DESTINATION ${python_install_dir}
  FILES_MATCHING
  PATTERN "*.py"
  PATTERN "*.pyc"
  PATTERN "*.pyi"
  PATTERN "*.typed"
  PATTERN "*.so"
  PATTERN "*.pyd")

if(PYTHON_DOCUMENTATION)
  sphinx_add_docs(
    docs
    ALL
    SOURCE_DIRECTORY
    ${CMAKE_CURRENT_SOURCE_DIR}/docs
    OUTPUT_DIRECTORY
    ${CMAKE_BINARY_DIR}/share/doc/eigen-qld/nanobind/html
    PYTHON_PATH_PREPEND
    ${CMAKE_BINARY_DIR}/lib/site-packages
    BUILDER
    html)
  add_dependencies(docs eigen_qld_pywrap_stub)
  install(DIRECTORY ${CMAKE_BINARY_DIR}/share/doc/eigen-qld/nanobind/html
          DESTINATION share/doc/eigen-qld/nanobind)
endif()
