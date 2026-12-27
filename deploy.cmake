
#   cmake -DINP_DIR=/path/to/data/folder -P deploy.cmake
#   ninja -k 0

cmake_minimum_required(VERSION 3.28)

set(INP_DIR  "" CACHE PATH "folder with the .c files")
set(DATA_DIR ${CMAKE_CURRENT_LIST_DIR}/data CACHE PATH "LLVM_IR/ and output_graph/ go in here")
set(FLAGS    -rc CACHE STRING "r = recursive, c = coloring")
set(TIMEOUT  30 CACHE STRING "seconds per graph")
set(MEM_MB   2048 CACHE STRING "memory per graph")

set(FILES aligned_realloc init bitset_ops generate_IR graph_algs io_ops state_machine main)

file(GLOB names RELATIVE "${INP_DIR}" "${INP_DIR}/*.c")
list(LENGTH names n)
if(n EQUAL 0)
    message(FATAL_ERROR "No .c files in '${INP_DIR}'\n"
            "Usage: cmake -DINP_DIR=/path/to/data/folder -P deploy.cmake")
endif()

string(REGEX REPLACE "([$ :])" "$\\1" names "${names}")
string(REGEX REPLACE "([^;]+)\\.c(;|$)"
"build $ir/\\1-mem2reg.ll | $ir/\\1.ll: ir $inp/\\1.c | build/compile_to_ir.sh
build $graph/\\1-mem2reg.txt: graph $ir/\\1-mem2reg.ll | $exe
" steps "${names}")

foreach(f ${FILES})
    string(APPEND objs " $builddir/${f}.o")
    string(APPEND compile "build $builddir/${f}.o: cxx cpp/src/${f}.cpp\n")
endforeach()

foreach(v INP_DIR DATA_DIR FLAGS TIMEOUT MEM_MB)
    string(APPEND settings " \"-D${v}=${${v}}\"")
endforeach()

math(EXPR mem_kb "${MEM_MB} * 1024")

file(WRITE ${CMAKE_CURRENT_LIST_DIR}/build.ninja.tmp
"# Written by deploy.cmake, edit that instead

builddir = build/ninja
inp = ${INP_DIR}
ir = ${DATA_DIR}/LLVM_IR
graph = ${DATA_DIR}/output_graph
exe = bin/generate_IR_fast

rule cxx
  command = g++ -std=c++17 -Ofast -Iexternal/unordered_dense/include -MMD -MF $out.d -c $in -o $out
  depfile = $out.d
  deps = gcc
  description = CXX $out

rule link
  command = g++ -o $out $in
  description = LINK $out

rule ir
  command = bash build/compile_to_ir.sh $in $out
  description = IR $out

rule graph
  command = ulimit -v ${mem_kb}; timeout ${TIMEOUT} $exe $in ${FLAGS} || { rc=$$?; rm -f $out; exit $$rc; }
  description = GRAPH $out

# Ninja runs this by itself when .c files were added or removed
rule configure
  command = \"${CMAKE_COMMAND}\"${settings} -P deploy.cmake
  generator = 1
  description = CONFIGURE $inp

build build.ninja: configure | deploy.cmake $inp
${compile}build $exe: link${objs}
${steps}")
file(RENAME ${CMAKE_CURRENT_LIST_DIR}/build.ninja.tmp ${CMAKE_CURRENT_LIST_DIR}/build.ninja)

message(STATUS "build.ninja: ${n} files from ${INP_DIR} -> ${DATA_DIR}/output_graph")
