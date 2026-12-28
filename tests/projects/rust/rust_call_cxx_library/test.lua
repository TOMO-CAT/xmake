function main(t)
    -- rust 不支持绝对路径链接静态库, 在和 c++ rule 组合的时候会有问题, 我们先关闭这个单测
    return t:skip("wrong host platform")
end
