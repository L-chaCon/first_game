# Code style

Casey's style is often called **"C-style C++"**: the files are C++ and compiled with a C++
compiler, but the code reads like C.

## Use
- Plain structs and free functions.
- A few C++ conveniences: function overloading, operator overloading (for vector math later),
  default arguments, declaring variables anywhere, `struct foo` without `typedef`.
- Fixed-size typedefs: `int32`, `uint8`, `real32`, `bool32`, etc. (HMH Day 004).
- `#define internal static`, `#define local_persist static`, `#define global_variable static`
  to make the three meanings of `static` readable (HMH Day 002).
- `Assert(...)` macro that crashes into the debugger.
- Names: `snake_case` for types, `PascalCase` for functions, `PascalCase` for variables
  (that's what HMH does; we can change it).

## Avoid
- Classes with inheritance, virtual functions, templates (mostly), exceptions, RTTI.
- STL / `std::` containers.
- `malloc`/`new` in the game layer. The game uses the memory block it was given.
- External libraries in the game layer. The platform layer uses only OS frameworks.

## Build: unity build + shell script
- Casey does not use a "C++ builder" or IDE project. He runs a `build.bat` that calls the
  compiler directly (HMH Day 001). We do the same with `build.sh` calling `clang`.
- **Unity build:** each binary is one translation unit. A main `.cpp`/`.mm` file
  `#include`s the other `.cpp` files. Fast builds, no linker headaches.
- Compile flags: debug info (`-g`), no optimization in debug (`-O0`), warnings on,
  `-fno-exceptions -fno-rtti`, `HANDMADE_INTERNAL` / `HANDMADE_SLOW` defines (HMH Day 016).
