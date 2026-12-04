local activityTreasureHelpCtrl = Class("activityTreasureHelpCtrl", ClassList.UIBaseCtrl)

function activityTreasureHelpCtrl:Create(param)
  return ClassList[self.className].new(param)
end

function activityTreasureHelpCtrl:OnShow()
  self:RegisterEvent()
  self:OnGetNoticeModeExchange()
end

function activityTreasureHelpCtrl:OnRemove()
  self:UnRegisterEvent()
end

function activityTreasureHelpCtrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_close02, UIEventType_Click, self.OnClickBtn_close02, self)
end

function activityTreasureHelpCtrl:RegisterEvent()
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(EnumGameEvent.TreasureActivity_GetNoticeModeExchange, self.OnGetNoticeModeExchange, self)
end

function activityTreasureHelpCtrl:UnRegisterEvent()
  local eventMgr = GetInst("eventMgr")
  eventMgr:unRegister(EnumGameEvent.TreasureActivity_GetNoticeModeExchange, self.OnGetNoticeModeExchange, self)
end

function activityTreasureHelpCtrl:OnClickBtn_close02(obj, context)
  local miniUIManager = GetInst("MiniUIManager")
  miniUIManager:CloseUI("activityTreasureHelpAutoGen")
end

function activityTreasureHelpCtrl:OnGetNoticeModeExchange(eventName)
  local activityTreasureMgr = activityTreasureMgr
  if not activityTreasureMgr.noticeModeExchangeInfo then
    return
  end
  local convertItem1 = activityTreasureMgr.noticeModeExchangeInfo[1]
  if not convertItem1 or not convertItem1.langsDesc[1] then
    print("error: not have cfg convertItem1.langsDesc[1]")
    return
  end
  if tolua.isnull(self.view.root) then
    return
  end
  local langDesc = convertItem1.langsDesc[1]
  for i, v in ipairs(convertItem1.langsDesc) do
    if v.languageId == get_game_lang() then
      langDesc = v
    end
  end
  self.view:SetTipTxt(langDesc.desc)
end
