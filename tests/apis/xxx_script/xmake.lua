target("test")

    before_build("bsd|x86_64", "bsd", function (target)
        assert(target:is_plat("bsd"))
    end)

    before_build(function (target)
        print("before_build")
    end)

    on_build("bsd|native", function (target)
        print("build bsd:native")
    end)

    on_build(function (target)
        print("build")
    end)

    after_build(function (target)
        print("after_build")
    end)

    after_build("!bsd", function (target)
        print("after_build !bsd")
    end)

    after_build("!linux", function (target)
        print("after_build !linux")
    end)

    after_build("linux|*", function (target)
        assert(target:is_plat("linux"))
    end)
