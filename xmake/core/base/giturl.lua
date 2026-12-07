local giturl = giturl or {}

local os = require("base/os")
local string = require("base/string")

local zmake_repo_public = "ezone.zelostech.com.cn/ezone/zelos/zmake-repo-public.git"

function giturl.identity(url)

    if type(url) ~= "string" then
        return nil
    end

    url = url:trim():gsub("[?#].*$", ""):gsub("/+$", "")
    if url == "" then
        return nil
    end

    local host
    local repo
    local scheme, rest = url:match("^([%w%+%.%-]+)://(.+)$")
    if scheme then
        rest = rest:gsub("^[^/@]+@", "")
        host, repo = rest:match("^([^/]+)/(.+)$")
    else
        local userhost, path = url:match("^([^/:]+):(.+)$")
        if userhost then
            host = userhost:match("@(.+)$") or userhost
            repo = path
        end
    end

    if not host or not repo then
        return nil
    end

    host = host:lower():gsub(":%d+$", "")
    repo = repo:gsub("^/+", "")
    if repo == "" then
        return nil
    end
    return host .. "/" .. repo
end

function giturl.is_zmake_repo_public_url(url)
    local identity = giturl.identity(url)
    return identity ~= nil and identity:endswith("/zmake-repo-public.git")
end

function giturl.zmake_repo_public(url, newurl)

    newurl = newurl or os.getenv("XMAKE_ZMAKE_REPO_PUBLIC_URL")
    if type(newurl) ~= "string" then
        return nil
    end
    newurl = newurl:trim()
    if newurl == "" then
        return nil
    end

    if giturl.identity(url) ~= zmake_repo_public then
        return nil
    end

    if not giturl.is_zmake_repo_public_url(newurl) then
        os.raise("invalid XMAKE_ZMAKE_REPO_PUBLIC_URL: the full zmake-repo-public git url is required!")
    end

    if url == newurl then
        return nil
    end
    return newurl
end

return giturl
