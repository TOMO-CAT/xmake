local sandbox_core_base_giturl = sandbox_core_base_giturl or {}

local giturl = require("base/giturl")

function sandbox_core_base_giturl.identity(url)
    return giturl.identity(url)
end

function sandbox_core_base_giturl.is_zmake_repo_public_url(url)
    return giturl.is_zmake_repo_public_url(url)
end

function sandbox_core_base_giturl.zmake_repo_public(url, newurl)
    return giturl.zmake_repo_public(url, newurl)
end

return sandbox_core_base_giturl
