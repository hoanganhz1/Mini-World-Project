local UGCSelectorDescTipView = Class("UGCSelectorDescTipView", ClassList.UIBaseView)

function UGCSelectorDescTipView:Create(param)
  return ClassList.UGCSelectorDescTipView.new(param)
end

function UGCSelectorDescTipView:Init(param)
  self.super:Init(param)
end

function UGCSelectorDescTipView:InitView()
  self.widgets.list = self.root:getChildByPath("n0.list")
  self.widgets.closeBtn = self.root:getChildByPath("n0.closeBtn")
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
end

function UGCSelectorDescTipView:ListItemRenderer(data, obj)
  obj = tolua.cast(obj, "miniui.GComponent")
  if obj then
    local tmpBlock = self:CreateTemplateBlock(obj, data.blockTmpCfg)
    local node = tmpBlock:GetUiNode()
    node:setScale(0.8, 0.8)
    node:setX(16)
    local text = obj:getChild("text")
    text:setText(data.showStr)
    if not data.isTrigger then
      text:setY(tmpBlock:GetSize().height)
    end
    obj:setHeight(tmpBlock:GetSize().height + text:getTextSize().height)
  end
end

function UGCSelectorDescTipView:CreateTemplateBlock(parentUINode, cfg)
  local luaNode = GetInst("VisualCodeCreater"):CreateNodeByParam(parentUINode, cfg, true)
  if luaNode then
    luaNode:SetKeyVal(UGCSelectorDef.blockFlgKey.isTemplete, true)
  end
  return luaNode
end
