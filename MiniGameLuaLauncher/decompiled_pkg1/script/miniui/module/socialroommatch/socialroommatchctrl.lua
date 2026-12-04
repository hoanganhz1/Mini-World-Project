local SocialRoomMatchCtrl = Class("SocialRoomMatchCtrl", ClassList.UIBaseCtrl)
local AnimType = {sequence = 1, random = 2}

function SocialRoomMatchCtrl:Create(param)
  return ClassList[self.className].new(param)
end

function SocialRoomMatchCtrl:Init(param)
  self.super.Init(self, param)
  self.allListitem = {}
  self.curSelectMapIdx = 0
  self.allMapQueue = {}
  self.configMapList = {}
  self.mapInfo = {}
  self.animRunWheels = 2
  self.curAnimType = AnimType.random
  self.randomAnimRunTimes = 16
end

function SocialRoomMatchCtrl:Log(...)
  if GetClientInfo():isPC() then
    print("SocialRoomMatchCtrl:", ...)
  else
    MiniLog("SocialRoomMatchCtrl:", ...)
  end
end

function SocialRoomMatchCtrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_close, UIEventType_Click, self.OnBtnCloseClick, self)
  GetInst("MiniUIComponents"):setCallbackWithCaller(self.view.widgets.listview, "GList.itemRenderer", self.RenderMapListItem, self)
end

function SocialRoomMatchCtrl:GetAnimSequence()
  local target = {}
  local num = self:GetAllMapNum()
  local flag = false
  local count = 0
  for i = 1, num do
    if i <= 4 then
      table.insert(target, i)
    elseif math.floor(i / 4) % 2 == 0 and i / 4 % 2 ~= 0 or i / 4 % 2 == 1 then
      table.insert(target, i)
      count = 0
    else
      if num > i - count + 3 then
        table.insert(target, i - count + 3 - count)
      else
        table.insert(target, num - count)
      end
      count = count + 1
    end
  end
  self:Log("target == ", table2json(target))
  self.model:SetAnimSequence(target)
  return target
end

function SocialRoomMatchCtrl:GetRandomAnimSequence(len)
  local num = self:GetAllMapNum()
  len = len or self.randomAnimRunTimes or num
  local result = {}
  local lastRandomNum = -1
  for i = 1, len do
    local target = math.random(num)
    while target == lastRandomNum do
      target = math.random(num)
    end
    lastRandomNum = target
    table.insert(result, target)
  end
  self:Log("GetRandomAnimSequence result == ", table2json(result))
  self.model:SetAnimSequence(result)
  return result
end

function SocialRoomMatchCtrl:RenderMapListItem(comp, idx, cell)
  idx = idx + 1
  local mapData = self.mapInfo[idx]
  local listItem = tolua.cast(cell, "miniui.GComponent")
  local light = listItem:getChild("n3")
  local queue = self.model:GetAnimSequence()
  self:Log("RenderMapListItem idx,queue[idx] = ", idx, queue[idx])
  if self.curAnimType == AnimType.random then
    self.allListitem[idx] = {
      node = light,
      index = idx,
      mapData = mapData,
      parent = listItem
    }
  elseif self.curAnimType == AnimType.sequence then
    self.allListitem[queue[idx]] = {
      node = light,
      index = idx,
      mapData = mapData,
      parent = listItem
    }
  end
  self:Log("testRandomID RenderMapListItem readId,showID,mapID = ", idx, queue[idx], mapData.owid)
  self.view:RenderMapItem(mapData, listItem)
  if idx >= #self.mapInfo then
    self:RandomAnim()
  end
end

function SocialRoomMatchCtrl:OnShow()
  self.allListitem = {}
  local incommingData = self.model:GetIncomingParam()
  self:Log("SocialRoomMatchCtrl:OnShow() incommingData = ", incommingData)
  self.mapInfo = incommingData.maplist or {}
  self.model:SetAllMapInfo(self.mapInfo)
  local selectMapId = incommingData.selectMapId
  self.model:SetCurRandomMapID(selectMapId)
  self:ShowMapListView()
end

function SocialRoomMatchCtrl:ShowMapListView()
  if self.curAnimType == AnimType.random then
    self:GetRandomAnimSequence()
  elseif self.curAnimType == AnimType.sequence then
    self:GetAnimSequence()
  end
  self.view.widgets.listview:setNumItems(#self.mapInfo)
end

function SocialRoomMatchCtrl:Refresh()
end

function SocialRoomMatchCtrl:Reset()
  self.super.Reset(self)
  self:UnRegisterScheduler()
end

function SocialRoomMatchCtrl:UnRegisterScheduler()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
  if self.scheduler_Light then
    GetInst("MiniUIScheduler"):unreg(self.scheduler_Light)
    self.scheduler_Light = nil
  end
  if self.scheduler_anim then
    GetInst("MiniUIScheduler"):unreg(self.scheduler_anim)
    self.scheduler_anim = nil
  end
end

function SocialRoomMatchCtrl:GetAllMapNum()
  self:Log("SocialRoomMatchCtrl:GetAllMapNum num = ", #self.mapInfo)
  return #self.mapInfo
end

function SocialRoomMatchCtrl:RandomAnim()
  if #self.allListitem == 0 then
    return
  end
  local count = 0
  self:UnRegisterScheduler()
  self.schedulerKey = GetInst("MiniUIScheduler"):regPrivate(node, function()
    count = count + 1
    if self.curAnimType == AnimType.random then
      self:StartAnimRandom(count)
    elseif self.curAnimType == AnimType.sequence then
      self:StartAnimSequeue(count)
    end
  end, 0.1, -1, 1, false)
end

function SocialRoomMatchCtrl:StartAnimRandom(count)
  local function hideAllLight()
    for k, v in pairs(self.allListitem) do
      v.node:setVisible(false)
    end
  end
  
  hideAllLight()
  local animSequence = self.model:GetAnimSequence()
  local randomIdx = animSequence[count]
  if self.allListitem[randomIdx] then
    self.allListitem[randomIdx].node:setVisible(true)
    self:Log("GetRandomAnimSequence run index = ", randomIdx)
  end
  if count >= #animSequence then
    hideAllLight()
    local targetMapId = self.model:GetCurRandomMapID()
    for k, v in pairs(self.allListitem) do
      if v.mapData.owid == targetMapId then
        v.node:setVisible(true)
        self:OnAnimFinish(v.index, v.node)
        break
      end
    end
  end
end

function SocialRoomMatchCtrl:StartAnimSequeue(runTimes)
  self.curSelectMapIdx = self.curSelectMapIdx + 1
  if self.curSelectMapIdx > self:GetAllMapNum() then
    self.curSelectMapIdx = 1
  end
  self:Log("allListitem num:", #self.allListitem, self.allListitem)
  for k, v in pairs(self.allListitem) do
    if k == self.curSelectMapIdx then
      self:Log("randomAnim idx = ", k)
      v.node:setVisible(true)
    else
      v.node:setVisible(false)
    end
  end
  if runTimes > self.animRunWheels * self:GetAllMapNum() then
    local targetMapId = self.model:GetCurRandomMapID()
    for k, v in pairs(self.allListitem) do
      self:Log("testRandomID SocialRoomMatchCtrl:StartAnim self.curSelectMapIdx,k,v.owid,targetMapId = ", self.curSelectMapIdx, v.index, v.mapData.owid, targetMapId)
      if self.curSelectMapIdx == k and v.mapData.owid == targetMapId then
        self:OnAnimFinish(v.index, v.node)
        break
      end
    end
  end
end

function SocialRoomMatchCtrl:OnAnimFinish(index, lightNode)
  self:UnRegisterScheduler()
  self:ShowBlinkLight(lightNode, function()
    self:ShowFinishAnim(index)
  end)
end

function SocialRoomMatchCtrl:ShowBlinkLight(node, callback)
  local times = 0
  local count = 5
  local interval = 0.2
  self.scheduler_Light = GetInst("MiniUIScheduler"):regPrivate(node, function()
    node:setVisible(not node:isVisible())
    times = times + 1
    self:Log("ShowBlinkLight times:", times)
    if times == count then
      node:setVisible(true)
      GetInst("MiniUIScheduler"):unreg(self.scheduler_Light)
      self.scheduler_Light = nil
      if callback then
        callback()
      end
    end
  end, interval, count, interval, false)
end

function SocialRoomMatchCtrl:ShowFinishAnim(index)
  self.view:SetSelectController(index)
  local animNode = self.view.widgets.animation
  animNode:setVisible(true)
  animNode:setPlaySettings(0, -1, 1)
  animNode:setPlaying(true)
  self:DelayEnterGame()
end

function SocialRoomMatchCtrl:DelayEnterGame()
  local interval = 1
  local count = 1
  self.scheduler_anim = GetInst("MiniUIScheduler"):regPrivate(node, function()
    GetInst("MiniUIScheduler"):unreg(self.scheduler_anim)
    self.scheduler_anim = nil
    self:StartEnterGame()
  end, interval, count, interval, false)
end

function SocialRoomMatchCtrl:OnRemove()
end

function SocialRoomMatchCtrl:OnBtnCloseClick()
  SocialRoomMatchService:ReqStopMatch()
  GetInst("MiniUIManager"):CloseUI("SocialRoomMatchAutoGen")
end

function SocialRoomMatchCtrl:StartEnterGame()
  SocialRoomMatchService:EnterGame()
end
