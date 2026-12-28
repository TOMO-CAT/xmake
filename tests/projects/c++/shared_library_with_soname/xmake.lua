add_rules("mode.debug", "mode.release")

set_version("1.0.1", {soname = true})

target("foo", function()
    set_kind("shared")
    add_files("src/foo.cpp")
    after_build(function (target)
        if target:is_plat("linux", "bsd") and target:has_tool("sh", "gcc", "gxx", "clang", "clangxx") then
            assert(target:soname() == "libfoo.so.1")
            assert(os.islink(target:targetfile()))
            assert(os.islink(path.join(target:targetdir(), target:soname())))
            assert(os.isfile(path.join(target:targetdir(), "libfoo.so.1.0.1")))
        end
    end)
end)

target("tests", function()
    set_kind("binary")
    add_deps("foo")
    add_files("src/main.cpp")
end)
