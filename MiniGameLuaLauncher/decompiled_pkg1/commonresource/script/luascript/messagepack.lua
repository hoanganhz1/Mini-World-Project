local SIZEOF_NUMBER = string.pack and #string.pack("n", 0) or 8
local maxinteger, mininteger
if not jit and _VERSION < "Lua 5.3" then
  local loadstring = loadstring or load
  local luac = string.dump(loadstring("a = 1"))
  local header = {
    luac:sub(1, 12):byte(1, 12)
  }
  SIZEOF_NUMBER = header[11]
end
local assert = assert
local error = error
local pairs = pairs
local pcall = pcall
local setmetatable = setmetatable
local tostring = tostring
local type = type
local char = require("string").char
local format = require("string").format
local floor = require("math").floor
local tointeger = require("math").tointeger or floor
local frexp = require("math").frexp or require("mathx").frexp
local ldexp = require("math").ldexp or require("mathx").ldexp
local huge = require("math").huge
local tconcat = require("table").concat
local _ENV
local m = {}

local function argerror(caller, narg, extramsg)
  error("bad argument #" .. tostring(narg) .. " to " .. caller .. " (" .. extramsg .. ")" .. ", traceback: " .. debug.traceback())
end

local function typeerror(caller, narg, arg, tname)
  argerror(caller, narg, tname .. " expected, got " .. type(arg))
end

local function checktype(caller, narg, arg, tname)
  if type(arg) ~= tname then
    typeerror(caller, narg, arg, tname)
  end
end

local packers = setmetatable({}, {
  __index = function(t, k)
    print(debug.traceback())
    if pause then
      pause()
    end
    error("pack '" .. k .. "' is unimplemented")
  end
})
m.packers = packers
packers["nil"] = function(buffer)
  buffer[#buffer + 1] = char(192)
end

function packers.boolean(buffer, bool)
  if bool then
    buffer[#buffer + 1] = char(195)
  else
    buffer[#buffer + 1] = char(194)
  end
end

function packers.string_compat(buffer, str)
  local n = #str
  if n <= 31 then
    buffer[#buffer + 1] = char(160 + n)
  elseif n <= 65535 then
    buffer[#buffer + 1] = char(218, floor(n / 256), n % 256)
  elseif n <= 4294967295 then
    buffer[#buffer + 1] = char(219, floor(n / 16777216), floor(n / 65536) % 256, floor(n / 256) % 256, n % 256)
  else
    error("overflow in pack 'string_compat'")
  end
  buffer[#buffer + 1] = str
end

function packers._string(buffer, str)
  local n = #str
  if n <= 31 then
    buffer[#buffer + 1] = char(160 + n)
  elseif n <= 255 then
    buffer[#buffer + 1] = char(217, n)
  elseif n <= 65535 then
    buffer[#buffer + 1] = char(218, floor(n / 256), n % 256)
  elseif n <= 4294967295 then
    buffer[#buffer + 1] = char(219, floor(n / 16777216), floor(n / 65536) % 256, floor(n / 256) % 256, n % 256)
  else
    error("overflow in pack 'string'")
  end
  buffer[#buffer + 1] = str
end

function packers.binary(buffer, str)
  local n = #str
  if n <= 255 then
    buffer[#buffer + 1] = char(196, n)
  elseif n <= 65535 then
    buffer[#buffer + 1] = char(197, floor(n / 256), n % 256)
  elseif n <= 4294967295 then
    buffer[#buffer + 1] = char(198, floor(n / 16777216), floor(n / 65536) % 256, floor(n / 256) % 256, n % 256)
  else
    error("overflow in pack 'binary'")
  end
  buffer[#buffer + 1] = str
end

local function set_string(str)
  if str == "string_compat" then
    packers.string = packers.string_compat
  elseif str == "string" then
    packers.string = packers._string
  elseif str == "binary" then
    packers.string = packers.binary
  else
    argerror("set_string", 1, "invalid option '" .. str .. "'")
  end
end

m.set_string = set_string

function packers.map(buffer, tbl, n)
  if n <= 15 then
    buffer[#buffer + 1] = char(128 + n)
  elseif n <= 65535 then
    buffer[#buffer + 1] = char(222, floor(n / 256), n % 256)
  elseif n <= 4294967295 then
    buffer[#buffer + 1] = char(223, floor(n / 16777216), floor(n / 65536) % 256, floor(n / 256) % 256, n % 256)
  else
    error("overflow in pack 'map'")
  end
  for k, v in pairs(tbl) do
    if type(v) ~= "function" and type(v) ~= "thread" and type(v) ~= "userdata" then
      packers[type(k)](buffer, k)
      packers[type(v)](buffer, v)
    end
  end
end

function packers.array(buffer, tbl, n)
  if n <= 15 then
    buffer[#buffer + 1] = char(144 + n)
  elseif n <= 65535 then
    buffer[#buffer + 1] = char(220, floor(n / 256), n % 256)
  elseif n <= 4294967295 then
    buffer[#buffer + 1] = char(221, floor(n / 16777216), floor(n / 65536) % 256, floor(n / 256) % 256, n % 256)
  else
    error("overflow in pack 'array'")
  end
  for i = 1, n do
    local v = tbl[i]
    packers[type(v)](buffer, v)
  end
end

local function set_array(array)
  if array == "without_hole" then
    function packers._table(buffer, tbl)
      local is_map, n, max = false, 0, 0
      
      for k in pairs(tbl) do
        if type(k) == "number" and 0 < k then
          if k > max then
            max = k
          end
        else
          is_map = true
        end
        n = n + 1
      end
      if max ~= n then
        is_map = true
      end
      if is_map then
        packers.map(buffer, tbl, n)
      else
        packers.array(buffer, tbl, n)
      end
    end
  elseif array == "with_hole" then
    function packers._table(buffer, tbl)
      local is_map, n, max = false, 0, 0
      
      for k in pairs(tbl) do
        if type(k) == "number" and 0 < k then
          if k > max then
            max = k
          end
        else
          is_map = true
        end
        n = n + 1
      end
      if is_map then
        packers.map(buffer, tbl, n)
      else
        packers.array(buffer, tbl, max)
      end
    end
  elseif array == "always_as_map" then
    function packers._table(buffer, tbl)
      local n = 0
      
      for k in pairs(tbl) do
        n = n + 1
      end
      packers.map(buffer, tbl, n)
    end
  else
    argerror("set_array", 1, "invalid option '" .. array .. "'")
  end
end

m.set_array = set_array

function packers.table(buffer, tbl)
  packers._table(buffer, tbl)
end

function packers.unsigned(buffer, n)
  if 0 <= n then
    if n <= 127 then
      buffer[#buffer + 1] = char(n)
    elseif n <= 255 then
      buffer[#buffer + 1] = char(204, n)
    elseif n <= 65535 then
      buffer[#buffer + 1] = char(205, floor(n / 256), n % 256)
    elseif n <= 4294967295 then
      buffer[#buffer + 1] = char(206, floor(n / 16777216), floor(n / 65536) % 256, floor(n / 256) % 256, n % 256)
    else
      buffer[#buffer + 1] = char(207, 0, floor(n / 281474976710656) % 256, floor(n / 1099511627776) % 256, floor(n / 4294967296) % 256, floor(n / 16777216) % 256, floor(n / 65536) % 256, floor(n / 256) % 256, n % 256)
    end
  elseif -32 <= n then
    buffer[#buffer + 1] = char(256 + n)
  elseif -128 <= n then
    buffer[#buffer + 1] = char(208, 256 + n)
  elseif -32768 <= n then
    n = 65536 + n
    buffer[#buffer + 1] = char(209, floor(n / 256), n % 256)
  elseif -2147483648 <= n then
    n = 4294967296 + n
    buffer[#buffer + 1] = char(210, floor(n / 16777216), floor(n / 65536) % 256, floor(n / 256) % 256, n % 256)
  else
    buffer[#buffer + 1] = char(211, 255, floor(n / 281474976710656) % 256, floor(n / 1099511627776) % 256, floor(n / 4294967296) % 256, floor(n / 16777216) % 256, floor(n / 65536) % 256, floor(n / 256) % 256, n % 256)
  end
end

function packers.signed(buffer, n)
  if 0 <= n then
    if n <= 127 then
      buffer[#buffer + 1] = char(n)
    elseif n <= 32767 then
      buffer[#buffer + 1] = char(209, floor(n / 256), n % 256)
    elseif n <= 2147483647 then
      buffer[#buffer + 1] = char(210, floor(n / 16777216), floor(n / 65536) % 256, floor(n / 256) % 256, n % 256)
    else
      buffer[#buffer + 1] = char(211, 0, floor(n / 281474976710656) % 256, floor(n / 1099511627776) % 256, floor(n / 4294967296) % 256, floor(n / 16777216) % 256, floor(n / 65536) % 256, floor(n / 256) % 256, n % 256)
    end
  elseif -32 <= n then
    buffer[#buffer + 1] = char(256 + n)
  elseif -128 <= n then
    buffer[#buffer + 1] = char(208, 256 + n)
  elseif -32768 <= n then
    n = 65536 + n
    buffer[#buffer + 1] = char(209, floor(n / 256), n % 256)
  elseif -2147483648 <= n then
    n = 4294967296 + n
    buffer[#buffer + 1] = char(210, floor(n / 16777216), floor(n / 65536) % 256, floor(n / 256) % 256, n % 256)
  else
    buffer[#buffer + 1] = char(211, 255, floor(n / 281474976710656) % 256, floor(n / 1099511627776) % 256, floor(n / 4294967296) % 256, floor(n / 16777216) % 256, floor(n / 65536) % 256, floor(n / 256) % 256, n % 256)
  end
end

local function set_integer(integer)
  if integer == "unsigned" then
    packers.integer = packers.unsigned
  elseif integer == "signed" then
    packers.integer = packers.signed
  else
    argerror("set_integer", 1, "invalid option '" .. integer .. "'")
  end
end

m.set_integer = set_integer

function packers.float(buffer, n)
  local sign = 0
  if n < 0 then
    sign = 128
    n = -n
  end
  local mant, expo = frexp(n)
  if mant ~= mant then
    buffer[#buffer + 1] = char(202, 255, 136, 0, 0)
  elseif mant == huge or 128 < expo then
    if sign == 0 then
      buffer[#buffer + 1] = char(202, 127, 128, 0, 0)
    else
      buffer[#buffer + 1] = char(202, 255, 128, 0, 0)
    end
  elseif mant == 0 and expo == 0 or expo < -126 then
    buffer[#buffer + 1] = char(202, sign, 0, 0, 0)
  else
    expo = expo + 126
    mant = floor((mant * 2 - 1) * ldexp(0.5, 24))
    buffer[#buffer + 1] = char(202, sign + floor(expo / 2), expo % 2 * 128 + floor(mant / 65536), floor(mant / 256) % 256, mant % 256)
  end
end

function packers.double(buffer, n)
  local sign = 0
  if n < 0 then
    sign = 128
    n = -n
  end
  local mant, expo = frexp(n)
  if mant ~= mant then
    buffer[#buffer + 1] = char(203, 255, 248, 0, 0, 0, 0, 0, 0)
  elseif mant == huge or 1024 < expo then
    if sign == 0 then
      buffer[#buffer + 1] = char(203, 127, 240, 0, 0, 0, 0, 0, 0)
    else
      buffer[#buffer + 1] = char(203, 255, 240, 0, 0, 0, 0, 0, 0)
    end
  elseif mant == 0 and expo == 0 or expo < -1022 then
    buffer[#buffer + 1] = char(203, sign, 0, 0, 0, 0, 0, 0, 0)
  else
    expo = expo + 1022
    mant = floor((mant * 2 - 1) * ldexp(0.5, 53))
    buffer[#buffer + 1] = char(203, sign + floor(expo / 16), expo % 16 * 16 + floor(mant / 281474976710656), floor(mant / 1099511627776) % 256, floor(mant / 4294967296) % 256, floor(mant / 16777216) % 256, floor(mant / 65536) % 256, floor(mant / 256) % 256, mant % 256)
  end
end

local function set_number(number)
  if number == "float" then
    function packers.number(buffer, n)
      if floor(n) == n and n < maxinteger and n > mininteger then
        packers.integer(buffer, n)
      else
        packers.float(buffer, n)
      end
    end
  elseif number == "double" then
    function packers.number(buffer, n)
      if floor(n) == n and n < maxinteger and n > mininteger then
        packers.integer(buffer, n)
      else
        packers.double(buffer, n)
      end
    end
  else
    argerror("set_number", 1, "invalid option '" .. number .. "'")
  end
end

m.set_number = set_number
for k = 0, 4 do
  local n = tointeger(2 ^ k)
  local fixext = 212 + k
  packers["fixext" .. tostring(n)] = function(buffer, tag, data)
    assert(#data == n, "bad length for fixext" .. tostring(n))
    buffer[#buffer + 1] = char(fixext, tag < 0 and tag + 256 or tag)
    buffer[#buffer + 1] = data
  end
end

function packers.ext(buffer, tag, data)
  local n = #data
  if n <= 255 then
    buffer[#buffer + 1] = char(199, n, tag < 0 and tag + 256 or tag)
  elseif n <= 65535 then
    buffer[#buffer + 1] = char(200, floor(n / 256), n % 256, tag < 0 and tag + 256 or tag)
  elseif n <= 4294967295 then
    buffer[#buffer + 1] = char(201, floor(n / 16777216), floor(n / 65536) % 256, floor(n / 256) % 256, n % 256, tag < 0 and tag + 256 or tag)
  else
    error("overflow in pack 'ext'")
  end
  buffer[#buffer + 1] = data
end

function m.pack(data)
  local buffer = {}
  packers[type(data)](buffer, data)
  return tconcat(buffer)
end

local unpackers

local function _unpack(c)
  local s, i, j = c.s, c.i, c.j
  if i > j then
    c:underflow(i)
    s, i, j = c.s, c.i, c.j
  end
  local val = s:sub(i, i):byte()
  c.i = i + 1
  return unpackers[val](c, val)
end

local function unpack_str(c, n)
  local s, i, j = c.s, c.i, c.j
  local e = i + n - 1
  if j < e or n < 0 then
    c:underflow(e)
    s, i, j = c.s, c.i, c.j
    e = i + n - 1
  end
  c.i = i + n
  return s:sub(i, e)
end

local function unpack_array(c, n)
  local t = {}
  for i = 1, n do
    t[i] = _unpack(c)
  end
  return t
end

local function unpack_map(c, n)
  local t = {}
  for i = 1, n do
    local k = _unpack(c)
    local val = _unpack(c)
    if k == nil or k ~= k then
      k = m.sentinel
    end
    if k ~= nil then
      t[k] = val
    end
  end
  return t
end

local function unpack_float(c)
  local s, i, j = c.s, c.i, c.j
  if j < i + 3 then
    c:underflow(i + 3)
    s, i, j = c.s, c.i, c.j
  end
  local b1, b2, b3, b4 = s:sub(i, i + 3):byte(1, 4)
  local sign = 127 < b1
  local expo = b1 % 128 * 2 + floor(b2 / 128)
  local mant = (b2 % 128 * 256 + b3) * 256 + b4
  if sign then
    sign = -1
  else
    sign = 1
  end
  local n
  if mant == 0 and expo == 0 then
    n = sign * 0
  elseif expo == 255 then
    if mant == 0 then
      n = sign * huge
    else
      n = 0 / 0
    end
  else
    n = sign * ldexp(1 + mant / 8388608, expo - 127)
  end
  c.i = i + 4
  return n
end

local function unpack_double(c)
  local s, i, j = c.s, c.i, c.j
  if j < i + 7 then
    c:underflow(i + 7)
    s, i, j = c.s, c.i, c.j
  end
  local b1, b2, b3, b4, b5, b6, b7, b8 = s:sub(i, i + 7):byte(1, 8)
  local sign = 127 < b1
  local expo = b1 % 128 * 16 + floor(b2 / 16)
  local mant = (((((b2 % 16 * 256 + b3) * 256 + b4) * 256 + b5) * 256 + b6) * 256 + b7) * 256 + b8
  if sign then
    sign = -1
  else
    sign = 1
  end
  local n
  if mant == 0 and expo == 0 then
    n = sign * 0
  elseif expo == 2047 then
    if mant == 0 then
      n = sign * huge
    else
      n = 0 / 0
    end
  else
    n = sign * ldexp(1 + mant / 4503599627370496, expo - 1023)
  end
  c.i = i + 8
  return n
end

local function unpack_uint8(c)
  local s, i, j = c.s, c.i, c.j
  if i > j then
    c:underflow(i)
    s, i, j = c.s, c.i, c.j
  end
  local b1 = s:sub(i, i):byte()
  c.i = i + 1
  return b1
end

local function unpack_uint16(c)
  local s, i, j = c.s, c.i, c.j
  if j < i + 1 then
    c:underflow(i + 1)
    s, i, j = c.s, c.i, c.j
  end
  local b1, b2 = s:sub(i, i + 1):byte(1, 2)
  c.i = i + 2
  return b1 * 256 + b2
end

local function unpack_uint32(c)
  local s, i, j = c.s, c.i, c.j
  if j < i + 3 then
    c:underflow(i + 3)
    s, i, j = c.s, c.i, c.j
  end
  local b1, b2, b3, b4 = s:sub(i, i + 3):byte(1, 4)
  c.i = i + 4
  return ((b1 * 256 + b2) * 256 + b3) * 256 + b4
end

local function unpack_uint64(c)
  local s, i, j = c.s, c.i, c.j
  if j < i + 7 then
    c:underflow(i + 7)
    s, i, j = c.s, c.i, c.j
  end
  local b1, b2, b3, b4, b5, b6, b7, b8 = s:sub(i, i + 7):byte(1, 8)
  c.i = i + 8
  return ((((((b1 * 256 + b2) * 256 + b3) * 256 + b4) * 256 + b5) * 256 + b6) * 256 + b7) * 256 + b8
end

local function unpack_int8(c)
  local s, i, j = c.s, c.i, c.j
  if i > j then
    c:underflow(i)
    s, i, j = c.s, c.i, c.j
  end
  local b1 = s:sub(i, i):byte()
  c.i = i + 1
  if b1 < 128 then
    return b1
  else
    return b1 - 256
  end
end

local function unpack_int16(c)
  local s, i, j = c.s, c.i, c.j
  if j < i + 1 then
    c:underflow(i + 1)
    s, i, j = c.s, c.i, c.j
  end
  local b1, b2 = s:sub(i, i + 1):byte(1, 2)
  c.i = i + 2
  if b1 < 128 then
    return b1 * 256 + b2
  else
    return (b1 - 255) * 256 + (b2 - 255) - 1
  end
end

local function unpack_int32(c)
  local s, i, j = c.s, c.i, c.j
  if j < i + 3 then
    c:underflow(i + 3)
    s, i, j = c.s, c.i, c.j
  end
  local b1, b2, b3, b4 = s:sub(i, i + 3):byte(1, 4)
  c.i = i + 4
  if b1 < 128 then
    return ((b1 * 256 + b2) * 256 + b3) * 256 + b4
  else
    return (((b1 - 255) * 256 + (b2 - 255)) * 256 + (b3 - 255)) * 256 + (b4 - 255) - 1
  end
end

local function unpack_int64(c)
  local s, i, j = c.s, c.i, c.j
  if j < i + 7 then
    c:underflow(i + 7)
    s, i, j = c.s, c.i, c.j
  end
  local b1, b2, b3, b4, b5, b6, b7, b8 = s:sub(i, i + 7):byte(1, 8)
  c.i = i + 8
  if b1 < 128 then
    return ((((((b1 * 256 + b2) * 256 + b3) * 256 + b4) * 256 + b5) * 256 + b6) * 256 + b7) * 256 + b8
  else
    return (((((((b1 - 255) * 256 + (b2 - 255)) * 256 + (b3 - 255)) * 256 + (b4 - 255)) * 256 + (b5 - 255)) * 256 + (b6 - 255)) * 256 + (b7 - 255)) * 256 + (b8 - 255) - 1
  end
end

function m.build_ext(tag, data)
  return nil
end

local function unpack_ext(c, n, tag)
  local s, i, j = c.s, c.i, c.j
  local e = i + n - 1
  if j < e or n < 0 then
    c:underflow(e)
    s, i, j = c.s, c.i, c.j
    e = i + n - 1
  end
  c.i = i + n
  return m.build_ext(tag, s:sub(i, e))
end

unpackers = {
  [192] = function()
    return nil
  end,
  [194] = function()
    return false
  end,
  [195] = function()
    return true
  end,
  [196] = function(c)
    return unpack_str(c, unpack_uint8(c))
  end,
  [197] = function(c)
    return unpack_str(c, unpack_uint16(c))
  end,
  [198] = function(c)
    return unpack_str(c, unpack_uint32(c))
  end,
  [199] = function(c)
    return unpack_ext(c, unpack_uint8(c), unpack_int8(c))
  end,
  [200] = function(c)
    return unpack_ext(c, unpack_uint16(c), unpack_int8(c))
  end,
  [201] = function(c)
    return unpack_ext(c, unpack_uint32(c), unpack_int8(c))
  end,
  [202] = unpack_float,
  [203] = unpack_double,
  [204] = unpack_uint8,
  [205] = unpack_uint16,
  [206] = unpack_uint32,
  [207] = unpack_uint64,
  [208] = unpack_int8,
  [209] = unpack_int16,
  [210] = unpack_int32,
  [211] = unpack_int64,
  [212] = function(c)
    return unpack_ext(c, 1, unpack_int8(c))
  end,
  [213] = function(c)
    return unpack_ext(c, 2, unpack_int8(c))
  end,
  [214] = function(c)
    return unpack_ext(c, 4, unpack_int8(c))
  end,
  [215] = function(c)
    return unpack_ext(c, 8, unpack_int8(c))
  end,
  [216] = function(c)
    return unpack_ext(c, 16, unpack_int8(c))
  end,
  [217] = function(c)
    return unpack_str(c, unpack_uint8(c))
  end,
  [218] = function(c)
    return unpack_str(c, unpack_uint16(c))
  end,
  [219] = function(c)
    return unpack_str(c, unpack_uint32(c))
  end,
  [220] = function(c)
    return unpack_array(c, unpack_uint16(c))
  end,
  [221] = function(c)
    return unpack_array(c, unpack_uint32(c))
  end,
  [222] = function(c)
    return unpack_map(c, unpack_uint16(c))
  end,
  [223] = function(c)
    return unpack_map(c, unpack_uint32(c))
  end
}
m.unpackers = setmetatable(unpackers, {
  __index = function(t, k)
    if k < 192 then
      if k < 128 then
        return function(c, val)
          return val
        end
      elseif k < 144 then
        return function(c, val)
          return unpack_map(c, val % 16)
        end
      elseif k < 160 then
        return function(c, val)
          return unpack_array(c, val % 16)
        end
      else
        return function(c, val)
          return unpack_str(c, val % 32)
        end
      end
    elseif 223 < k then
      return function(c, val)
        return val - 256
      end
    else
      return function()
        error("unpack '" .. format("0x%X", k) .. "' is unimplemented")
      end
    end
  end
})

local function cursor_string(str)
  return {
    s = str,
    i = 1,
    j = #str,
    underflow = function(self)
      error("missing bytes")
    end
  }
end

local function cursor_loader(ld)
  return {
    s = "",
    i = 1,
    j = 0,
    underflow = function(self, e)
      self.s = self.s:sub(self.i)
      e = e - self.i + 1
      self.i = 1
      self.j = 0
      while e > self.j do
        local chunk = ld()
        if not chunk then
          error("missing bytes")
        end
        self.s = self.s .. chunk
        self.j = #self.s
      end
    end
  }
end

function m.unpack(s)
  checktype("unpack", 1, s, "string")
  local cursor = cursor_string(s)
  local data = _unpack(cursor)
  if cursor.i < cursor.j then
    error("extra bytes")
  end
  return data
end

function m.unpacker(src)
  if type(src) == "string" then
    local cursor = cursor_string(src)
    return function()
      if cursor.i <= cursor.j then
        return cursor.i, _unpack(cursor)
      end
    end
  elseif type(src) == "function" then
    local cursor = cursor_loader(src)
    return function()
      if cursor.i > cursor.j then
        pcall(cursor.underflow, cursor, cursor.i)
      end
      if cursor.i <= cursor.j then
        return true, _unpack(cursor)
      end
    end
  else
    argerror("unpacker", 1, "string or function expected, got " .. type(src))
  end
end

set_string("string_compat")
set_integer("unsigned")
if SIZEOF_NUMBER == 4 then
  maxinteger = 16777215
  mininteger = -maxinteger
  m.small_lua = true
  unpackers[203] = nil
  unpackers[207] = nil
  unpackers[211] = nil
  set_number("float")
else
  maxinteger = 9007199254740991
  mininteger = -maxinteger
  set_number("double")
  if 8 < SIZEOF_NUMBER then
    m.long_double = true
  end
end
set_array("without_hole")
m._VERSION = "0.4.0"
m._DESCRIPTION = "lua-MessagePack : a pure Lua implementation"
m._COPYRIGHT = "Copyright (c) 2012-2016 Francois Perrad"

function m.setPackerDecimal(msgpack)
  if msgpack and msgpack.packers and msgpack.packers.integer then
    function msgpack.packers.integer(buffer, n)
      if 0 <= n then
        if n <= 127 then
          buffer[#buffer + 1] = char(n)
        elseif n <= 255 then
          buffer[#buffer + 1] = char(204, n)
        elseif n <= 65535 then
          buffer[#buffer + 1] = char(205, floor(n / 256), n % 256)
        elseif n <= 4294967295 then
          buffer[#buffer + 1] = char(206, floor(n / 16777216), floor(n / 65536) % 256, floor(n / 256) % 256, n % 256)
        else
          buffer[#buffer + 1] = char(207, 0, floor(n / 281474976710656) % 256, floor(n / 1099511627776) % 256, floor(n / 4294967296) % 256, floor(n / 16777216) % 256, floor(n / 65536) % 256, floor(n / 256) % 256, n % 256)
        end
      elseif -32 <= n then
        buffer[#buffer + 1] = char(256 + n)
      elseif -128 <= n then
        buffer[#buffer + 1] = char(208, 256 + n)
      elseif -32768 <= n then
        n = 65536 + n
        buffer[#buffer + 1] = char(209, floor(n / 256), n % 256)
      elseif -2147483648 <= n then
        n = 4294967296 + n
        buffer[#buffer + 1] = char(210, floor(n / 16777216), floor(n / 65536) % 256, floor(n / 256) % 256, n % 256)
      else
        buffer[#buffer + 1] = char(211, 255, floor(n / 281474976710656) % 256, floor(n / 1099511627776) % 256, floor(n / 4294967296) % 256, floor(n / 16777216) % 256, floor(n / 65536) % 256, floor(n / 256) % 256, n % 256)
      end
    end
  end
end

return m
