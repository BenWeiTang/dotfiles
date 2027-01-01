-- return {
--   cmd = { "cmake-language-server" },
--   filetypes = { "cmake" },
--   init_options = {
--     buildDirectory = "build",
--   },
--   root_markers = { "CMakePresets.json", "CTestConfig.cmake", ".git", "build", "cmake" },
-- }
return {
  cmd = { "neocmakelsp", "stdio" },
  filetypes = { "cmake" },
  root_markers = { ".neocmake.toml", ".git", "build", "cmake" },
}
