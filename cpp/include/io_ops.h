#ifndef INTERFERENCE_GRAPH_GENERATOR_IO_OPS_H
#define INTERFERENCE_GRAPH_GENERATOR_IO_OPS_H

#include "graph_algs.h"

#define BUF_SIZE 0x100000
#define MAX_LINE_LEN 256    // most a single IGG_FPRINTF can write

inline char BUFFER[BUF_SIZE];
inline size_t write_siz = 0;

typedef struct
{
    uint8_t recursive;
    uint8_t coloring;
    char *fl_name;                  // input IR file
    FILE *fp;                       // fl_name, opened for reading
    int file_size;
    char graph_file[PATH_MAX];      // output edge list file
} Flags;

// Fills in everything analyze_registers needs from the command line, exits if there is no usable input file
void parse_args(Flags* flags, int argc, char **argv);

FILE *create_edgelist_file(char fl_name[]);

void print_el_to_file(FILE* fp, Edge_list_funcs &el);

static inline void flushBuffer(FILE *fp){
    if (write_siz) {
        fwrite(BUFFER, write_siz, 1, fp);
        write_siz = 0;
    }
}

static inline void write_chars(FILE *fp, const char *wstring, size_t len_str){

    while (len_str){
        size_t space = BUF_SIZE - write_siz;

        if (space == 0){
            flushBuffer(fp);
            space = BUF_SIZE;
        }

        size_t fit = (space < len_str) ? space : len_str;

        memcpy(BUFFER + write_siz, wstring, fit);
        write_siz += fit;
        wstring += fit;
        len_str -= fit;
    }

}

#if defined(__has_include) && __has_include(<fmt/compile.h>)
    #define FMT_HEADER_ONLY     // no -lfmt needed
    #include <fmt/compile.h>

// Macro to allow for use of faster fmt library if on machine for string formatting
    #define IGG_FPRINTF(FP, FMT_LITERAL, SN_LITERAL, ...) do {                         \
         if (BUF_SIZE - write_siz < MAX_LINE_LEN) flushBuffer(FP);                     \
         write_siz = fmt::format_to(BUFFER + write_siz, FMT_COMPILE(FMT_LITERAL),      \
         __VA_ARGS__) - BUFFER;                                                        \
    } while (0)

#else
    #warning "FMT not found on machine; using standard string formatting"

    #define IGG_FPRINTF(FP, FMT_LITERAL, SN_LITERAL, ...) do {                         \
         if (BUF_SIZE - write_siz < MAX_LINE_LEN) flushBuffer(FP);                     \
         write_siz += snprintf(BUFFER + write_siz, MAX_LINE_LEN, SN_LITERAL,           \
         __VA_ARGS__);                                                                 \
    } while (0)

#endif

#endif //INTERFERENCE_GRAPH_GENERATOR_IO_OPS_H