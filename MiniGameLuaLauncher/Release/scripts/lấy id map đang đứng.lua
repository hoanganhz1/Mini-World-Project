-- @desc Lấy nhanh Map ID khi đang trong map
local owid = (G_GetFromMapid and G_GetFromMapid() or 0)
if owid == 0 then owid = (RoomInteractiveData and RoomInteractiveData.curMapwid) or 0 end
if owid == 0 and CurWorld then owid = CurWorld:getOWID() end
pcall(function() GetClientInfo():clickCopy(tostring(owid)) end)
return "Map ID: " .. tostring(owid)