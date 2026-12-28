function main(t)
    if is_host("linux") and os.arch():startswith("x") then
        os.vrun("xmake build -y")
        if not os.getenv("XMAKE_IN_XREPO") then
            t:require(os.islink("build/.pkg/libzip"))
            t:require(os.isdir("build/.pkg/libzip"))
        end
        os.vrun("xmake run app")
        os.vrun("xmake install -o build/usr")
        os.vrun("./build/usr/app/bin/app")
    end
end
