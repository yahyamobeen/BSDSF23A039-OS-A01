```markdown
# 📘 Operating Systems – Programming Assignment 01  

## 🔹 Overview
This repository contains **Programming Assignment 01** for the Operating Systems course under the supervision of **Dr. Muhammad Arif Butt**.  

The project demonstrates how to structure, build, document, and release a professional **multi-file C project**.  
It implements a general-purpose utility library **libmyutils** with:
- **String functions:** `mystrlen`, `mystrcpy`, `mystrncpy`, `mystrcat`  
- **File functions:** `wordCount`, `mygrep`  

These functions are tested using a driver program (`client`).  

---

## 🔹 Features
- ✅ Modular programming with headers and sources in separate directories  
- ✅ Multi-file compilation using Makefile  
- ✅ Static library build (`libmyutils.a`)  
- ✅ Dynamic library build (`libmyutils.so`)  
- ✅ Linux man pages for documentation  
- ✅ Install target in Makefile (`sudo make install`)  
- ✅ Version control workflow with Git branches, tags, and GitHub releases  

---

## 🔹 Repository Structure
```

.
├── bin/     # Executables
│   ├── client
│   ├── client\_dynamic
│   └── client\_static
├── include/              # Header files
│   ├── myfilefunctions.h
│   └── mystrfunctions.h
├── lib/                  # Libraries
│   ├── libmyutils.a
│   └── libmyutils.so
├── libsrc/               # Library source files
│   ├── myfilefunctions.c
│   └── mystrfunctions.c
├── src/                  # Driver source files
│   ├── main.c
│   └── main\_dynamic.c
├── obj/                  # Object files
│   ├── lib/
│   ├── lib\_dynamic/
│   └── main.o
├── man/                  # Man pages
│   ├── man1/client.1
│   └── man3/\*.3
├── test\_install/         # Test installation structure
├── Makefile              # Build automation
├── REPORT.md             # Report with answers
└── README.md             # Project documentation

````

---

## 🔹 Build Instructions
### 1. Clone Repository
```bash
git clone https://github.com/yahyamobeen/BSDSF23A039-OS-A01.git
cd BSDSF23A039-OS-A01
````

### 2. Build All Targets

```bash
make            # builds default client
make static     # builds client_static (static linking)
make dynamic    # builds client_dynamic (dynamic linking)
```

### 3. Run Executables

```bash
./bin/client
./bin/client_static
./bin/client_dynamic   # may require setting LD_LIBRARY_PATH
```

### 4. Fix Dynamic Library Path

```bash
export LD_LIBRARY_PATH=./lib:$LD_LIBRARY_PATH
./bin/client_dynamic
```

### 5. Clean Build Files

```bash
make clean
```

---

## 🔹 Installation

To simulate installation like real Linux software:

```bash
sudo make install
```

This will:

* Copy `bin/client` → `/usr/local/bin/`
* Copy man pages → `/usr/local/share/man/`

Now you can run:

```bash
client
man mystrlen
```

---

## 🔹 GitHub Releases

This project follows a **versioned release workflow** with annotated tags:

* `v0.1.1-multifile` – Multi-file build
* `v0.2.1-static` – Static library build
* `v0.3.1-dynamic` – Dynamic library build
* `v0.4.1-final` – Final release with man pages & install target

Each release includes binaries and libraries as downloadable assets.

---

## 🔹 Tools & Concepts Used

* **C Programming** (multi-file modular programming)
* **Makefile** (recursive builds, macros, install target)
* **Static & Dynamic Linking** (`.a`, `.so`)
* **Binary Analysis** (`nm`, `ar`, `readelf`, `ldd`)
* **Git & GitHub** (branches, commits, tags, releases)
* **Linux Man Pages** (groff formatting, man1 & man3)

---

## 🔹 Author

👨‍💻 *Student:* `Yahya Mobeen`
📌 *Roll Number:* `BSDSF23A039`
📧 *Email:* `yahyamobeen5@gmail.com`

Instructor: **Dr. Muhammad Arif Butt**
Course: **Operating Systems**

---
