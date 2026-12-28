add_rules("mode.release", "mode.debug")

target("test")
    set_kind("static")
    add_files("src/*.c", "src/*.cpp")

target("demo")
    set_kind("binary")
    add_deps("test")
    add_files("src/main.cpp")
