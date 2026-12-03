.onLoad = function(libname, pkgname) {
  dll = getLoadedDLLs()[[pkgname]]
  # Keep worker shutdown at R exit, but never call into an unloaded DLL.
  reg.finalizer(
    environment(.onLoad),
    function(namespace) {
      if (identical(dll, getLoadedDLLs()[[pkgname]])) {
        .Call(C_vdb_join_workers)
      }
    },
    onexit = TRUE
  )
}

.onUnload = function(libpath) {
  .Call(C_vdb_join_workers)
}
