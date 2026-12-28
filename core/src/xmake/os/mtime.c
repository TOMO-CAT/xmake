/*!A cross-platform build utility based on Lua
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *
 * Copyright (C) 2015-present, TBOOX Open Source Group.
 *
 * @author      ruki
 * @file        mtime.c
 *
 */

/* *******************************************************
 * trace
 */
#define XU_TRACE_MODULE_NAME "mtime"
#define XU_TRACE_MODULE_DEBUG (0)

/* *******************************************************
 * includes
 */
#include "xmake/os/prefix.h"

/* *******************************************************
 * implementation
 */
xu_int_t xm_os_mtime(lua_State* lua)
{
    // check
    xu_assert_and_check_return_val(lua, 0);

    // get the path
    xu_char_t const* path = luaL_checkstring(lua, 1);
    xu_check_return_val(path, 0);

    // Return seconds and nanoseconds separately to avoid losing precision on LuaJIT.
    xu_bool_t      with_nsec = lua_type(lua, 2) == LUA_TSTRING && !xu_strcmp(lua_tostring(lua, 2), "ns");
    xu_file_info_t info      = {0};
    xu_bool_t      ok        = xu_file_info(path, &info);
    lua_pushinteger(lua, ok ? (lua_Integer)info.mtime : 0);
    if (with_nsec)
    {
        lua_pushinteger(lua, ok ? (lua_Integer)info.mtime_nsec : 0);
        return 2;
    }
    return 1;
}
