#include <stdio.h>
#include <stdlib.h>
#include "../include/mystrfunctions.h"
#include "../include/myfilefunctions.h"

void test_string_functions() {
    printf("=== Testing String Functions (Static Library) ===\n");
    
    char test_str[] = "Hello, Static Library!";
    printf("mystrlen('%s') = %d\n", test_str, mystrlen(test_str));
    
    char dest1[50];
    mystrcpy(dest1, test_str);
    printf("mystrcpy result: '%s'\n", dest1);
    
    char dest2[50] = "Initial";
    mystrncpy(dest2, "CopyPart", 4);
    printf("mystrncpy(result, 'CopyPart', 4) = '%s'\n", dest2);
    
    char dest3[50] = "Hello";
    mystrcat(dest3, " from Static Lib!");
    printf("mystrcat result: '%s'\n", dest3);
    
    printf("\n");
}

void test_file_functions() {
    printf("=== Testing File Functions (Static Library) ===\n");
    
    // Create test file
    FILE* test_file = fopen("test_static.txt", "w");
    if (test_file == NULL) {
        printf("Error creating test file\n");
        return;
    }
    
    fprintf(test_file, "First line for static library test\n");
    fprintf(test_file, "Second line with static search term\n");
    fprintf(test_file, "Third line without it\n");
    fprintf(test_file, "Fourth line with static search term again\n");
    fclose(test_file);
    
    // Test wordCount
    test_file = fopen("test_static.txt", "r");
    if (test_file == NULL) {
        printf("Error opening test file\n");
        return;
    }
    
    int lines, words, chars;
    if (wordCount(test_file, &lines, &words, &chars) == 0) {
        printf("wordCount results: Lines=%d, Words=%d, Characters=%d\n", lines, words, chars);
    } else {
        printf("wordCount failed\n");
    }
    
    // Test mygrep
    rewind(test_file);
    char** matches;
    int match_count = mygrep(test_file, "static", &matches);
    
    if (match_count >= 0) {
        printf("mygrep found %d matches for 'static':\n", match_count);
        for (int i = 0; i < match_count; i++) {
            printf("  %d: '%s'\n", i + 1, matches[i]);
            free(matches[i]);
        }
        free(matches);
    } else {
        printf("mygrep failed\n");
    }
    
    fclose(test_file);
    remove("test_static.txt");
}

int main() {
    printf("=== Static Library Demonstration ===\n\n");
    test_string_functions();
    test_file_functions();
    printf("Static library tests completed successfully!\n");
    return 0;
}
