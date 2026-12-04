local DeveloperQuickEntryModel = Class("DeveloperQuickEntryModel", ClassList.UIBaseModel)

function DeveloperQuickEntryModel:Create(param)
  return ClassList.DeveloperQuickEntryModel.new(param)
end

function DeveloperQuickEntryModel:Init()
  self.data.MapShareState = 1
end

function DeveloperQuickEntryModel:ReSetMapShareState()
  local wdesc = AccountManager:getCurWorldDesc()
  local state = self.define.mapShareState.notShare
  if wdesc then
    local owid = wdesc.worldid
    local open = wdesc.open
    local OpenSvr = wdesc.OpenSvr
    print("ReSetMapShareState: owid = ", owid, ", open = ", open, ", OpenSvr = ", OpenSvr)
    if open == 0 then
      state = self.define.mapShareState.notShare
    elseif open == 1 then
      if OpenSvr == 1 or OpenSvr == 10 or OpenSvr == 17 then
        state = self.define.mapShareState.shared
      elseif OpenSvr == 9 then
        state = self.define.mapShareState.recheck
      else
        state = self.define.mapShareState.check
      end
    end
  end
  self.MapShareState = state
  return state
end

function DeveloperQuickEntryModel:GetMapShareState()
  return self.data.MapShareState
end

function DeveloperQuickEntryModel:SetWorkSpaceInfo(info)
  self.data.WorkSpaceInfo = info
end

function DeveloperQuickEntryModel:GetWorkSpaceInfo()
  return self.data.WorkSpaceInfo
end
