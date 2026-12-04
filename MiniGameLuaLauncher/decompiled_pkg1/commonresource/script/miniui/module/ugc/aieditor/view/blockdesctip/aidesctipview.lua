local AIDescTipView = Class("AIDescTipView", ClassList.UIBaseView)

function AIDescTipView:Create(param)
  return ClassList.AIDescTipView.new(param)
end

function AIDescTipView:Init(param)
  self.super:Init(param)
end

function AIDescTipView:InitView()
  self.widgets.list = self.root:getChildByPath("n0.list")
  self.widgets.closeBtn = self.root:getChildByPath("n0.closeBtn")
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
  self.root:SetFrameStrata(FrameLevelDef.HIGH.Strata)
  self.root:SetFrameLevel(FrameLevelDef.HIGH.ugcConfirmTip)
end

function AIDescTipView:ListItemRenderer(data, obj)
  obj = tolua.cast(obj, "miniui.GComponent")
  if obj then
    local tmpBlock = self:CreateTemplateBlock(obj, data.blockTmpCfg)
    local node = tmpBlock:GetUiNode()
    node:setScale(0.8, 0.8)
    node:setX(16)
    local text = obj:getChild("text")
    text:setText(data.showStr)
    text:setY(tmpBlock:GetSize().height)
    obj:setHeight(tmpBlock:GetSize().height + text:getTextSize().height)
  end
end

function AIDescTipView:CreateTemplateBlock(parentUINode, uiCfg)
  local data = {
    isCfgNode = true,
    uiCfg = uiCfg,
    touchCopy = true,
    parentNode = parentUINode
  }
  return GetInst("AIEditorFactory"):CreateNode(data)
end
