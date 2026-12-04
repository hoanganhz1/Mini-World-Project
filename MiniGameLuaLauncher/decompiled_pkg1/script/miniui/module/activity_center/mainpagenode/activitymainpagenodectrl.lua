local activityMainPageNodeCtrl = Class("activityMainPageNodeCtrl")

function activityMainPageNodeCtrl:ShowView(parentNode)
  if self.view and not tolua.isnull(self.view.root) then
    self.view:ShowView()
    self:Refresh()
  else
    local gObject, viewClass, modelClass = self:CreateObj()
    self:SetViewWithParent(gObject, parentNode)
    self.view = viewClass
    self.model = modelClass
    local define = self.model:CreateDefineData()
    self.define = define
    self.view.define = define
    self.model.define = define
    self.view:GetViewItem(gObject)
    self:AddClickEvent()
    self:Refresh()
  end
end

function activityMainPageNodeCtrl:IsShown()
  if self.view and not tolua.isnull(self.view.root) then
    return self.view.root:isVisible()
  end
  return false
end

function activityMainPageNodeCtrl:HideView()
  if self.view and not tolua.isnull(self.view.root) then
    self.view:HideView()
  end
end

function activityMainPageNodeCtrl:SetViewWithParent(gObject, parentNode)
  parentNode:addChild(gObject)
  gObject:setPosition(0, 0)
  gObject:addRelation(parentNode, Size_RelationType)
end

function activityMainPageNodeCtrl:CreateObj()
  local dailyObject = UIPackage:createObject("mainv2minilobby", "btn_baoku")
  dailyObject:setName("dailyPage")
  local viewClass = ClassList.DailPageNodeView.GetInst()
  local modelClass = ClassLIst.DailyPageNodeModel.GetInst()
  return dailyObject, viewClass, modelClass
end

function activityMainPageNodeCtrl:AddClickEvent()
end

function activityMainPageNodeCtrl:Refresh()
end

function activityMainPageNodeCtrl:onRemove()
  local MiniUIManager = GetInst("MiniUIManager")
  if type(self.packageName) == "table" then
    for i, v in ipairs(self.packageName) do
      UIPackage:removePackage(MiniUIManager:GetPagePathByName(v))
    end
  else
    UIPackage:removePackage(MiniUIManager:GetPagePathByName(self.packageName))
  end
end
