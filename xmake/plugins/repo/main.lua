--!A cross-platform build utility based on Lua
--
-- Licensed under the Apache License, Version 2.0 (the "License");
-- you may not use this file except in compliance with the License.
-- You may obtain a copy of the License at
--
--     http://www.apache.org/licenses/LICENSE-2.0
--
-- Unless required by applicable law or agreed to in writing, software
-- distributed under the License is distributed on an "AS IS" BASIS,
-- WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
-- See the License for the specific language governing permissions and
-- limitations under the License.
--
-- Copyright (C) 2015-present, TBOOX Open Source Group.
--
-- @author      ruki
-- @file        main.lua
--

-- imports
import("core.base.global")
import("core.base.option")
import("core.project.config")
import("core.project.project")
import("core.platform.platform")
import("core.package.repository")
import("core.base.giturl")
import("devel.git")
import("net.proxy")
import("async.runjobs")
import("private.action.require.impl.environment")
import("private.service.remote_build.action", {alias = "remote_build_action"})

function _clear_quick_search_cache(is_global)
    if is_global then
        import("private.xrepo.quick_search.cache")
        cache.clear()
    end
end

-- add repository url
function _add(name, url, branch, is_global)

    -- remove previous repository if exists
    local repodir = path.join(repository.directory(is_global), name)
    if os.isdir(repodir) then
        os.rmdir(repodir)
    end

    -- enter environment
    environment.enter()

    -- clone repository
    if not os.isdir(url) then
        local remoteurl = giturl.zmake_repo_public(url) or url
        remoteurl = proxy.mirror(remoteurl) or remoteurl
        git.clone(remoteurl, {verbose = option.get("verbose"), branch = branch, outputdir = repodir, autocrlf = false})
    end

    -- add url
    repository.add(name, url, branch, is_global)

    -- trace
    cprint("${color.success}add %s repository(%s): %s%s ok!", (is_global and "global" or "local"), name, url, branch and (" " .. branch) or "")

    -- leave environment
    environment.leave()

    -- clear quick search cache
    _clear_quick_search_cache(is_global)
end

-- remove repository url
function _remove(name, is_global)

    -- remove url
    repository.remove(name, is_global)

    -- remove repository
    local repodir = path.join(repository.directory(is_global), name)
    if os.isdir(repodir) then
        os.rmdir(repodir)
    end

    -- clear quick search cache
    _clear_quick_search_cache(is_global)

    -- trace
    cprint("${bright}remove %s repository(%s): ok!", (is_global and "global" or "local"), name)

end

function _lock(repo_name, filelock)
    if filelock:trylock() then
        return true
    else
        cprint("${color.warning}repository(%s) filelock [%s] is being accessed by other process:", 
            repo_name, filelock:path())
        local other_process_info = filelock:loadinfo()
        if other_process_info then
            utils.dump(other_process_info)
        end
        io.flush()
    end
    filelock:lock()
end

function _unlock(filelock)
    filelock:unlock()
end

-- update repositories
function _update()

    -- enter environment
    environment.enter()

    -- trace
    printf("updating repositories .. ")
    if option.get("verbose") then
        print("")
    end

    -- create a pull task
    local task = function ()

        -- get all repositories (local first)
        local repos = table.join(repository.repositories(false), repository.repositories(true))

        -- pull all repositories
        local pulled = {}
        for _, repo in ipairs(repos) do
            local repodir = repo:directory()
            if not pulled[repodir] then
                local repo_file_lock_path
                local repo_lock
                    
                -- 只有 global repo 需要加锁保护
                if repodir:startswith(global.directory()) then
                    repo_file_lock_path = path.join(global.filelockdir(), "repositories", repodir:gsub("/", "__").. ".lock")
                    repo_lock = io.openlock(repo_file_lock_path)
                    _lock(repo:name(), repo_lock)
                end

                if os.isdir(repodir) then
                    local need_pulled = false
                    if not os.isdir(repo:url()) then
                        -- update the local repository with the remote url
                        need_pulled = true
                    else
                        -- 修复 source-embed-packages 的问题
                        -- @see https://github.com/TOMO-CAT/xmake/issues/228
                        -- 以本地仿真场景为例, 假设 xgpu 引用了 xmath 作为本地库, 那么回到 xmath 本地编译的时候会使用 xgpu 里
                        -- .xmake/linux/x86_64/repositories 的 packages / rules / toolchains, 但是此时在 xmath 里调用
                        -- `xmake repo -uv` 并不会更新 xgpu 的 remote-repo, 这是因为在 xgpu 里编译 xmath 时会传递一个命令：
                        -- `xmake repo --verbose --yes --add cat-repo /home/k/github/xmake/example/source-embed-packages/xgpu/.xmake/linux/x86_64/repositories/cat-repo`
                        -- 这个命令里将 xgpu 的 remote repo 当作 local repo 传递给了 xmath, xmath 自然不会去更新 xgpu 的 remote repo
                        --
                        -- 为了修复这个问题, 我们需要检查所有没有 url 的 repo 是不是一个 git 仓库, 然后强制更新一下
                        if os.isdir(path.join(repo:url(), ".git")) then
                            need_pulled = true
                        end
                    end
                    if need_pulled then
                        vprint("pulling repository(%s): %s to %s ..", repo:name(), repo:url(), repodir)
                        local pullremote = giturl.zmake_repo_public(repo:url())
                        if project.policy("package.local_repo.force_update") then
                            git.fetch({verbose = option.get("verbose"), remote = pullremote, branch = repo:branch(), repodir = repodir})
                            git.reset({verbose = option.get("verbose"), repodir = repodir, hard = true})
                            -- 因为 reset --hard 时暂时不清楚默认的 remote branch, 所以加一步 pull -f
                            git.pull({verbose = option.get("verbose"), remote = pullremote, branch = repo:branch(), repodir = repodir, force = true})
                        else
                            git.pull({verbose = option.get("verbose"), remote = pullremote, branch = repo:branch(), repodir = repodir, force = true})
                        end
                        io.save(path.join(repodir, "updated"), {})
                    end
                else
                    vprint("cloning repository(%s): %s to %s ..", repo:name(), repo:url(), repodir)
                    local remoteurl = giturl.zmake_repo_public(repo:url()) or repo:url()
                    remoteurl = proxy.mirror(remoteurl) or remoteurl
                    git.clone(remoteurl, {verbose = option.get("verbose"), branch = repo:branch(), outputdir = repodir, autocrlf = false})
                    io.save(path.join(repodir, "updated"), {})
                end
                pulled[repodir] = true
                if repodir:startswith(global.directory()) then
                    _unlock(repo_lock)
                end
            end
        end

        -- clear quick search cache
        _clear_quick_search_cache(true)
    end

    -- pull repositories
    if option.get("verbose") then
        task()
    else
        runjobs("update repo", task, {progress = true, isolate = true})
    end

    -- leave environment
    environment.leave()

    -- trace
    cprint("${green}ok")
end

-- clear all repositories
function _clear(is_global)

    -- clear all urls
    repository.clear(is_global)

    -- remove all repositories
    local repodir = repository.directory(is_global)
    if os.isdir(repodir) then
        os.rmdir(repodir)
    end

    -- clear quick search cache
    _clear_quick_search_cache(is_global)

    -- trace
    cprint("${color.success}clear %s repositories: ok!", (is_global and "global" or "local"))
end

-- list all repositories
function _list(is_global)

    -- list all repositories
    local count = 0
    for _, position in ipairs(is_global and "global" or {"local", "global"}) do

        -- trace
        print("%s repositories:", position)

        -- list all
        for _, repo in pairs(repository.repositories(position == "global")) do

            -- trace
            local description = repo:get("description")
            print("    %s %s%s %s", repo:name(), repo:url(), repo:branch() and (" " .. repo:branch()) or "", description and ("(" .. description .. ")") or "")

            -- update count
            count = count + 1
        end

        -- trace
        print("")
    end

    -- trace
    print("%d repositories were found!", count)
end

-- get the repository directory
function _directory(is_global)
    print(repository.directory(is_global))
end

-- load project
function _load_project()

    -- enter project directory
    os.cd(project.directory())

    -- load config
    config.load()

    -- load platform
    platform.load(config.plat())
end

-- main
function main()

    -- do action for remote?
    if remote_build_action.enabled() then
        return remote_build_action()
    end

    -- load project if operate local repositories
    if not option.get("global") then
        _load_project()
    end

    -- add repository url
    if option.get("add") then

        _add(option.get("name"), option.get("url"), option.get("branch"), option.get("global"))

    -- remove repository url
    elseif option.get("remove") then

        _remove(option.get("name"), option.get("global"))

    -- update repository url
    elseif option.get("update") then

        _update()

    -- clear all repositories
    elseif option.get("clear") then

        _clear(option.get("global"))

    -- list all repositories
    elseif option.get("list") then

        _list(option.get("global"))

    -- show repo directory
    else
        _directory(option.get("global"))
    end
end
