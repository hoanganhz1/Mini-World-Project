local mnw = _G.mnw_my_global
local util = {}

function util:SetUvByPathAndName(ui, uvPath, uvName)
  if ui and uvPath and uvPath then
    ui:SetTextureHuiresXml(uvPath)
    ui:SetTexUV(uvName)
  end
end

function util:CallCFunc(ptrObj, funName, ...)
  if not ptrObj or not type(ptrObj.funName) == "function" then
    print("CallCFunc error ", tostring(ptrObj), "-", tostring(funName), "-", ...)
    return false
  end
  return ptrObj[funName](ptrObj, ...)
end

mnw:SetG("util", util)
