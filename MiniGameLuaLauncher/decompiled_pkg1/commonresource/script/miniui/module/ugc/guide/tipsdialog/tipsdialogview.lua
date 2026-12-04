local TipsDialogView = Class("TipsDialogView", ClassList.UIBaseView)
local animPos = {x = 100, y = 50}
local scale = 1
local anim = {id = 4, actionId = 100100}

function TipsDialogView:Create(param)
  return ClassList.TipsDialogView.new(param)
end

function TipsDialogView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(32761)
  self.elf = self.root:getChild("elf")
  self.des = self.root:getChild("des")
  self.btnLeft = self.root:getChild("btn_left")
  self.btnRight = self.root:getChild("btn_right")
  self.bg = self.root:getChild("bg")
  self.elf:setDraggable(true)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.elf, UIEventType_DragEnd, function(obj, context)
    local pos = self.elf:getPosition()
    animPos.x = pos.x
    animPos.y = pos.y
  end)
end

function TipsDialogView:SetCfg(cfg)
  self.textIndex = 0
  self.cfg = cfg
  if cfg.anim then
    anim.id = cfg.anim.id or anim.id
    anim.actionId = cfg.anim.actionId or anim.actionId
  end
  local actorBody = UIActorBodyManager:getPlayerBody(anim.id or 4, 0, 0, false, true, "")
  if not actorBody then
    return
  end
  local modelView = self.elf:getOrInitModelView()
  if not modelView then
    return
  end
  modelView:attachActorBody(actorBody)
  actorBody:playAnimBySeqId(anim.actionId or 100100)
  local pos = cfg.pos or animPos
  if cfg.scale then
    scale = cfg.scale
  end
  self.elf:setScale(scale, scale)
  if pos then
    self.elf:setPosition(pos.x or 100, pos.y or 50)
  end
  if cfg.text == nil or #cfg.text == 0 then
    self:SetDialogVisible(false)
  else
    self:SetDialogVisible(true)
    if cfg.btnLeftText then
      self.btnLeft:setTitle(cfg.btnLeftText)
    end
    if cfg.btnRightText then
      self.btnRight:setTitle(cfg.btnRightText)
    end
    if cfg.dialogType == GuideCfg.DialogType.B then
      self:SetText(self.cfg.text[1])
    else
      self.btnLeft:setVisible(false)
      self.btnRight:setTitle(GetS(430))
    end
  end
end

function TipsDialogView:SetDialogVisible(isVisible)
  self.des:setVisible(isVisible)
  self.btnLeft:setVisible(isVisible)
  self.btnRight:setVisible(isVisible)
  self.bg:setVisible(isVisible)
end

function TipsDialogView:SetDialogAVisible(isVisible)
  self.des:setVisible(isVisible)
  self.btnRight:setVisible(isVisible)
  self.bg:setVisible(isVisible)
end

function TipsDialogView:SetText(text)
  if type(text) == "number" then
    text = GetS(text)
  end
  text = GenerateUBBStr(text)
  self.des:setText(text)
end

function TipsDialogView:SetNextText()
  if self.cfg.text and self.cfg.text[self.textIndex + 1] then
    self.textIndex = self.textIndex + 1
    self:SetText(self.cfg.text[self.textIndex])
    return true
  end
  return false
end
