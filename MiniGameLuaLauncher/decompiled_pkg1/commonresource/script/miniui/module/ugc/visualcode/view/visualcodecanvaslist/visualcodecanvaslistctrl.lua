local VisualCodeCanvasListCtrl = Class("VisualCodeCanvasListCtrl", ClassList.UIBaseCtrl)

function VisualCodeCanvasListCtrl:Create(param)
  return ClassList.VisualCodeCanvasListCtrl.new(param)
end

function VisualCodeCanvasListCtrl:Init(param)
  self.super:Init(param)
  self.touchBeiginUpdateHandle = nil
  self._msgHandler = GetInst("VisualCodeMsgHandler")
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
end

function VisualCodeCanvasListCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.view:SetShowName(GetInst("VisualCodeUIHelper"):GetActorName())
  self.model:InitActorData()
  self:RegisetEvent()
end

function VisualCodeCanvasListCtrl:Refresh()
  self.super:Refresh()
  self.model:LoadActorWorkSpaces()
  self:RefreshListView()
end

function VisualCodeCanvasListCtrl:Reset()
  self.super:Reset()
end

function VisualCodeCanvasListCtrl:OnRemove()
  self._msgHandler:unregByEventTab(self._EventList)
end

function VisualCodeCanvasListCtrl:FGUIHandleEvent(eventName)
end

function VisualCodeCanvasListCtrl:RegisetEvent()
  self.view.root:setTouchable(true)
  FuiRegEventAutoRecycle(self.view.root, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    this._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_BEGIN)
  end))
end

function VisualCodeCanvasListCtrl:UnRegisterTouchBeginUpdate()
  if self.touchBeiginUpdateHandle then
    GetInst("MiniUIScheduler"):unreg(self.touchBeiginUpdateHandle)
  end
  self.touchBeiginUpdateHandle = nil
end

function VisualCodeCanvasListCtrl:RegisterTouchBeginUpdate(gPos, workSpaceId, workSpaceName, switch, visible, isAuthorUin)
  self:UnRegisterTouchBeginUpdate()
  local dtime = 0
  self.touchBeiginUpdateHandle = GetInst("MiniUIScheduler"):regGloabel(function()
    dtime = dtime + 0.1
    if 0.6 < dtime then
      self:UnRegisterTouchBeginUpdate()
      GetClientInfo():vibrate(20)
      self:OpenMenu(gPos, workSpaceId, workSpaceName, switch, visible, isAuthorUin)
      self.longTouchHold = true
    end
  end, 0.1, -1, 0.1, false)
end

function VisualCodeCanvasListCtrl:OpenMenu(gPos, workSpaceId, workSpaceName, switch, visible, authorUin)
  local param = {}
  param.pos = gPos
  param.switch = switch
  param.name = workSpaceName
  param.workSpaceId = workSpaceId
  param.visible = visible
  param.authorUin = authorUin
  GetInst("VisualCodeInterface"):OpenUI("CanvasMenu", "miniui/miniworld/ugc_visualcode", "CanvasMenuAutoGen", param)
end

function VisualCodeCanvasListCtrl:RefreshListView()
  local num = self.model.data.listNum
  self.view:RefreshListView(num)
  GetInst("VisualCodeUIHelper"):RefreshItemIcon(self.view.widgets.actorHead)
end

function VisualCodeCanvasListCtrl:CanvasListItemRenderer(comp, idx, obj)
  local workSpaceId = self.model.data.ids[idx + 1]
  local tmpWorkSpace
  if workSpaceId ~= 0 then
    tmpWorkSpace = self.model:GetWorkSpaceInfo(workSpaceId)
  end
  local isVisible, isAuthorUin = self:GetWorkSpaceVisible(tmpWorkSpace)
  local isChoose = self.model.data.curWorkSpaceId == workSpaceId
  self.view:CanvasListItemRenderer(tmpWorkSpace, idx, obj, isChoose, isVisible, isAuthorUin)
  FuiRegEventAutoRecycle(obj, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    this.longTouchHold = false
    if not GetClientInfo():isPC() and workSpaceId ~= 0 then
      this.touchBeginPos = context:getInput():getPosition()
      local size = obj:getSize()
      local gPos = obj:localToGlobal({
        x = size.width / 2,
        y = -8
      })
      this:RegisterTouchBeginUpdate(gPos, workSpaceId, tmpWorkSpace.name, tmpWorkSpace.activate, isVisible, isAuthorUin)
    end
  end))
  FuiRegEventAutoRecycle(obj, UIEventType_TouchMove, cc.handler(self, function(this, context)
    if not GetClientInfo():isPC() then
      local newPos = context:getInput():getPosition()
      local deltaY = math.abs(newPos.y - this.touchBeginPos.y)
      local deltaX = math.abs(newPos.x - this.touchBeginPos.x)
      if 30 < deltaY or 30 < deltaX then
        this:UnRegisterTouchBeginUpdate()
      end
    end
  end))
  FuiRegEventAutoRecycle(obj, UIEventType_TouchEnd, cc.handler(self, function(this, context)
    this:UnRegisterTouchBeginUpdate()
    if workSpaceId == 0 then
      this._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_EMPTY)
      this.model:CreateWorkSpaceAndChoose()
      this:BackClick()
    elseif GetInst("VisualCodeInterface"):GetMouseIsRightButton(context) then
      local size = obj:getSize()
      local gPos = obj:localToGlobal({
        x = size.width / 2,
        y = -8
      })
      this:OpenMenu(gPos, workSpaceId, tmpWorkSpace.name, tmpWorkSpace.activate, isVisible, isAuthorUin)
      return
    elseif not this.longTouchHold then
      if not isAuthorUin and not isVisible then
        ShowGameTips(GetS(300351))
        return
      end
      if not isChoose then
        this._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_EMPTY)
        self.model:ChooseActorWorkSpace(workSpaceId)
      end
      this:BackClick()
    end
  end), 101)
end

function VisualCodeCanvasListCtrl:BackClick()
  GetInst("MiniUIManager"):CloseUI("VisualCodeCanvasListAutoGen")
  GetInst("MiniUIManager"):ShowUI("VisualCodeMainViewAutoGen")
  GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.recover_message_frame)
end

function VisualCodeCanvasListCtrl:EventTab()
  local switch = {
    [VisualCodeDef.msg.REFRESH_WORKSPACE] = function()
      self.model:LoadActorWorkSpaces()
      self:RefreshListView()
    end,
    [VisualCodeDef.msg.VISIBLE_WORKSPACE] = function(eventName, param)
      local id = param.workSpaceId
      local visible = param.visible
      self.model.data.curActor:SetWorkspaceVisible(id, not visible)
      self:RefreshListView()
    end
  }
  return switch
end

function VisualCodeCanvasListCtrl:GetWorkSpaceVisible(workSpace)
  local isVisible = true
  local isAuthorUin = true
  if workSpace then
    if workSpace.uin ~= 0 and workSpace.uin ~= AccountManager:getUin() then
      isAuthorUin = false
    end
    if workSpace.visible == nil then
      isVisible = true
    else
      isVisible = workSpace.visible
    end
  end
  return isVisible, isAuthorUin
end
