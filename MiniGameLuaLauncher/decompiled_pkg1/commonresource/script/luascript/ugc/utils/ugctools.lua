_G.UGCTools = {}

function _G.UGCTools.GetS(id)
  if type(id) == "number" then
    return DefMgr:getStringDef(id)
  else
    return ""
  end
end
