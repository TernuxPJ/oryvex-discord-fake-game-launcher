cmake_minimum_required(VERSION 3.14)
project(oryvex_dummy_game LANGUAGES CXX)

add_executable(oryvex_dummy_game WIN32
  "dummy_game.cpp"
  "dummy_game.rc"
)

target_link_libraries(oryvex_dummy_game PRIVATE
  user32
  gdi32
  gdiplus
  shell32
  dwmapi
)

set_target_properties(oryvex_dummy_game PROPERTIES
  CXX_STANDARD 17
  CXX_STANDARD_REQUIRED ON
  OUTPUT_NAME "oryvex_dummy_game"
)
