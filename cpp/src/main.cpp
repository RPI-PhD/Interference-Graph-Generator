#include "../include/generate_IR.h"
#include "../include/io_ops.h"

int main(int argc, char** argv){

    Flags flags = {0};

    parse_args(&flags, argc, argv);

    analyze_registers(flags.fp, flags.graph_file, flags.file_size,
                      flags.recursive, flags.coloring);

    fclose(flags.fp);

    return EXIT_SUCCESS;

}
