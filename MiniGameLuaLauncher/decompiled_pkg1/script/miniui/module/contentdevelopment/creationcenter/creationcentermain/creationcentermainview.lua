local CreationCenterMainView = Class("CreationCenterMainView", ClassList.UIBaseView)

function CreationCenterMainView:Create(param)
  return ClassList.CreationCenterMainView.new(param)
end

function CreationCenterMainView:Init(param)
  self.super:Init(param)
  self.pageInfo = {}
end

function CreationCenterMainView:InitView()
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.widgets.backcomponent = self.root:getChild("backcomponent")
  self.widgets.beanNumLbl:setText(AccountManager:getAccountData():getMiniBean())
  self.widgets.coinNumLbl:setText(AccountManager:getAccountData():getMiniCoin())
end

function CreationCenterMainView:CreatePage(param)
  if not param.packagename and not param.name then
    return
  end
  print("CreatePage", 1)
  local node = UIPackage:createObject(param.packagename, param.name)
  print("CreatePage", 2)
  if not node then
    return
  end
  print("CreatePage", 3)
  self.widgets.backcomponent:addChild(node)
  node:setSize(self.widgets.backcomponent:getWidth(), self.widgets.backcomponent:getHeight())
  print("CreatePage", 4)
  node:setVisible(false)
  node:setName(param.classlua)
  local nodecode = ClassList[param.classlua].new(param)
  print("CreatePage", 5)
  nodecode:setRoot(node)
  nodecode:onLoad()
  nodecode:init(param.param)
  print("CreatePage", 6)
  self.pageInfo[param.index] = {}
  self.pageInfo[param.index].obj = node
  self.pageInfo[param.index].code = nodecode
end

function CreationCenterMainView:closeAllPage()
  for k, v in pairs(self.pageInfo) do
    if k and v then
      v.code:onRemove(true)
      v.obj:removeFromParent()
      self.pageInfo[k] = nil
    end
  end
end

function CreationCenterMainView:ShowPage(page)
  if page then
    if self.pageInfo[self.currentPage] then
      self.pageInfo[self.currentPage].obj:setVisible(false)
    end
    if self.pageInfo[page] then
      self.pageInfo[page].obj:setVisible(true)
      self.pageInfo[page].code:onShow()
    end
    self.currentPage = page
  end
end

function CreationCenterMainView:GetPageCodeCtrl(page)
  if self.pageInfo and self.pageInfo[page] then
    return self.pageInfo[page].code.ctrl
  end
  return nil
end

function CreationCenterMainView:SetFrameLevel(value)
  if "number" == type(value) and not tolua.isnull(self.root) then
    self.root:SetFrameLevel(value)
  end
end
