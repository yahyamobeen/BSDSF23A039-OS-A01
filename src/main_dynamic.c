#include <stdio.h>
#include <stdlib.h>
#include <dlfcn.h>
#include "../include/mystrfunctions.h"
#include "../include/myfilefunctions.h"

void test_dynamic_loading() {
    printf("=== Testing Dynamic Library Loading ===\n");
    
    // Test regular linking first
    char test_str[] = "Hello, Dynamic Library!";
    printf("mystrlen('%s') = %d\n", test_str, mystrlen(test_str));
    
    char dest[50];
    mystrcpy(dest, test_str);
    printf("mystrcpy result: '%s'\n", dest);
    
    printf("Dynamic library functions working correctly!\n\n");
}

void test_file_operations() {
    printf("=== Testing File Operations with Dynamic Library ===\n");
    
    // Create test file
    FILE* test_file = fopen("test_dynamic.txt", "w");
    if (test_file == NULL) {
        printf("Error creating test file\n");
        return;
    }
    
    fprintf(test_file, "Dynamic library test file\n");
    fprintf(test_file, "This file has multiple lines\n");
    fprintf(test_file, "For testing wordCount and mygrep\n");
    fprintf(test_file, "Search for dynamic functions\n");
    fclose(test_file);
    
    // Test wordCount
    test_file = fopen("test_dynamic.txt", "r");
    if (test_file == NULL) {
        printf("Error opening test file\n");
        return;
    }
    
    int lines, words, chars;
    if (wordCount(test_file, &lines, &words, &chars) == 0) {
        printf("wordCount results: Lines=%d, Words=%d, Characters=%d\n", lines, words, chars);
    }
    
    // Test mygrep
    rewind(test_file);
    char** matches;
    int match_count = mygrep(test_file, "dynamic", &matches);
    
    if (match_count >= 0) {
        printf("mygrep found %d matches for 'dynamic':\n", match_count);
        for (int i = 0; i < match_count; i++) {
            printf("  %d: '%s'\n", i + 1, matches[i]);
            free(matches[i]);
        }
        free(matches);
    }
    
    fclose(test_file);
    remove("test_dynamic.txt");
}

int main() {
    printf("=== Dynamic Library Demonstration ===\n\n");
    test_dynamic_loading();
    test_file_operations();
    printf("Dynamic library tests completed successfully!\n");
    
    // Demonstrate dynamic library dependency
    printf("\n=== Library Information ===\n");
    printf("This executable uses libmyutils.so dynamically\n");
    printf("Use 'ldd bin/client_dynamic' to see library dependencies\n");
    printf("Use 'export LD_LIBRARY_PATH=lib:$LD_LIBRARY_PATH' to set library path\n");
    
    return 0;
}
