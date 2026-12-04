require("luascript.DebugTools.lua")
require("luascript.socket.lua")
require("luascript.LuaPanda.lua")

function C_LuaPanda_Debug_Start(sIp, nPort)
  LuaPanda.start(sIp, nPort)
end
