local VisualCodeCanvasListView = Class("VisualCodeCanvasListView", ClassList.UIBaseView)

function VisualCodeCanvasListView:Create(param)
  return ClassList.VisualCodeCanvasListView.new(param)
end

function VisualCodeCanvasListView:Init(param)
  self.super:Init(param)
end

function VisualCodeCanvasListView:InitView()
  self.widgets.canvasList:setVirtual()
  self.widgets.codeNum = self.root:getChild("codeNum")
  self.widgets.actorName = self.root:getChild("actorName")
  self.widgets.actorHead = self.root:getChildByPath("actorHead")
  if ClientCurGame:isInGame() then
    self.root:SetFrameStrata(FS_BACKGROUND)
    self.root:SetFrameLevel(5)
  end
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
end

function VisualCodeCanvasListView:SetShowName(name)
  self.widgets.actorName:setText(name)
end

function VisualCodeCanvasListView:RefreshListView(num)
  self.widgets.canvasList:setNumItems(num)
end

function VisualCodeCanvasListView:CanvasListItemRenderer(cellData, idx, obj, isChoose, isVisible, isAuthor)
  obj = tolua.cast(obj, "miniui.GComponent")
  local size = obj:getSize()
  if cellData == nil then
    local item = UIPackage:createObject("ugc_visualcode", "addCanvas")
    obj:addChild(item)
    item:setName("addIcon")
    local size1 = item:getSize()
    item:setPosition(size.width / 2 - size1.width / 2, size.height / 2 - size1.height / 2)
  else
    local item = obj:getChild("addIcon")
    if item then
      item:removeFromParent()
    end
  end
  local item = obj:getChild("selectIcon")
  if isChoose then
    if not item then
      item = UIPackage:createObject("ugc_visualcode", "roundedChecked")
      obj:addChild(item)
      item:setName("selectIcon")
      item:setSize(size.width, size.height)
    end
  elseif item then
    item:removeFromParent()
  end
  local nameNode = obj:getChild("name")
  nameNode:setText(cellData and cellData.name or "")
  local sizeText = nameNode:getSize()
  nameNode:setPosition(size.width / 2 - sizeText.width / 2, size.height / 2 - sizeText.height / 2)
  obj:getChild("disableFlg"):setVisible(cellData and not cellData.activate)
  obj:getChildByPath("disableFlg.n2"):setText(GetS(300199))
  local visibleNode = obj:getChild("visibleFlg")
  local text = visibleNode:getChild("text")
  visibleNode:setVisible(cellData and not isVisible)
  if isAuthor then
    text:setText(GetS(300349))
  else
    text:setText(GetS(300350))
  end
  local pos = obj:getChild("disableFlg"):getPosition()
  if not cellData or cellData.activate then
    visibleNode:setPosition(pos.x, pos.y)
  else
    visibleNode:setPosition(110, pos.y)
  end
end
