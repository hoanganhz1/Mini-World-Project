local collectFromCtrl = Class("collectFromCtrl", ClassList.UIBaseCtrl)

function collectFromCtrl:Create(param)
  return ClassList.collectFromCtrl.new(param)
end

function collectFromCtrl:Init(param)
  self.super:Init(param)
  self.clickTime = 1
  self.closeTime = 10
  self.isClick = false
end

function collectFromCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.view:SetValue(self.model:GetMapInfo(), self.model:GetMapName(), self.model:GetIsLocal(), self.model:GetIsPc())
  self.updateCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "UPDATE_COLLECT", function(context)
    local paramData = context:GetParamData()
    self.view:UpdateCollectBtnState(paramData.isCollect, paramData.count)
    if paramData.isCollect then
      threadpool:work(function()
        GetInst("UserTaskInterface"):UserTaskEventReport("MapCollect", 1)
      end)
    end
  end)
  if not self.schedulerKey then
    self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
      self:TimeUpdate()
    end, 1, 20, nil, false)
  end
  if self.model:GetIsPc() and not self.model:GetIsLocal() then
    self.keyKeysDown = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.root:getRoot(), UIEventType_KeyDown, function(obj, context)
      if self.view then
        self:KeyDown(obj, context)
      end
    end)
    self.keyKeysUp = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.root:getRoot(), UIEventType_KeyUp, function(obj, context)
      if self.view then
        self:KeyUp(obj, context)
      end
    end)
  end
  self:Report("-", "view")
end

function collectFromCtrl:Refresh()
  self.super:Refresh()
  if ClientCurGame and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(false)
  end
end

function collectFromCtrl:Reset()
  self.super:Reset()
end

function collectFromCtrl:Remove()
  self.super:Reset()
  if self.updateCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "UPDATE_COLLECT", self.updateCall)
  end
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
  if self.keyKeysDown then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.root:getRoot(), self.keyKeysDown)
  end
  if self.keyKeysUp then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.root:getRoot(), self.keyKeysUp)
  end
end

function collectFromCtrl:FGUIHandleEvent(eventName)
end

function collectFromCtrl:CloseClick(obj, context)
  if obj then
    self:Report("Close", "click")
  end
  GetInst("MiniUIManager"):CloseUI("collectFromAutoGen")
end

function collectFromCtrl:CollectClick(obj, context)
  local CurArchiveMap = self.model:GetMapInfo()
  local cid = CurArchiveMap and CurArchiveMap.owid and tostring(CurArchiveMap.owid) or 0
  if not CurArchiveMap or IsMapCollected(CurArchiveMap.owid) then
  else
    self:Report("Favorite", "click")
    ReqAddCollectMap(CurArchiveMap)
  end
  self.isClick = true
end

function collectFromCtrl:TimeUpdate()
  local isClose = false
  if self.isClick then
    self.clickTime = self.clickTime - 1
    if self.clickTime == -1 then
      isClose = true
    end
  else
    self.closeTime = self.closeTime - 1
    if self.closeTime == -1 then
      isClose = true
    end
  end
  if isClose then
    self:CloseClick()
  end
end

function collectFromCtrl:KeyUp(obj, context)
  self:DealKey(false, obj, context)
end

function collectFromCtrl:KeyDown(obj, context)
  self:DealKey(true, obj, context)
end

function collectFromCtrl:DealKey(isDown, obj, context)
  if not self.model:GetIsPc() then
    return
  end
  if context:getType() ~= UIEventType_KeyDown and context:getType() ~= UIEventType_KeyUp then
    return
  end
  local keyCode = context:getDataValue()
  if keyCode == 89 then
    context:preventDefault()
    self.view:KeyTouch(self.view.widgets.collect, isDown)
    if isDown then
      self:CollectClick(obj, context)
    end
  end
end

function collectFromCtrl:Report(view, action)
  local cid = self.model:GetMapInfo().owid
  local para1 = 2
  if self.model:GetIsLocal() then
    para1 = 1
  end
  local para2 = self.model:GetMapInfo().author_uin
  GetInst("TriggerMapInteractiveInterFace"):Report("MINI_INMAP_FAVORITE", view, action, cid, para1, para2)
end
