# Operating Systems Assignment 1 Report
## Feature 1: Project Scaffolding and Version Control
- Created on: Mon Sep 22 05:41:10 PM EDT 2025
- Roll Number: YOUR_ROLL_NUMBER

## Feature 2: Multi-file Project using Make Utility

### Implementation Details
- Created separate branch: `multifile-build`
- Implemented all string and file functions
- Used recursive Makefile approach
- Created version tag: `v1.0-multifile`
- Published GitHub release with binary

### Report Questions

#### 1. Linking Rule Explanation
The linking rule `$(TARGET): $(OBJECTS)` creates the final executable by combining all object files. It differs from library linking in that:
- **Direct linking**: Links object files directly into executable
- **No library archive**: Doesn't create `.a` or `.so` files
- **Simpler dependency**: Only depends on object files, not library files
- **Faster compilation**: No separate library compilation step

#### 2. Git Tags Explanation
**Git tags** are references to specific points in Git history, used for version marking.

**Simple tag**: Pointer to a specific commit (lightweight)
**Annotated tag**: Full Git object with metadata (author, date, message)

**Why useful**:
- Mark release points
- Create version history
- Enable easy rollback
- Support semantic versioning

#### 3. GitHub Releases Purpose
**Purpose**: Package and distribute software versions with:
- Version metadata
- Release notes
- Binary assets
- Source code snapshots

**Significance of attaching binaries**:
- Users can download pre-built executables
- No compilation required for end-users
- Ensures consistent builds
- Facilitates distribution

## Feature 3: Creating and using Static Library

### Implementation Details
- Created branch: `static-build`
- Reorganized code into `libsrc/` for library components
- Built static library using `ar` and `ranlib`
- Modified Makefile for static linking
- Created version tag: `v2.0-static`

### Report Questions

#### 1. Makefile Comparison: Part 2 vs Part 3

**Key Differences:**

| Aspect | Part 2 (Multi-file) | Part 3 (Static Library) |
|--------|---------------------|------------------------|
| **Linking** | Direct object linking | Library archive linking |
| **Targets** | Single executable | Library + executable |
| **Commands** | `gcc objects -o exe` | `ar rcs library.a` + `gcc -L. -lmyutils` |
| **Structure** | Flat compilation | Separate library build |

**Specific Changes:**
- Added `LIBRARY` variable for `.a` file
- Introduced `AR` and `RANLIB` commands
- Separate rules for library objects vs main objects
- Used `-Llib -lmyutils` for linking

#### 2. ar and ranlib Commands

**`ar` (Archiver) Purpose:**
- Creates static library archives (`.a` files)
- Bundles multiple object files into single library
- Basic command: `ar rcs libname.a object1.o object2.o`

**Why `ranlib` is used:**
- Generates index of symbols in the archive
- Faster linking by providing symbol location map
- Modern `ar` with `s` flag often makes `ranlib` redundant
- Best practice: use both for compatibility

#### 3. Symbol Analysis with nm

**Findings:**
```bash
nm lib/libmyutils.a          # Shows mystrlen, mystrcpy, etc.
nm bin/client_static         # Shows mystrlen present in executable


## Feature 5: Creating and Accessing Man Pages

### Implementation Details
- Created branch: `manpages`
- Developed comprehensive man pages using groff formatting
- Added install/uninstall targets to Makefile
- Implemented man page preview and testing capabilities
- Created version tag: `v4.0-final`

### Man Page Structure
Created man pages for all library functions:
- `man/man1/client.1` - Main application documentation
- `man/man3/mystrlen.3` - String length function
- `man/man3/mystrcpy.3` - String copy function  
- `man/man3/mystrncpy.3` - Bounded string copy
- `man/man3/mystrcat.3` - String concatenation
- `man/man3/wordCount.3` - File analysis function
- `man/man3/mygrep.3` - File search function

### Installation Features
**Makefile Targets:**
- `make install` - System-wide installation (requires sudo)
- `make install-local` - Local testing installation
- `make uninstall` - Clean removal of installed files
- `make man-preview` - Preview man pages before installation

**Installation Locations:**
- Executable: `/usr/local/bin/client`
- Libraries: `/usr/local/lib/`
- Man pages: `/usr/local/share/man/`

### Groff Formatting Usage
Man pages use standard groff macros:
- `.TH` - Title header with section number
- `.SH` - Section headers (NAME, SYNOPSIS, DESCRIPTION)
- `.B` - Bold text for commands and functions
- `.I` - Italic for parameters and filenames
- `.PP` - Paragraph breaks

### Verification Results
✅ Man pages properly formatted and viewable  
✅ Installation places files in correct locations  
✅ Executable runs from any directory after installation  
✅ Man pages accessible via standard man command  
✅ Uninstall target cleans up all installed files
