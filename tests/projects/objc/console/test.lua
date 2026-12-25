function main(t)
    if os.host() == "macosx" then
        t:build()
    else
        return t:skip("wrong host platform")
    end
end
