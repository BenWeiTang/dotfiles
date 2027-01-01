return {
    cmd = {
        "clangd",
        "--background-index",
        "--clang-tidy",
        "--header-insertion=never",
        "--completion-style=detailed",
        "--function-arg-placeholders",
        "--fallback-style=llvm",
        -- Work-only: Fabricator compilation databases use GCC wrappers from the Nix store.
        "--query-driver=/usr/bin/c++,/usr/bin/g++,/nix/store/*-gcc-wrapper-*/bin/*",
    },
    root_markers = { "compile_commands.json", "compile_flags.txt" },
    filetypes = { "c", "cpp" },
}
