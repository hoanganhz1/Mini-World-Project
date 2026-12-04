local SimpleCreateTeamBoxCtrl = Class("SimpleCreateTeamBoxCtrl", ClassList.UIBaseCtrl)

function SimpleCreateTeamBoxCtrl:Create(param)
  return ClassList.SimpleCreateTeamBoxCtrl.new(param)
end

function SimpleCreateTeamBoxCtrl:Init(param)
  self.super:Init(param)
  self.playTab = {
    2,
    3,
    4,
    5,
    6
  }
end

function SimpleCreateTeamBoxCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function SimpleCreateTeamBoxCtrl:Refresh()
  self.super:Refresh()
  self.controllers.tab:setSelectedIndex(self.controllers.tab:getPageCount() - 1)
  local incomingParam = self.model:GetIncomingParam() or {}
  if "number" == type(incomingParam.customLevel) then
    self.view.root:SetFrameLevel(incomingParam.customLevel)
    local dropdown = self.view.widgets.comboGameType:getDropdown()
    if dropdown then
      dropdown:SetFrameLevel(incomingParam.customLevel + 1)
    end
  end
end

function SimpleCreateTeamBoxCtrl:Reset()
  self.super:Reset()
  if not tolua.isnull(self.view.widgets.comboGameType) then
    local dropdown = self.view.widgets.comboGameType:getDropdown()
    if dropdown and dropdown:getParent() then
      dropdown:getParent():hidePopup(dropdown)
    end
  end
end

function SimpleCreateTeamBoxCtrl:Remove()
  self.super:Reset()
  if not tolua.isnull(self.view.widgets.comboGameType) then
    local dropdown = self.view.widgets.comboGameType:getDropdown()
    if dropdown and dropdown:getParent() then
      dropdown:getParent():hidePopup(dropdown)
    end
  end
end

function SimpleCreateTeamBoxCtrl:FGUIHandleEvent(eventName)
end

function SimpleCreateTeamBoxCtrl:CloseUI()
  GetInst("MiniUIManager"):CloseUI("SimpleCreateTeamBoxAutoGen")
end

function SimpleCreateTeamBoxCtrl:ButtonCancelClick(obj, context)
  self:CloseUI()
end

function SimpleCreateTeamBoxCtrl:ButtonCloseClick(obj, context)
  self:CloseUI()
end

function SimpleCreateTeamBoxCtrl:ButtonSureClick(obj, context)
  local maxMember = self.playTab[self.controllers.tab:getSelectedIndex() + 1] or 6
  local gameTypeStr = self.view:GetGameTypeStr()
  local incomingParam = self.model:GetIncomingParam() or {}
  local callBack = incomingParam.callBack or function()
  end
  if incomingParam.preOrganize then
    callBack(maxMember, gameTypeStr)
  else
    local param = {
      member_max = maxMember,
      is_private = 0,
      gender = ns_playercenter.gender or 0,
      name = AccountManager:getNickName()
    }
    
    local function afterCb()
      local teamdata = GetInst("TeamupService").GetTeamupData()
      if teamdata and teamdata.id and teamdata.id > 0 then
        GetInst("TeamupService"):SetGameTypeStr(gameTypeStr)
        callBack(maxMember, gameTypeStr)
      end
    end
    
    GetInst("TeamupPreSetService"):ReqCreateTeamSync(param, nil, afterCb)
  end
  self:CloseUI()
end
