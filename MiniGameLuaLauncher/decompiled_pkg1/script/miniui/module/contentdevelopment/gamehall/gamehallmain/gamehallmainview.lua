local GameHallMainView = Class("GameHallMainView", ClassList.UIBaseView)

function GameHallMainView:Create(param)
  return ClassList.GameHallMainView.new(param)
end

function GameHallMainView:Init(param)
  self.super:Init(param)
  self.pageInfo = {}
  self.screenEdgeOffset = 0
end

function GameHallMainView:InitView(funcShowData)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.widgets.backcomponent = self.root:getChild("backcomponent")
  self.widgets.last:setVisible(funcShowData.showRecently or false)
  self.screenEdgeOffset = (UIFrameMgr:GetScreenEdge() or 0) - 10
  if self.screenEdgeOffset > 0 then
    self.widgets.tabBg:setWidth(self.widgets.tabBg:getInitSize().width + self.screenEdgeOffset)
  else
    self.screenEdgeOffset = 0
  end
  local multiType = GroupMetaType[GuideMetaGroup.Multiplaylobby]
  local isUnlockRecentFinished = GetInst("MiniUIGuideMgr"):CheckGuideIsFinished(false, multiType.unlockrecent)
  if not isUnlockRecentFinished then
    self:displayNode({isDisplay = false, uiType = "RecentTab"})
  end
  self.funcShowData = funcShowData
end

function GameHallMainView:displayNode(param)
  if not GUIDE_ENABLE then
    return
  end
  local flag = GetInst("GuideStatus"):GetSceneUIStatusFlag()
  if flag == 0 then
    return
  end
  if not param or not param.uiType then
    return
  end
  local targetNode = self.guideTarget[param.uiType]
  if not targetNode then
    return
  end
  local status = GetInst("GuideStatus"):GetSceneUIStatus(param.uiType)
  DebugGuideLog("\232\167\163\233\148\129UI-\232\129\148\230\156\186\229\164\167\229\142\133 uiType=", param.uiType, ",status=", status)
  if 1 == status then
    param.isDisplay = true
  end
  if param.isDisplay then
    if param.uiType == "Recent" then
      targetNode:setVisible(self.funcShowData.showRecently or false)
    else
      targetNode:setVisible(true)
    end
  else
    targetNode:setVisible(false)
  end
end

function GameHallMainView:CreatePage(param)
  if not param.packagename and not param.name then
    return
  end
  local node = UIPackage:createObject(param.packagename, param.name)
  if not node then
    return
  end
  self.widgets.backcomponent:addChild(node)
  node:setSize(self.widgets.backcomponent:getWidth() - self.screenEdgeOffset, self.widgets.backcomponent:getHeight())
  node:addRelation(self.widgets.backcomponent, Size_RelationType)
  node:setVisible(false)
  node:setName(param.classlua)
  local nodecode = ClassList[param.classlua].new(param)
  nodecode:setRoot(node)
  nodecode:onLoad()
  nodecode:init({
    cfg = param.param,
    lastShowingData = param.lastShowingData
  })
  self.pageInfo[param.index] = {}
  self.pageInfo[param.index].obj = node
  self.pageInfo[param.index].code = nodecode
end

function GameHallMainView:closeAllPage()
  for k, v in pairs(self.pageInfo) do
    if k and v then
      v.code:onRemove(true)
      self.pageInfo[k] = nil
    end
  end
end

function GameHallMainView:ShowPage(page, param)
  if page then
    if self.pageInfo[self.currentPage] then
      self.pageInfo[self.currentPage].obj:setVisible(false)
      self.pageInfo[self.currentPage].code:onPause()
    end
    if self.pageInfo[page] then
      self.pageInfo[page].obj:setVisible(true)
      self.pageInfo[page].code:onShow(param)
    end
    self.currentPage = page
  end
end

function GameHallMainView:GetPageCodeCtrl(page)
  if self.pageInfo and self.pageInfo[page] then
    return self.pageInfo[page].code.ctrl
  end
  return nil
end

function GameHallMainView:SetFrameLevel(value)
  if "number" == type(value) and not tolua.isnull(self.root) then
    self.root:SetFrameLevel(value)
  end
end

function GameHallMainView:getGuideTargetNode(guideId)
  if guideId == EGuideId.Multi_Focus_Recent_V2 then
    return self.guideTarget.Recent
  elseif guideId == EGuideId.Multi_Unlock_Recent_V2 then
    return self.guideTarget.Recent
  end
  return nil
end
