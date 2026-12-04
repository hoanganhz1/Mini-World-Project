local ParamArea = ClassEx("ParamArea", ClassList.ParamBase)
local paramLayer = _G.ParamTypeDef.paramLayer
local ParamsManager = GetInst("ParamsManager")

function ParamArea:Init(params)
  self.value = self:GetValue() or ""
  self:CreateUI()
end

function ParamArea:CreateUI()
  self.uiNode = UIPackage:createObject("ugc_resourcesidebar", "area_param")
  self.title = self.uiNode:getChild("title")
  self.editBtn = self.uiNode:getChild("select")
  self.questionBtn = self.uiNode:getChild("questionBtn")
  self:RegisterUIEvent()
  ClassList.ParamBase.CreateUI(self)
end

function ParamArea:RefreshValue()
end

function ParamArea:RefreshStatus()
  self:RefreshValue()
end

function ParamArea:clickEditBtn(obj, context)
  ShowGameTips("select area~")
end

function ParamArea:RegisterUIEvent()
  self.editBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.editBtn, UIEventType_Click, function(obj, context)
    if self.clickEditBtn then
      self:clickEditBtn(obj, context)
    end
  end)
end

function ParamArea:UnRegisterUIEvent()
  if self.editBtnClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.editBtn, self.editBtnClick)
    self.editBtnClick = nil
  end
end

function ParamArea:OnRemove()
  self:UnRegisterUIEvent()
end
