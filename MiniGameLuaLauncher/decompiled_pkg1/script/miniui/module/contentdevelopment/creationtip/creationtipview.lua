local CreationTipView = Class("CreationTipView", ClassList.UIBaseView)

function CreationTipView:Create(param)
  return ClassList.CreationTipView.new(param)
end

function CreationTipView:Init(param)
  self.super:Init(param)
  self.root:SetFrameLevel(2003)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function CreationTipView:InitView()
end

function CreationTipView:RfreshView(worldInfo)
  self.widgets.loaderTexture:setURL("ui/snap_empty.png")
  self.widgets.mapName:setText("")
  if worldInfo then
    local imgPath = string.format("data/w%s/thumb.png_", worldInfo.worldid)
    if gFunc_isStdioFileExist(imgPath) then
      self.widgets.loaderTexture:setURL(imgPath)
    end
    self.widgets.mapName:setText(worldInfo.worldname)
  end
  self.widgets.text:setText(GetS(26122))
  self:SetNever(false)
end

function CreationTipView:SetNever(value)
  if value then
    self.controllers.neverAgain:setSelectedIndex(1)
  else
    self.controllers.neverAgain:setSelectedIndex(0)
  end
end

function CreationTipView:GetNever()
  return self.controllers.neverAgain:getSelectedIndex() == 1
end
