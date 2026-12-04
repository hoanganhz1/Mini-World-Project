local UiAction = ClassEx("UiAction", ClassList.TestCaseBase)

function UiAction:setText()
  local ret = GameVM.Trigger.UI:setText(self.playerid, self.id, self.id .. "_3", "\228\189\160\229\165\189")
  if ret == ErrorCode.OK then
    self:Log("setTextState: true")
  else
    self:Log("setTextState: false")
    self:SetIsSuccessEx(false)
  end
end

function UiAction:setTexture()
  local id = GameVM.Trigger.UI:getRoleIcon(self.playerid)
  if id then
    self:Log("getRoleIconState: true")
  else
    self:Log("getRoleIconState: false")
    self:SetIsSuccessEx(false)
  end
  local ret = GameVM.Trigger.UI:setTexture(self.playerid, self.id, self.id .. "_1", id)
  if ret == ErrorCode.OK then
    self:Log("setTextureState: true")
  else
    self:Log("setTextureState: false")
    self:SetIsSuccessEx(false)
  end
end

function UiAction:setSize()
  local ret = GameVM.Trigger.UI:setSize(self.playerid, self.id, self.id .. "_1", 100, 400)
  if ret == ErrorCode.OK then
    self:Log("setSizeState: true")
  else
    self:Log("setSizeState: false")
    self:SetIsSuccessEx(false)
  end
end

function UiAction:setFontSize()
  local ret = GameVM.Trigger.UI:setFontSize(self.playerid, self.id, self.id .. "_3", 30)
  if ret == ErrorCode.OK then
    self:Log("setFontSizeState: true")
  else
    self:Log("setFontSizeState: false")
    self:SetIsSuccessEx(false)
  end
end

function UiAction:setColor()
  local ret = GameVM.Trigger.UI:setColor(self.playerid, self.id, self.id .. "_3", 607)
  if ret == ErrorCode.OK then
    self:Log("setColorState: true")
  else
    self:Log("setColorState: false")
    self:SetIsSuccessEx(false)
  end
end

function UiAction:showElement()
  local ret = GameVM.Trigger.UI:showElement(self.playerid, self.id, self.id .. "_2")
  if ret == ErrorCode.OK then
    self:Log("showElementState: true")
  else
    self:Log("showElementState: false")
    self:SetIsSuccessEx(false)
  end
end

function UiAction:hideElement()
  local ret = GameVM.Trigger.UI:hideElement(self.playerid, self.id, self.id .. "_2")
  if ret == ErrorCode.OK then
    self:Log("hideElementState: true")
  else
    self:Log("hideElementState: false")
    self:SetIsSuccessEx(false)
  end
end

function UiAction:rotateElement()
  local ret = GameVM.Trigger.UI:rotateElement(self.playerid, self.id, self.id .. "_4", 90)
  if ret == ErrorCode.OK then
    self:Log("rotateElementState: true")
  else
    self:Log("rotateElementState: false")
    self:SetIsSuccessEx(false)
  end
end

function UiAction:setAlpha()
  local ret = GameVM.Trigger.UI:setAlpha(self.playerid, self.id, self.id .. "_4", 50)
  if ret == ErrorCode.OK then
    self:Log("setAlphaState: true")
  else
    self:Log("setAlphaState: false")
    self:SetIsSuccessEx(false)
  end
end

function UiAction:setState()
  local ret = GameVM.Trigger.UI:setState(self.playerid, self.id, self.id .. "-\229\159\186\231\161\128\233\161\181\233\157\1621")
  if ret == ErrorCode.OK then
    self:Log("setStateState: true")
  else
    self:Log("setStateState: false")
    self:SetIsSuccessEx(false)
  end
end

function UiAction:setPosition()
  local ret = GameVM.Trigger.UI:setPosition(self.playerid, self.id, self.id .. "_4", -120, 50)
  if ret == ErrorCode.OK then
    self:Log("setPositionState: true")
  else
    self:Log("setPositionStdate: false")
    self:SetIsSuccessEx(false)
  end
end

function UiAction:getItemIcon()
  local id = GameVM.Trigger.UI:getItemIcon(100)
  if id == GameVM.Customui.iconCfg.item * GameVM.Customui.iconBase + 100 then
    self:Log("getItemIconState: true")
  else
    self:Log("getItemIconStdate: false")
    self:SetIsSuccessEx(false)
  end
end

function UiAction:getMonsterObjIcon()
  local pos = GameVM.Trigger.Player:getPosition(self.playerid)
  local ret, objs = GameVM.World:spawnCreature(pos.x, pos.y, pos.z, 3400, 1, false)
  local id = GameVM.Trigger.UI:getMonsterObjIcon(objs[1])
  if id == GameVM.Customui.iconCfg.actor * GameVM.Customui.iconBase + 3400 then
    self:Log("getMonsterobjIconState: true")
  else
    self:Log("getMonsterobjIconStdate: false")
    self:SetIsSuccessEx(false)
  end
end

function UiAction:getMonsterIcon()
  local id = GameVM.Trigger.UI:getMonsterIcon(3402)
  if id == GameVM.Customui.iconCfg.actor * GameVM.Customui.iconBase + 3402 then
    self:Log("getMonsterIconState: true")
  else
    self:Log("getMonsterIconStdate: false")
    self:SetIsSuccessEx(false)
  end
end

function UiAction:getStatusIcon()
  local id = GameVM.Trigger.UI:getStatusIcon(1001)
  if id == GameVM.Customui.iconCfg.status * GameVM.Customui.iconBase + 1001 then
    self:Log("getStatusIconState: true")
  else
    self:Log("getStatusIconStdate: false")
    self:SetIsSuccessEx(false)
  end
end

function UiAction:getBlockIcon()
  local id = GameVM.Trigger.UI:getBlockIcon(1)
  if id == GameVM.Customui.iconCfg.block * GameVM.Customui.iconBase + 1 then
    self:Log("getBlockIconState: true")
  else
    self:Log("getBlockIconStdate: false")
    self:SetIsSuccessEx(false)
  end
end

function UiAction:getShuctIcon()
  local id = GameVM.Trigger.UI:getShuctIcon(self.playerid, 1)
  if id then
    self:Log("getShuctIconState: true")
  else
    self:Log("getShuctIconState: false")
    self:SetIsSuccessEx(false)
  end
end

function UiAction:OnStart()
  GameVM.Backpack:addItem(self.CommTools:GetHostUin(), 445, 3)
  self.playerid = GameVM.Trigger.Player:getHost()
  self.id = ""
  local envid = get_game_env()
  if envid == 0 then
    self.id = "7020341840237560820"
  else
    self.id = "7019170924349585623"
  end
  self:setState()
  self:setText()
  self:setTexture()
  self:setSize()
  self:setFontSize()
  self:setColor()
  self:hideElement()
  self:showElement()
  self:rotateElement()
  self:setAlpha()
  self:setPosition()
  self:getItemIcon()
  self:getMonsterIcon()
  self:getStatusIcon()
  self:getBlockIcon()
  self:getShuctIcon()
  self:getMonsterObjIcon()
end
