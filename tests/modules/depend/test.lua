import("core.project.depend")

function test_build_updates(t)
    local file = os.tmpfile()
    io.writefile(file, "test")
    local info = {files = {file}}
    local opt = {mtimefile = file}
    local sec = os.mtime(file)
    t:require_not(depend.is_changed(info, opt))
    t:require_not(depend.is_changed(info, {lastmtime = sec}))
    t:require(depend.is_changed(info, {lastmtime = 0, mtimefile = file}))

    -- A write overrides a cached timestamp for every consumer, not just the first.
    depend.mark_updated(file)
    t:require(depend.is_changed(info, opt))
    t:require(depend.is_changed(info, opt))
    depend.reset()
    t:require_not(depend.is_changed(info, opt))
    os.rm(file)
    depend.reset()
    t:require(depend.is_changed(info, {lastmtime = sec}))
    depend.reset()
end

function test_flag_lists(t)
    local compile = {values = {"cc", {"-O2"}}}
    t:require_not(depend.is_changed(compile, {values = {"cc", {"-O2"}}}))
    t:require(depend.is_changed(compile, {values = {"cc", {"-O2", "-g"}}}))
    t:require(depend.is_changed(compile, {values = {"cc", {}}}))
    t:require(depend.is_changed(compile, {values = {"cc", {"-O3"}}}))

    local link = {values = {"ld", {}}}
    t:require(depend.is_changed(link, {values = {"ld", {"-s"}}}))
end
