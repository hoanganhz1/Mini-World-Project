local RaceSystemMainView = Class("RaceSystemMainView", ClassList.UIBaseView)

function RaceSystemMainView:Create(param)
  return ClassList.RaceSystemMainView.new(param)
end

function RaceSystemMainView:Init(param)
  self.super:Init(param)
  self.pageInfo = {}
  self.currentPage = 0
end

function RaceSystemMainView:InitView()
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(2001)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function RaceSystemMainView:CreatePage(param)
  local node = UIPackage:createObject(param.packagename, param.name)
  if not node then
    return
  end
  self.root:addChild(node)
  node:setPosition(self.widgets.tablist:getWidth(), self.widgets.tablist:getY() - 10)
  node:addRelation(self.root, RightExt_Right_RelationType)
  node:addRelation(self.root, LeftExt_Left_RelationType)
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

function RaceSystemMainView:closeAllPage()
  for k, v in pairs(self.pageInfo) do
    if k and v then
      v.code:onRemove()
      v.obj:removeFromParent()
      self.pageInfo[k] = nil
    end
  end
end

function RaceSystemMainView:ShowPage(page)
  if self.pageInfo[self.currentPage] then
    self.pageInfo[self.currentPage].obj:setVisible(false)
  end
  if self.pageInfo[page] then
    self.pageInfo[page].obj:setVisible(true)
    self.pageInfo[page].code:onShow()
  end
  self.currentPage = page
end

function RaceSystemMainView:GetPageCodeCtrl(page)
  if self.pageInfo[page] then
    return self.pageInfo[page].code.ctrl
  else
    return nil
  end
end
