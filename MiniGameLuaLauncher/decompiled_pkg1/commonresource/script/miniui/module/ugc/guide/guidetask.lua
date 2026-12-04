local GuideTask = ClassEx("GuideTask")

function GuideTask:Init(taskLineName)
  self.listenEventList = {}
  self.scheduler = ClassList.Scheduler.new()
  self.isOpenMask = false
  self.isOpenDialog = false
  self.isCreateGraphics = false
  self.taskLineName = taskLineName
  self.name = ""
  self.data = {}
  self:InitCfgInterfaces()
end

function GuideTask:InitCfgInterfaces()
  self.cfgInterfaces = {
    SetData = function(key, value)
      self:SetData(key, value)
    end,
    GetData = function(key)
      return self:GetData(key)
    end,
    DoTaskInTime = function(fn, time)
      self:DoTaskInTime(fn, time)
    end,
    DoPeriodicTask = function(fn, time, delayTime, num)
      self:DoPeriodicTask(fn, time, delayTime, num)
    end,
    StartTask = function(name, index)
      self:StartTask(name, index)
    end,
    IsExistPackItem = function(itemId, num)
      return self:IsExistPackItem(itemId, num)
    end
  }
end

function GuideTask:Start(cfg)
  self.cfg = cfg
  if cfg.mask then
    self:ShowMask(cfg.mask)
  end
  if cfg.tips then
    self:ShowDialog(cfg.tips)
  end
  if type(cfg.listenEventList) == "table" then
    for i = 1, #cfg.listenEventList do
      self.listenEventList[cfg.listenEventList[i]] = true
    end
  end
  if cfg.goToTarget then
    self:GoToTarget(cfg.goToTarget)
  end
  if cfg.OnStart then
    cfg.OnStart(self.cfgInterfaces)
  end
  if cfg.block then
    self:BlockTask(cfg.block)
  end
end

function GuideTask:BlockTask(cfg)
  self.blockCfg = cfg
  self:CheckBlockTask()
end

function GuideTask:CheckBlockTask()
  if self.blockCfg then
    local isComplete = true
    local pos = self.blockCfg.pos
    if pos then
      for n = 1, #pos do
        local blockid = CurWorld:getBlockID(pos[n].x, pos[n].y, pos[n].z)
        if blockid ~= self.blockCfg.id then
          isComplete = false
          break
        end
      end
    end
    if isComplete then
      self:OnTrigger(GuideCfg.Event.BlockComplete)
    end
  end
end

function GuideTask:GoToTarget(cfg)
  if cfg.pos.x == nil or cfg.pos.y == nil or cfg.pos.z == nil then
    return
  end
  self.uin = CurMainPlayer:getUin()
  local dir = {
    x = 0,
    y = 1,
    z = 0
  }
  local info = self:MakeGraphicsArrowToPos(cfg.pos.x, cfg.pos.y, cfg.pos.z, 1, 16711680, 1)
  self:CreateGraphicsArrowByActorToPos(self.uin, info, dir, 0)
  self.isCreateGraphics = true
  self.targetPos = cfg.pos
  self.dis = cfg.dis or 100
  self.dis = self.dis * self.dis
end

function GuideTask:MakeGraphicsArrowToPos(x, y, z, size, color, id)
  if not color then
    return nil
  end
  if type(color) == "string" then
    color = tonumber(color, 16)
  end
  color = color or 16777215
  size = size or 1
  local data = {
    pos = {
      x = x,
      y = y,
      z = z
    },
    size = size,
    color = color,
    id = id,
    Type = GRAPHICS.GRAPHICS_ARROW_POS
  }
  return data
end

function GuideTask:CreateGraphicsArrowByActorToPos(objid, info, dir, offset)
  local x = info.pos.x or 0
  local y = info.pos.y or 0
  local z = info.pos.z or 0
  local size = info.size or 1
  size = math.max(0, math.floor(size * 100))
  local color = info.color or 16777215
  local id = info.id or 1
  local dx = dir.x * offset
  local dy = dir.y * offset
  local dz = dir.z * offset
  if GraphicsManager and GraphicsManager.createGraphicsArrow then
    GraphicsManager:createGraphicsArrow(0, objid, 0, x, y, z, size, color, id, dx, dy, dz)
  elseif CurWorld and CurWorld.createGraphicsArrow then
    CurWorld:createGraphicsArrow(0, objid, 0, x, y, z, size, color, id, dx, dy, dz)
  end
end

function GuideTask:RemoveGraphicsByObjID(objid, itype, graphType)
  if GraphicsManager and GraphicsManager.removeGraphicsByObjID then
    GraphicsManager:removeGraphicsByObjID(objid, itype, graphType)
  elseif CurWorld and CurWorld.removeGraphicsByObjID then
    CurWorld:removeGraphicsByObjID(objid, itype, graphType)
  end
end

function GuideTask:OnUpdate(dt)
  if self.cfg.OnUpdate and self.cfg.OnUpdate(self.cfgInterfaces, dt) then
    self:OnTrigger(GuideCfg.Event.OnUpdate)
  end
  self.scheduler:OnUpdate(dt)
  if self.targetPos then
    local pos = CurMainPlayer:getPosition()
    local dis = (pos.x - self.targetPos.x) * (pos.x - self.targetPos.x) + (pos.y - self.targetPos.y) * (pos.y - self.targetPos.y) + (pos.z - self.targetPos.z) * (pos.z - self.targetPos.z)
    if dis <= self.dis then
      self.targetPos = nil
      self:OnTrigger(GuideCfg.Event.GoToPoint)
    end
  end
end

function GuideTask:OnTrigger(...)
  if self.cfg.OnTrigger then
    if self.cfg.OnTrigger(self.cfgInterfaces, ...) then
      self:OnFinish()
    end
  else
    self:OnFinish()
  end
end

function GuideTask:OnFinish()
  if self.cfg.OnFinish then
    self.cfg.OnFinish(self.cfgInterfaces)
  end
  self:NextTask()
end

function GuideTask:ShowMask(cfg)
  GetInst("MiniUIManager"):OpenUI("Mask", "miniui/miniworld/ugc_guide", "MaskAutoGen")
  self.maskCtrl = GetInst("MiniUIManager"):GetCtrl("Mask")
  if self.maskCtrl then
    self.maskCtrl:SetMaskCfg(cfg)
  end
  self.isOpenMask = true
end

function GuideTask:CloseMask()
  if self.isOpenMask then
    GetInst("MiniUIManager"):CloseUI("MaskAutoGen")
    self.maskCtrl = nil
    self.isOpenMask = false
  end
end

function GuideTask:ShowDialog(cfg)
  GetInst("MiniUIManager"):OpenUI("TipsDialog", "miniui/miniworld/ugc_guide", "TipsDialogAutoGen")
  self.tipsDialogCtrl = GetInst("MiniUIManager"):GetCtrl("TipsDialog")
  if self.tipsDialogCtrl then
    local interface = {
      NextTask = function()
        self:NextTask()
      end,
      DoTaskInTime = function(fn, time)
        self:DoTaskInTime(fn, time)
      end,
      PushEvent = function(event, ...)
        self:PushEvent(event, ...)
      end
    }
    self.tipsDialogCtrl:SetInterfaces(interface)
    self.tipsDialogCtrl:SetCfg(cfg)
  end
  self.isOpenDialog = true
end

function GuideTask:CloseDialog()
  if self.isOpenDialog then
    GetInst("MiniUIManager"):CloseUI("TipsDialogAutoGen")
    self.tipsDialogCtrl = nil
    self.isOpenDialog = false
  end
end

function GuideTask:NextTask()
  self.interfaces.NextTask()
end

function GuideTask:SetInterfaces(interfaces)
  self.interfaces = interfaces
end

function GuideTask:SetName(name)
  self.name = name
  self.scheduler:SetTag(name)
end

function GuideTask:Destroy()
  self:CloseDialog()
  self:CloseMask()
  if self.isCreateGraphics then
    self.isCreateGraphics = false
    self:RemoveGraphicsByObjID(self.uin, 1, GRAPHICS.GRAPHICS_ARROW_POS)
  end
end

function GuideTask:PushEvent(event, ...)
  if event == GuideCfg.Event.ResetScreenSize then
    if self.isOpenMask then
      self:DoTaskInTime(function()
        local maskCtrl = GetInst("MiniUIManager"):GetCtrl("Mask")
        if maskCtrl then
          maskCtrl:ResetScreenSize()
        end
      end, 0.5)
    end
    return
  end
  if event == GuideCfg.Event.BlockAdd or event == GuideCfg.Event.BlockRemove then
    self:CheckBlockTask()
  end
  if self.listenEventList[event] then
    self:OnTrigger(event, ...)
  end
end

function GuideTask:DoTaskInTime(fn, time)
  self.scheduler:DoTaskInTime(fn, time)
end

function GuideTask:DoPeriodicTask(fn, time, delayTime, num)
  self.scheduler:DoPeriodicTask(fn, time, delayTime, num)
end

function GuideTask:LimitPlaceBlock(blockId)
end

function GuideTask:CancelLimitPlaceBlock(blockId)
end

function GuideTask:LimitRunRange(posBegin, posEnd)
end

function GuideTask:CancelLimitRunRange()
end

function GuideTask:DrawBlock(x, y, z)
end

function GuideTask:ClearDrawBlock(x, y, z)
end

function GuideTask:StartTask(name, index)
  GetInst("GuideMgr"):StartTask(name, index)
end

function GuideTask:IsExistPackItem(itemId, num)
  if itemId == nil then
    return false
  end
  num = num or 0
  local backpack = self:GetBackPack()
  if backpack and num < backpack:numberOfItemInShortcut(itemId) then
    return true
  else
    return false
  end
end

function GuideTask:GetBackPack()
  if CurMainPlayer then
    return CurMainPlayer:getBackPack()
  end
end
