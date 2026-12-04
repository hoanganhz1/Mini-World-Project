local newbie_reward_v13Ctrl = Class("newbie_reward_v13Ctrl", ClassList.UIBaseCtrl)

function newbie_reward_v13Ctrl:Create(param)
  return ClassList.newbie_reward_v13Ctrl.new(param)
end

function newbie_reward_v13Ctrl:Init(param)
  self.super:Init(param)
end

function newbie_reward_v13Ctrl:Start()
  self.super:Start()
  self.view:InitView()
end

function newbie_reward_v13Ctrl:Refresh()
  self.super:Refresh()
  NewbieGuideManager:SetGuideFinishFlag(NewbieGuideManager.GUIDE_FLAG_GO_HALL, true)
  NewbieGuideManager:SetGuideFlagByPos(NewbieGuideManager.GUIDE_FLAG_GO_HALL)
  local skins = GetInst("UserTaskDataManager").data.NewNoviceTaskData.try_suit_award
  if skins then
    self.view.widgets.board_welfare:setURL("ui/mobile/texture0/bigtex/board_welfare.png")
    self.view.widgets.list_role:setNumItems(#skins)
    self.selectIndex = nil
    for i = 1, 3 do
      local obj = self.view.widgets.list_role:getChildAt(i - 1)
      obj:getChild("n1"):setVisible(false)
    end
    standReportEvent("9934", "NEWPLAYER_GUIDE_LIMITEDSKIN", "-", "view")
  end
end

function newbie_reward_v13Ctrl:Reset()
  self.super:Reset()
end

function newbie_reward_v13Ctrl:FGUIHandleEvent(eventName)
end

function newbie_reward_v13Ctrl:frameBtn_closeClick()
  standReportEvent("9934", "NEWPLAYER_GUIDE_LIMITEDSKIN", "CloseButton", "click")
  GetInst("MiniUIManager"):CloseUI("newbie_reward_v13AutoGen", true)
end

function newbie_reward_v13Ctrl:BtnGetClick()
  if not self.selectIndex then
    ShowGameTips(GetS(1001204))
    return
  end
  GetInst("UserTaskDataManager"):ReqAcceptNoviceTask({
    award_select = self.selectIndex
  }, function(ret)
    print("ReqAcceptNoviceTask ", ret)
    if ret.ret == 0 then
      ShowGameTips(GetS(758))
      GetInst("UserTaskDataManager"):RefreshNewNoviceTasks(ret.msg.tasks)
      RefreshNewNoviceTaskBtnRedTag()
      self:frameBtn_closeClick()
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/newNoviceTask",
        "miniui/miniworld/c_newNoviceTask"
      })
      GetInst("MiniUIManager"):OpenUI("NewNoviceTaskLanding", "miniui/miniworld/newNoviceTask", "NewNoviceTaskLandingAutoGen")
      standReportEvent("9934", "NEWPLAYER_GUIDE_LIMITEDSKIN", "StartButton", "click", {
        standby1 = self.selectIndex,
        standby2 = 1
      })
    else
      standReportEvent("9934", "NEWPLAYER_GUIDE_LIMITEDSKIN", "StartButton", "click", {
        standby1 = self.selectIndex,
        standby2 = 0
      })
    end
  end)
end

function newbie_reward_v13Ctrl:list_roleItemRenderer(comp, idx, obj)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  local try_suit_award = GetInst("UserTaskDataManager"):GetNewNoviceTaskStatus().try_suit_award[idx + 1]
  local modelIds = {}
  for k, v in ipairs(try_suit_award) do
    local itemDef = DefMgr:getItemDef(v.itemId)
    if itemDef and itemDef.ShowId then
      table.insert(modelIds, itemDef.ShowId)
    end
  end
  local btn = itemObj:getChild("n8")
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function(obj, context)
    self.selectIndex = idx + 1
    for i = 1, 3 do
      local obj = self.view.widgets.list_role:getChildAt(i - 1)
      if self.selectIndex == i then
        obj:getChild("n1"):setVisible(true)
      else
        obj:getChild("n1"):setVisible(false)
      end
    end
  end)
  local c1 = itemObj:getController("c1")
  c1:setSelectedIndex(idx)
end
