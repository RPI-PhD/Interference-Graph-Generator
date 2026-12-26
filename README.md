# Graph Coloring for Efficient Code Compilation

#### Large-scale LLVM-based interference graph generation for graph coloring

![](docs/Reports_and_Slides/Final_Report/figures/Workflow.png)


## <u>Important Content</u>
#### << *[Read the Full Paper](docs/Reports_and_Slides/Final_Report/DLOG_final_report.pdf)*
#### << *[Graph Generator](IG_Gen/generate_IR.cpp)*
#### << *[Sample Large Dataset](IG_Gen/DATASETv2)*

## <u>Build Instructions</u>

#### <u>Dependencies</u>

```bash 
  sudo apt install clang llvm opt
```

The provided Makefile is self-contained, and will compile the executable, then compile every file within a specified source directory, currently DATASETv2, to LLVM IR code. Following this, the executable will automatically be run in parallel upon every generated IR file, yielding output graph files in output_graph.

**Build + Run in parallel (N jobs):** 

```bash
  cd IG_Gen/
  make all -jN -k INP_DIR=/absolute/path/to/data/folder
```

**Clear Output + IR files + Object Files:**

```bash
  make clean_full
```

**Clear Object + IR Files:**
```bash
  make clean_ll
```

**Clear Object Files:**
```bash
  make clean
```

### <u>Building with Ninja (large datasets)</u>

Does the same as the Makefile, but is meant for folders with a very large number of files. Every graph also gets a time and memory limit, and a graph that fails is deleted instead of being left half written.

**Dependencies:**

```bash
  sudo apt install cmake ninja-build clang llvm libfmt-dev
  git submodule update --init
```

**Build + Run in parallel:**

```bash
  cmake -DINP_DIR=/path/to/data/folder -P deploy.cmake
  ninja -k 0
```

`deploy.cmake` lists every .c file of the folder in `build.ninja`. Ninja uses all cores by default, use `ninja -jN -k 0` for N jobs. `-k 0` keeps going when a file fails, like `-k` in make.

You only need the `cmake` line once per dataset. After that, `ninja -k 0` picks up new and changed files by itself and continues where it left off if it was interrupted.

**Settings (`-D` has to come before `-P`):**

```bash
  cmake -DINP_DIR=/path/to/data/folder -DDATA_DIR=/path/to/output -DFLAGS=-r -P deploy.cmake
```

| Setting    | Default | Meaning                                          |
|------------|---------|--------------------------------------------------|
| `INP_DIR`  |         | folder with the .c files                         |
| `DATA_DIR` | `data`  | where `LLVM_IR/` and `output_graph/` are written |
| `FLAGS`    | `-rc`   | `r` = recursive, `c` = coloring                  |
| `TIMEOUT`  | `30`    | seconds per graph                                |
| `MEM_MB`   | `2048`  | memory per graph                                 |

**List the files that failed:**

```bash
  ninja -k 0 > build.log
  grep FAILED build.log
```

**Clear Graphs:**

```bash
  ninja -t clean -r graph
```

**Clear Graphs + IR files + Executable:**

```bash
  ninja -t clean
```

### <u>TODO</u>

* ~~Move methods to their own implementation files~~
* ~~Once the new file hierarchy is ironed out, edit makefile to work with that~~
* ~~Implement ninja build system for large datasets~~
* ~~Add flags for generating statistics + coloring to speed up~~ (separate into methods & use #IFDEF)
  * Partially completed, still need to ensure functionality, eliminate redundancy, and streamline the flag setting process
  * Fix python script to account for the non recursed output
* ~~Optimize basically everything~~
* ~~Address completeness issues (look into LLVM documentation to ensure every keyword/case is covered)~~
* Add flag for automatically running python visualizer
* Website where you can drag + drop then get returned a zip file?
* Edit ReadMe describing flags, make commands, deps, etc