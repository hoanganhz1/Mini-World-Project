local activity_rulesCtrl = Class("activity_rulesCtrl", ClassList.UIBaseCtrl)

function activity_rulesCtrl:Create(param)
  return ClassList.activity_rulesCtrl.new(param)
end

function activity_rulesCtrl:Init(param)
  self.super:Init(param)
  self.showInActivityFrame = param and param.showInActivityFrame or false
end

function activity_rulesCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.view.root:makeFullScreen()
  self.view.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  local standby = 0
  if self.showInActivityFrame then
    standby = 1
  end
  self.view.widgets.langCtrl:setSelectedIndex(get_game_lang())
  standReportEvent("2106", "SIGNIN", "Rule", "view", {standby1 = standby})
end

function activity_rulesCtrl:Refresh()
  self.super:Refresh()
  self.view.root:SetFrameStrata(FS_HIGH)
  self.view.root:SetFrameLevel(4)
end

function activity_rulesCtrl:Reset()
  self.super:Reset()
end

function activity_rulesCtrl:FGUIHandleEvent(eventName)
end

function activity_rulesCtrl:N1Click(obj, context)
  GetInst("MiniUIManager"):CloseUI("activity_rulesAutoGen")
end
