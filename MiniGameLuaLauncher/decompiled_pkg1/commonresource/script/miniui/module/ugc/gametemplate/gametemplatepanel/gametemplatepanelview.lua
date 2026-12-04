local GameTemplatePanelView = Class("GameTemplatePanelView", ClassList.UIBaseView)

function GameTemplatePanelView:Create(param)
  return ClassList.GameTemplatePanelView.new(param)
end

function GameTemplatePanelView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.root:SetFrameLevel(2251)
end

function GameTemplatePanelView:Start()
  self.widgets.downloadProgress = self.root:getChild("downloadProgress")
end

function GameTemplatePanelView:FirstListItemViewVisible(isFirstItem, itemView)
  if type(isFirstItem) ~= "boolean" then
    isFirstItem = false
  end
  if not itemView then
    return
  end
  if tolua.type(itemView) ~= "miniui.GComponent" then
    return
  end
  local foreground = itemView:getChild("foreground")
  if foreground then
    foreground:setVisible(isFirstItem)
  end
  local addBtn = itemView:getChild("addBtn")
  if addBtn then
    addBtn:setVisible(isFirstItem)
  end
  local thumbnail = itemView:getChild("thumbnail")
  if thumbnail then
    thumbnail:setVisible(not isFirstItem)
  end
end

function GameTemplatePanelView:UpdateListItemTitle(itemView, title)
  if not itemView then
    return
  end
  if tolua.type(itemView) ~= "miniui.GComponent" then
    return
  end
  local titleComponent = itemView:getChild("title")
  if title and titleComponent then
    titleComponent:setText(title)
  end
end

function GameTemplatePanelView:UpdateListItemThumbnail(itemView, url)
  if not itemView then
    return
  end
  if tolua.type(itemView) ~= "miniui.GComponent" then
    return
  end
  local thumbnail = itemView:getChild("thumbnail")
  if thumbnail and url then
    thumbnail:setURL(url)
  end
end

function GameTemplatePanelView:RefreshBottomBtnVisible(isStartGameVisible, isDownloadBtnVisible, isDeleteBtnVisible, isProgressBtnVisible)
  if type(isStartGameVisible) ~= "boolean" then
    isStartGameVisible = false
  end
  if type(isDownloadBtnVisible) ~= "boolean" then
    isDownloadBtnVisible = false
  end
  if type(isDeleteBtnVisible) ~= "boolean" then
    isDeleteBtnVisible = false
  end
  if type(isProgressBtnVisible) ~= "boolean" then
    isProgressBtnVisible = false
  end
  self.widgets.startGameBtn:setVisible(isStartGameVisible)
  self.widgets.downloadBtn:setVisible(isDownloadBtnVisible)
  self.widgets.deleteTemplateBtn:setVisible(isDeleteBtnVisible)
  self.widgets.downloadProgress:setVisible(isProgressBtnVisible)
end

function GameTemplatePanelView:UpdateDownloadPregress(progress)
  self:RefreshBottomBtnVisible(false, false, false, true)
  if type(progress) == "number" and 0 <= progress and progress <= 100 then
    self.widgets.downloadProgress:setValue(progress)
  end
end

function GameTemplatePanelView:SetClickItemCheckBkgVisible(clickItem, visible)
  if not clickItem then
    return
  end
  local checkBkg = clickItem:getChild("checkBkg")
  if not checkBkg then
    return
  end
  if checkBkg.setVisible then
    checkBkg:setVisible(visible)
  end
end
