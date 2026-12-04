local VisualCodeBlockFunction = ClassEx("VisualCodeBlockFunction", ClassList.VisualCodeBlock)

function VisualCodeBlockFunction:Init()
end

function VisualCodeBlockFunction:OnInit()
end

function VisualCodeBlockFunction:InitBg(cfg)
  self.bg = self.uiNode:getChild("bg")
  self.iconText = self.uiNode:getChild("iconText")
  self.tips = self.uiNode:getChild("tips")
  self.contentbg = self.uiNode:getChild("contentbg")
  self.left = self.uiNode:getChild("left")
  self.iconBg = self.uiNode:getChild("iconBg")
  self:SetBgColor(self.color)
  self.tips:setText(GetS(4547))
  local size = self.tips:getSize()
  self.tipsWidth = size.width
end

function VisualCodeBlockFunction:GetBegin()
  return 88 + self.tipsWidth, 0
end

function VisualCodeBlockFunction:GetMinSize()
  return 128 + self.tipsWidth, 60
end

function VisualCodeBlockFunction:RefreshLine(paramNodeList, beginX, beginHeight, minWidth, minHeight, endInv)
  local width, height = self:SetLineParam(paramNodeList, beginX, beginHeight, minHeight)
  local mid = (beginHeight + height) / 2
  self.tips:setPosition(64, mid)
  self.contentbg:setSize(width + 32 - beginX, 48)
  self.contentbg:setPosition(64 + self.tipsWidth + 8, mid)
  width = width + 40
  if minWidth > width then
    width = minWidth
  end
  return width, height
end

function VisualCodeBlockFunction:SetSwitch(bSwitch, bSwitchUI, isFromTrigger)
  self.cfg.switch = bSwitch
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  MainWorkspace:SetBlockSwitch(self.cfg.id, bSwitch)
  if bSwitchUI == nil then
    bSwitchUI = bSwitch
  end
  local actionids = MainWorkspace:GetFuncCallRefers(self.cfg.id) or {}
  for _, actCfg in pairs(actionids) do
    local actId = actCfg.id
    local block = GetInst("VisualCodeCreater"):GetLuaNode(actId)
    block:SetSWitchByDef(bSwitch)
  end
  self:SetSwitchUI(bSwitchUI)
end
