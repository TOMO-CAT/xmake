add_requires("cmake", "ninja")

add_requires("python 3.x")

if is_host("linux", "bsd") then
    add_requires("pkg-config", "autoconf", "automake", "libtool")
end
