local ManualEmitterMainCtrl = Class("ManualEmitterMainCtrl", ClassList.UIBaseCtrl)

function ManualEmitterMainCtrl:Create(param)
  return ClassList.ManualEmitterMainCtrl.new(param)
end

function ManualEmitterMainCtrl:Init(param)
  self.super:Init(param)
end

function ManualEmitterMainCtrl:Start()
  self.super:Start()
  self.rootNode = self.view.root
  if not self.rootNode then
    return
  end
  local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  local width = scence:getWidth()
  self.rootNode:setWidth(width)
  self.rootNode:addRelation(scence, Size_RelationType)
  self.rootNode:addRelation(scence, Left_Left_RelationType)
  self.rootNode:addRelation(scence, Top_Top_RelationType)
  self.rootNode:SetFrameStrata(FS_LOW)
  self.rootNode:SetFrameLevel(1000)
  self.itemBtn = self.rootNode:getChild("item")
  if self.itemBtn then
    self.itemBtnIcon = self.itemBtn:getChild("img")
    self.itemBtnNum = self.itemBtn:getChild("num")
    self.mask = self.itemBtn:getChild("mask")
    self.durTime = self.itemBtn:getChild("durTime")
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(self.itemBtn, UIEventType_Click, function()
    if CurMainPlayer then
      local x, y, z = CurMainPlayer:getPosition(0, 0, 0)
      x, y, z = CoordDivBlock(x, y, z)
      local wcoord = WCoord:new_local()
      wcoord.x = x
      wcoord.y = y
      wcoord.z = z
      
      local function hideCallback()
        local ctrl = GetInst("MiniUIManager"):GetCtrl("ManualEmitterMain")
        if ctrl then
          ctrl:_UpdateItemIcon()
        end
      end
      
      local ge = {}
      ge.body = {}
      ge.body.opencontainer = {baseindex = MANUAL_EMITTER_START_INDEX, blockid = 200002}
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/c_ingame",
        "miniui/miniworld/common_comp",
        "miniui/miniworld/adventure",
        "miniui/miniworld/ArchiveInfoDetail"
      })
      GetInst("MiniUIManager"):OpenUI("storageBoxFrame", "miniui/miniworld/adventure", "storageBoxFrameAutoGen", {
        ge,
        hideCallback = hideCallback,
        agentClose = true
      })
    end
  end)
  self.evKeyBackPackChange = SubscribeGameEvent(nil, GameEventType.BackPackChange, function(context)
    local ctrl = GetInst("MiniUIManager"):GetCtrl("ManualEmitterMain")
    if ctrl then
      ctrl:UpdateItemIcon(1, 1, 1)
    end
  end)
  self.curIndex = 0
end

function ManualEmitterMainCtrl:Refresh()
  self.super:Refresh()
  self:UpdateItemIcon(3)
end

function ManualEmitterMainCtrl:Reset()
  self.super:Reset()
  if not CurMainPlayer:getUsingEmitter() then
    CurMainPlayer:closeContainer()
  end
  if self.evKeyBackPackChange then
    UnsubscribeGameEvent(nil, GameEventType.BackPackChange, self.evKeyBackPackChange)
    self.evKeyBackPackChange = nil
  end
end

function ManualEmitterMainCtrl:FGUIHandleEvent(eventName)
end

function ManualEmitterMainCtrl:UpdateItemIcon(type, time, totalTime)
  if type == 1 then
    self:_UpdateItemIcon()
  elseif type == 2 then
    self:ShootUpdate(time, totalTime)
  elseif type == 3 then
    self:_UpdateItemIcon()
    self:ShootUpdate(time, totalTime)
  end
end

function ManualEmitterMainCtrl:_UpdateItemIcon()
  if CurMainPlayer and CurMainPlayer:getUsingEmitter() then
    local itemId = 0
    local num = 0
    for i = 1, 6 do
      local grid_index = MANUAL_EMITTER_START_INDEX + i - 1
      itemId = ClientBackpack:getGridItem(grid_index)
      num = ClientBackpack:getGridNum(grid_index)
      if 0 < num and 0 < itemId then
        break
      end
    end
    if 0 < num and 0 < itemId then
      self.itemBtnIcon:setVisible(true)
      self.itemBtnNum:setVisible(true)
      MiniuiSetItemIcon(itemId, self.itemBtnIcon, "")
      self.itemBtnNum:setText("" .. num)
    else
      self.itemBtnIcon:setVisible(false)
      self.itemBtnNum:setVisible(false)
    end
  end
end

function ManualEmitterMainCtrl:ShootUpdate(time, totalTime)
  if not (time and totalTime) or totalTime <= 0 or time <= 0 then
    self.mask:setVisible(false)
    self.durTime:setVisible(false)
    return
  end
  local percent = time / totalTime
  if percent < 0.01 then
    self.mask:setVisible(false)
    self.durTime:setVisible(false)
    return
  end
  self.mask:setVisible(true)
  self.durTime:setVisible(true)
  self.durTime:setText(string.format("%.1f", time / 1000))
  local height = self.itemBtn:getHeight()
  if 1 < percent then
    percent = 1
  end
  self.mask:setHeight(height * percent)
end
