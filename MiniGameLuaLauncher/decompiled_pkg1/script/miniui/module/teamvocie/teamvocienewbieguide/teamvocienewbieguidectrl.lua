local TeamVocieNewbieGuideCtrl = Class("TeamVocieNewbieGuideCtrl", ClassList.UIBaseCtrl)

function TeamVocieNewbieGuideCtrl:Create(param)
  return ClassList.TeamVocieNewbieGuideCtrl.new(param)
end

function TeamVocieNewbieGuideCtrl:Init(param)
  self.super:Init(param)
end

function TeamVocieNewbieGuideCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:RegEvent()
  local node = self.model:GetNode()
  if node then
    if self.model:GetIncomingParam().isNew then
      local temp = node:localToGlobal({x = 0, y = 0})
      local left = temp.x
      local top = temp.y
      temp = node:localToGlobal({
        x = node:getWidth(),
        y = node:getHeight()
      })
      local width = temp.x - left
      local height = temp.y - top
      local rect = {
        x = left,
        y = top,
        w = width,
        h = height
      }
      rect.x = rect.x - self.view.widgets.comm:getWidth() / 2 + rect.w / 2
      rect.y = rect.y - self.view.widgets.comm:getHeight() / 2 - rect.h / 3 * 2
      local alignPos = self.view.root:globalToLocal({
        x = rect.x,
        y = rect.y
      })
      self.view.widgets.comm:setX(alignPos.x)
      self.view.widgets.comm:setY(alignPos.y)
    else
      local left = node:GetRealLeft()
      local top = node:GetRealTop()
      local width = node:GetRealRight() - node:GetRealLeft()
      local height = node:GetRealBottom() - node:GetRealTop()
      local rect = {
        x = left,
        y = top,
        w = width,
        h = height
      }
      rect.x = rect.x + (UIFrameMgr:GetScreenEdge() or 0) - self.view.widgets.comm:getWidth() / 2 + rect.w / 2
      rect.y = rect.y - self.view.widgets.comm:getHeight() / 2 - rect.h / 3 * 2
      local alignPos = self.view.root:globalToLocal({
        x = rect.x,
        y = rect.y
      })
      self.view.widgets.comm:setX(alignPos.x)
      self.view.widgets.comm:setY(alignPos.y)
    end
  else
    GetInst("MiniUIManager"):CloseUI("TeamVocieNewbieGuideAutoGen")
  end
end

function TeamVocieNewbieGuideCtrl:Refresh()
  self.super:Refresh()
end

function TeamVocieNewbieGuideCtrl:RegEvent()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.click, UIEventType_Click, function(obj, context)
    if self.Click then
      self:Click(obj, context)
    end
  end)
end

function TeamVocieNewbieGuideCtrl:Click(obj, context)
  GetInst("TeamVocieManage"):TeamupMainBottomLeftMenuMicSwitchBtClick()
  GetInst("MiniUIManager"):CloseUI("TeamVocieNewbieGuideAutoGen")
  NewbieGuideManagerExt:SetGuideTeamVoiceFinish()
end

function TeamVocieNewbieGuideCtrl:Reset()
  self.super:Reset()
end

function TeamVocieNewbieGuideCtrl:Remove()
  self.super:Reset()
end

function TeamVocieNewbieGuideCtrl:FGUIHandleEvent(eventName)
end

function TeamVocieNewbieGuideCtrl:Refresh()
end
