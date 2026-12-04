local ComponentRoot = ClassEx("ComponentRoot", ClassList.ParamBase)
local paramLayer = _G.ParamTypeDef.paramLayer
local ParamsManager = GetInst("ParamsManager")

function ComponentRoot:Init(params)
  self.componentId = self.componentId or "com"
  self.depth = 0
  self.Shrink = false
  self.isComponent = true
  self:CreateUI()
end

function ComponentRoot:CreateUI()
  if self.layerNumber == paramLayer.one then
    self.uiNode = UIPackage:createObject("ugc_resourcesidebar", "onePiece")
    self.moreBtn = self.uiNode:getChild("n5")
    self.icon = self.uiNode:getChild("icon")
    self.moreBtn:addEventListener(UIEventType_Click, function(context)
      local objId = GetInst("ParamsManager"):GetObjId()
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Sidebar_Open_Component_Menu, {
        data = {
          objId = objId,
          componentId = self.componentId
        },
        btn = self.moreBtn
      })
    end)
  elseif self.layerNumber == paramLayer.two then
    self.uiNode = UIPackage:createObject("ugc_resourcesidebar", "noTitlePiece")
  end
  self.clickMaskBtn = self.uiNode:getChild("clickMaskBtn")
  self.clickMaskBtn:addEventListener(UIEventType_Click, function(context)
    self:SwitchShrink()
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Set_ComponentList_ShrikData, {
      shrink = self.Shrink,
      componentId = self.componentId
    })
  end)
  local componentInfo = GetInst("ParamsManager"):GetComponentInfo(self.componentId)
  if componentInfo then
    if componentInfo.NameId then
      self.config.displayName = GetS(componentInfo.NameId)
    end
    if componentInfo.Icon and self.icon then
      local url = string.format("ui://ugc_resourcesidebar/Image/%s", componentInfo.Icon)
      self.icon:setIcon(url)
    end
  end
  ClassList.ParamBase.CreateUI(self, true)
end

function ComponentRoot:SetUiNodeProperty()
  self.uiNode:setName("com_" .. self.componentId)
  self.baseHeight = self.uiNode:getHeight()
end

function ComponentRoot:RefreshStatus()
  if self.title then
    self.title:setText(self.config.displayName)
  end
end

function ComponentRoot:CreateChildren()
  ClassList.ParamBase.CreateChildren(self)
end

function ComponentRoot:RefreshSize()
  local height = self.baseHeight
  for i, childParam in ipairs(self.children) do
    if childParam:IsVisiable() then
      childParam:SetY(height)
      height = height + childParam:GetSize().height + 24 * self.scale
    end
  end
  self.uiNode:setHeight(height)
end

function ComponentRoot:SwitchShrink(shrink)
  if shrink ~= nil then
    self.Shrink = shrink
  else
    self.Shrink = not self.Shrink
  end
  self.clickMaskBtn:setSelected(self.Shrink)
  if self.Shrink then
    self.uiNode:setHeight(self.baseHeight)
  else
    self:RefreshSize()
  end
  self:RefreshLayer()
end
