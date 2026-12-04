local DevelopStoreMainView = Class("DevelopStoreMainView", ClassList.UIBaseView)

function DevelopStoreMainView:Create(param)
  return ClassList.DevelopStoreMainView.new(param)
end

function DevelopStoreMainView:Init(param)
  self.super:Init(param)
  self.pageInfo = {}
  self.screenEdgeOffset = 0
end

function DevelopStoreMainView:InitView()
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function DevelopStoreMainView:CreatePage(param)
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
  nodecode:init(param.param)
  self.pageInfo[param.index] = {}
  self.pageInfo[param.index].obj = node
  self.pageInfo[param.index].code = nodecode
end

function DevelopStoreMainView:LeftButtonRenderer(obj, Name)
  local name = obj:getChild("name")
  name:setText(Name)
end

function DevelopStoreMainView:closeAllPage()
  for k, v in pairs(self.pageInfo) do
    if k and v then
      v.code:onRemove(true)
      v.obj:removeFromParent()
      self.pageInfo[k] = nil
    end
  end
end

function DevelopStoreMainView:ShowPage(page, param)
  if page then
    if self.pageInfo[self.currentPage] then
      self.pageInfo[self.currentPage].obj:setVisible(false)
    end
    if self.pageInfo[page] then
      self.pageInfo[page].obj:setVisible(true)
      self.pageInfo[page].code:onShow(param)
    end
    self.currentPage = page
  end
end

function DevelopStoreMainView:GetPageCodeCtrl(page)
  if self.pageInfo and self.pageInfo[page] then
    return self.pageInfo[page].code.ctrl
  end
  return nil
end
