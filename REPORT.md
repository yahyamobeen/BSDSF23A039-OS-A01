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


## Feature 4: Creating and using Dynamic Library

### Implementation Details
- Created branch: `dynamic-build`
- Enhanced Makefile to support both static and dynamic libraries
- Used `-fPIC` flag for Position Independent Code
- Built dynamic library with `-shared` flag
- Configured `LD_LIBRARY_PATH` for runtime linking
- Created version tag: `v3.0-dynamic`

### Report Questions

#### 1. Position-Independent Code (-fPIC)

**What is -fPIC?**
Position-Independent Code is code that can execute properly regardless of its absolute address in memory. It uses relative addressing instead of absolute addressing.

**Why required for shared libraries?**
- **Multiple processes**: Shared libraries are loaded at different addresses in different processes
- **Address space layout randomization (ASLR)**: Security feature that randomizes memory addresses
- **Efficient memory usage**: Single library instance can be shared across multiple processes
- **Relocation avoidance**: No need to modify code segments during loading

**Technical explanation**: -fPIC generates code that uses relative addressing through Global Offset Table (GOT) and Procedure Linkage Table (PLT).

#### 2. File Size Difference Analysis

**Comparison Results:**
```bash
$ make compare
Static executable:  25K bin/client_static
Dynamic executable: 18K bin/client_dynamic
Static library:     4.5K lib/libmyutils.a  
Dynamic library:    12K lib/libmyutils.so
