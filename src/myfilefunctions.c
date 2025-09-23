#include "../include/myfilefunctions.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

#define MAX_LINE_LENGTH 1024

int wordCount(FILE* file, int* lines, int* words, int* chars) {
    if (file == NULL) return -1;
    
    rewind(file); // Reset file pointer to beginning
    
    int line_count = 0, word_count = 0, char_count = 0;
    int in_word = 0;
    char ch;
    
    while ((ch = fgetc(file)) != EOF) {
        char_count++;
        
        if (ch == '\n') {
            line_count++;
            if (in_word) {
                word_count++;
                in_word = 0;
            }
        } else if (isspace(ch)) {
            if (in_word) {
                word_count++;
                in_word = 0;
            }
        } else {
            in_word = 1;
        }
    }
    
    // Handle last word if file doesn't end with newline
    if (in_word) {
        word_count++;
    }
    
    // Handle case where file has content but no newline at end
    if (char_count > 0 && line_count == 0) {
        line_count = 1;
    }
    
    *lines = line_count;
    *words = word_count;
    *chars = char_count;
    
    rewind(file); // Reset file pointer for future use
    return 0;
}

int mygrep(FILE* fp, const char* search_str, char*** matches) {
    if (fp == NULL || search_str == NULL) return -1;
    
    rewind(fp);
    
    char line[MAX_LINE_LENGTH];
    int match_count = 0;
    int capacity = 10;
    char** match_list = malloc(capacity * sizeof(char*));
    
    if (match_list == NULL) return -1;
    
    while (fgets(line, sizeof(line), fp) != NULL) {
        if (strstr(line, search_str) != NULL) {
            // Remove newline character
            line[strcspn(line, "\n")] = 0;
            
            // Resize array if needed
            if (match_count >= capacity) {
                capacity *= 2;
                char** temp = realloc(match_list, capacity * sizeof(char*));
                if (temp == NULL) {
                    // Cleanup on failure
                    for (int i = 0; i < match_count; i++) free(match_list[i]);
                    free(match_list);
                    return -1;
                }
                match_list = temp;
            }
            
            // Allocate and copy the matching line
            match_list[match_count] = malloc(strlen(line) + 1);
            if (match_list[match_count] == NULL) {
                // Cleanup on failure
                for (int i = 0; i < match_count; i++) free(match_list[i]);
                free(match_list);
                return -1;
            }
            strcpy(match_list[match_count], line);
            match_count++;
        }
    }
    
    *matches = match_list;
    rewind(fp);
    return match_count;
}
