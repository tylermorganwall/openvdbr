openvdbr provides sparse volumetric grids through R functions and a registered
native interface. Its scope includes volume files, sampling, level sets,
and mesh conversion. Executable examples and tests exercise these operations.

## Bundled source attribution

Authors@R identifies the individual contributors found in the pinned upstream
commit histories for the vendored OpenVDB, NanoVDB, and Blosc paths, together
with the authors credited in the embedded compression and portability notices.
We merged known aliases and retained upstream handles where no real name was
publicly confirmed. The package author and upstream copyright holders are
identified separately with cph roles and in the installed COPYRIGHTS file.

The audit covered 193 OpenVDB files and 50 NanoVDB files at OpenVDB v13.1.0
(e26f5a569201d3236e0c30580572101022d3d754), and 102 Blosc files at v1.21.6
(616f4b7343a8479f7e71dd3d7025bd92c9a6bbd0). Upstream notices are retained in
the sources; copies of the applicable notices and the OpenVDB relicensing
record are installed in licenses/. The source package retains OpenVDB's
original Apache 2.0 license under src/vendor/openvdb/LICENSE without a
second copy under inst/licenses. Imath is supplied by libimath rather than
bundled as source; COPYRIGHTS points to its license and attribution records.

## Native checks

The Debian incoming pretest reported a warning from OpenVDB's use of the
C++23 assume attribute in an older language mode. The bundled feature check
now selects the standard attribute only in C++23 or newer. Clang uses the
existing builtin in older modes. A focused Clang 19 check reproduced both
LeafNode.h warnings in C++20 before the patch; both sites compiled afterward
with the warning treated as an error. C++23 still selects the attribute.

The worker shutdown finalizer uses the registered native symbol while keeping
the check that the same DLL is still loaded. Bundled Blosc uses aligned copies
for scalar values and type-correct shuffle callbacks. The same round-trip test
that flagged both problems before the patch passed 60 combinations of codec,
shuffle mode, and element width after the patch with Clang 19 address,
undefined-behavior, and function-type sanitizers. Leak checking was not run in
that sandbox.

The 13.1.0-8 source archive passed R CMD check --as-cran --no-manual on
Debian 13 with R 4.5.0, GCC 14, libimath 3.2.2-1 and RcppParallel 6.2.1.
Bundled Blosc was forced on; CRAN incoming checks were disabled. There were
no errors, warnings or notes. The C/C++ consumer also passed its ABI and
handle checks and 8,000 concurrent samples against that installation.
