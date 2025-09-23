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
