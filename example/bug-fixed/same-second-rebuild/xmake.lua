target("value")
    set_kind("static")
    add_files("value.c")
    -- Simulate a filesystem where neither output gets a newer timestamp.
    before_link(function (target)
        if os.isfile("coarse") then
            os.touch(target:objectfiles()[1], {mtime = 1700000000})
        end
    end)
    after_link(function (target)
        if os.isfile("coarse") then
            os.touch(target:targetfile(), {mtime = 1700000000})
        end
    end)

target("app")
    set_kind("binary")
    add_files("main.c")
    add_deps("value")
