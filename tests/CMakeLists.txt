#
# Copyright 2012-2019 CNRS-UM LIRMM, CNRS-AIST JRL
#

jrl_find_package(Boost REQUIRED COMPONENTS unit_test_framework)

add_executable(QPTest QPTest.cpp)
target_link_libraries(QPTest PRIVATE Boost::unit_test_framework ${PROJECT_NAME})
add_test(NAME QPTestUnit COMMAND $<TARGET_FILE:QPTest>)
