import("devel.git")
import("core.base.giturl")


function test_asgiturl(t)
    t:are_equal(git.asgiturl("http://github.com/a/b"), "https://github.com/a/b.git")
    t:are_equal(git.asgiturl("http://github.com/a/b/"), "https://github.com/a/b.git")
    t:are_equal(git.asgiturl("HTTP://github.com//a/b/"), "https://github.com/a/b.git")
    t:are_equal(git.asgiturl("http://github.com//a/b/s"), nil)
    t:are_equal(git.asgiturl("https://github.com/a/b"), "https://github.com/a/b.git")
    t:are_equal(git.asgiturl("https://github.com/a/b.git"), "https://github.com/a/b.git")
    t:are_equal(git.asgiturl("HTTPS://GITHUB.com/a/b.git.git"), "https://github.com/a/b.git.git")

    t:are_equal(git.asgiturl("github:a/b"), "https://github.com/a/b.git")
    t:are_equal(git.asgiturl("github:a/b.git"), "https://github.com/a/b.git.git")
    t:are_equal(git.asgiturl("GitHub://a/b/"), "https://github.com/a/b.git")
    t:are_equal(git.asgiturl("github:a/b/c"), nil)
end

function test_giturl_identity(t)
    t:are_equal(giturl.identity("https://user:token@ezone.zelostech.com.cn/ezone/zelos/zmake-repo-public.git"),
                "ezone.zelostech.com.cn/ezone/zelos/zmake-repo-public.git")
    t:are_equal(giturl.identity("ssh://git@ezone.zelostech.com.cn:8053/ezone/zelos/zmake-repo-public.git?foo=bar"),
                "ezone.zelostech.com.cn/ezone/zelos/zmake-repo-public.git")
    t:are_equal(giturl.identity("git@ezone.zelostech.com.cn:ezone/zelos/zmake-repo-public.git"),
                "ezone.zelostech.com.cn/ezone/zelos/zmake-repo-public.git")
    t:are_equal(giturl.identity("/tmp/local/repo.git"), nil)
end

function test_giturl_is_zmake_repo_public_url(t)
    local newurl = "git@gitlab-server.zelostech.com.cn:zelos/zmake-repo-public.git"
    t:are_equal(giturl.is_zmake_repo_public_url(newurl), true)
    t:are_equal(giturl.is_zmake_repo_public_url("git@gitlab-server.zelostech.com.cn:zelos/"), false)
    t:are_equal(giturl.is_zmake_repo_public_url("/tmp/zmake-repo-public.git"), false)
end

function test_giturl_zmake_repo_public(t)
    local newurl = "git@gitlab-server.zelostech.com.cn:zelos/zmake-repo-public.git"
    t:are_equal(giturl.zmake_repo_public("https://arch_pub:token@ezone.zelostech.com.cn/ezone/zelos/zmake-repo-public.git",
                                         newurl), newurl)
    t:are_equal(giturl.zmake_repo_public("https://user:token@ezone.zelostech.com.cn/ezone/zelos/zmake-repo-public.git/",
                                         newurl), newurl)
    t:are_equal(giturl.zmake_repo_public("ssh://git@ezone.zelostech.com.cn:8053/ezone/zelos/zmake-repo-public.git",
                                         newurl), newurl)
    t:are_equal(giturl.zmake_repo_public("git@ezone.zelostech.com.cn:ezone/zelos/zmake-repo-public.git",
                                         newurl), newurl)
    t:are_equal(giturl.zmake_repo_public("https://ezone.zelostech.com.cn/ezone/zelos/other.git",
                                         newurl), nil)
    t:are_equal(giturl.zmake_repo_public("git@gitlab-server.zelostech.com.cn:zelos/zmake-repo-public.git",
                                         newurl), nil)
    t:are_equal(giturl.zmake_repo_public("/tmp/zmake-repo-public.git", newurl), nil)
    t:are_equal(giturl.zmake_repo_public("https://ezone.zelostech.com.cn/ezone/zelos/zmake-repo-public.git",
                                         "https://ezone.zelostech.com.cn/ezone/zelos/zmake-repo-public.git"), nil)
end

function test_giturl_zmake_repo_public_env(t)
    local name = "XMAKE_ZMAKE_REPO_PUBLIC_URL"
    local old = os.getenv(name)
    local newurl = "git@gitlab-server.zelostech.com.cn:zelos/zmake-repo-public.git"
    os.setenv(name, newurl)
    t:are_equal(giturl.zmake_repo_public("https://ezone.zelostech.com.cn/ezone/zelos/zmake-repo-public.git"), newurl)
    os.setenv(name, old or "")
end
