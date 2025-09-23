#include <stdio.h>
#include <stdlib.h>
#include "../include/mystrfunctions.h"
#include "../include/myfilefunctions.h"

void test_string_functions() {
    printf("=== Testing String Functions ===\n");
    
    // Test mystrlen
    char test_str[] = "Hello, World!";
    printf("mystrlen('%s') = %d\n", test_str, mystrlen(test_str));
    
    // Test mystrcpy
    char dest1[50];
    mystrcpy(dest1, test_str);
    printf("mystrcpy result: '%s'\n", dest1);
    
    // Test mystrncpy
    char dest2[50] = "Initial";
    mystrncpy(dest2, "CopyThis", 4);
    printf("mystrncpy(result, 'CopyThis', 4) = '%s'\n", dest2);
    
    // Test mystrcat
    char dest3[50] = "Hello";
    mystrcat(dest3, " World!");
    printf("mystrcat result: '%s'\n", dest3);
    
    printf("\n");
}

void test_file_functions() {
    printf("=== Testing File Functions ===\n");
    
    // Create a test file
    FILE* test_file = fopen("test.txt", "w");
    if (test_file == NULL) {
        printf("Error creating test file\n");
        return;
    }
    
    fprintf(test_file, "This is line one\n");
    fprintf(test_file, "This is line two with search term\n");
    fprintf(test_file, "Another line with search term here\n");
    fprintf(test_file, "Last line without it\n");
    fclose(test_file);
    
    // Test wordCount
    test_file = fopen("test.txt", "r");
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
    int match_count = mygrep(test_file, "search term", &matches);
    
    if (match_count >= 0) {
        printf("mygrep found %d matches for 'search term':\n", match_count);
        for (int i = 0; i < match_count; i++) {
            printf("  %d: '%s'\n", i + 1, matches[i]);
            free(matches[i]); // Free each match
        }
        free(matches); // Free the matches array
    } else {
        printf("mygrep failed\n");
    }
    
    fclose(test_file);
    
    // Clean up test file
    remove("test.txt");
}

int main() {
    test_string_functions();
    test_file_functions();
    
    printf("All tests completed successfully!\n");
    return 0;
}
