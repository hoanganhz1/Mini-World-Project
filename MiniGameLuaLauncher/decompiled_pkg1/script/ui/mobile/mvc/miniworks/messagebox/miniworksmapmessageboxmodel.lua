local MiniWorksMapMessageBoxModel = Class("MiniWorksMapMessageBoxModel", ClassList.UIBaseModel)

function MiniWorksMapMessageBoxModel:Create(param)
  return ClassList.MiniWorksMapMessageBoxModel.new(param)
end

function MiniWorksMapMessageBoxModel:Init()
end

function MiniWorksMapMessageBoxModel:InitData()
  local incomingParam = self:GetIncomingParam()
  self.data.callback = incomingParam.callback
end

function MiniWorksMapMessageBoxModel:GetContentData()
  local _owid = self:GetIncomingParam().owid
  local worlddesc = AccountManager:getMyWorldList():findWorldDesc(_owid)
  local TempType = worlddesc.TempType
  if worlddesc and TempType then
    if TempType == 1 then
      return GetS(34429)
    elseif TempType == 2 then
      return GetS(34433)
    else
      return ""
    end
  else
    return ""
  end
end

function MiniWorksMapMessageBoxModel:GetCallbackFun()
  return self.data.callback
end
