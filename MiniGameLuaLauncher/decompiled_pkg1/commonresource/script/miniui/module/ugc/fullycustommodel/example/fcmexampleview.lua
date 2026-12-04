local FCMExampleView = Class("FCMExampleView", ClassList.UIBaseView)

function FCMExampleView:Create(param)
  return ClassList.FCMExampleView.new(param)
end

function FCMExampleView:Init(param)
  self.super:Init(param)
  self.root = param.root
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(12)
  end
  self.exampleTabIndex = 1
  self.exampleName = ""
end

function FCMExampleView:GetHandleNodes()
  self.widgets = {}
  self.widgets.list_tab = self.root:getChild("LeftList")
  self.widgets.list_model = self.root:getChild("ModelList")
  self.tabs = {}
  self.models = {}
  self.closeBtn = self.root:getChild("CloseBtn")
  self.confirmBtn = self.root:getChild("ConfirmBtn")
end

function FCMExampleView:InitView()
  local param = self.define.defaultExample
  if param then
    self:CreateTabBtn(#param)
    local maxModelNum = 0
    for k, v in pairs(param) do
      if maxModelNum < #v.example then
        maxModelNum = #v.example
      end
    end
    self:CreateModelBtn(maxModelNum)
  end
  self:UpdateExampleFrameTabs(1)
  self:UpdateExampleFrameModels(1)
  self:UpdateExampleFrameModel(0)
end

function FCMExampleView:CreateTabBtn(num)
  local t = self.tabs
  if num <= #t then
    return
  end
  for i = #t + 1, num do
    local obj = UIPackage:createObject("ugc_fullyCustomModel", "tabBtn")
    if obj then
      self.widgets.list_tab:addChild(obj)
      table.insert(self.tabs, obj)
      obj:getChild("title"):setText(GetS(self.define.defaultExample[i].tabName))
      GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_Click, function(obj, context)
        self:ExampleFrameTabBtnClicked(i)
      end)
    end
  end
end

function FCMExampleView:CreateModelBtn(num)
  local t = self.models
  if num <= #t then
    return
  end
  for i = #t + 1, num do
    local obj = UIPackage:createObject("ugc_fullyCustomModel", "ModelBtn")
    if obj then
      self.widgets.list_model:addChild(obj)
      table.insert(t, obj)
      obj:getChild("title"):setText(i - 1)
      GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_Click, function(obj, context)
        self:ExampleFrameModelBtnClicked(i)
      end)
    end
  end
end

function FCMExampleView:ExampleFrameTabBtnClicked(index)
  self:UpdateExampleFrameTabs(index)
  self:UpdateExampleFrameModels(index)
  self.exampleTabIndex = index
  self:UpdateExampleFrameModel(0)
end

function FCMExampleView:ExampleFrameModelBtnClicked(index)
  self:UpdateExampleFrameModel(index)
  UpdateTipsFrame(GetS(self.define.defaultExample[self.exampleTabIndex].example[index][1]), 0)
  self.exampleName = self.define.defaultExample[self.exampleTabIndex].example[index][2]
end

function FCMExampleView:UpdateExampleFrameTabs(tabIndex)
  for i = 1, #self.tabs do
    local tab = self.tabs[i]
    if i == tabIndex then
      tab:getChild("Checked"):setVisible(true)
    else
      tab:getChild("Checked"):setVisible(false)
    end
  end
end

function FCMExampleView:UpdateExampleFrameModels(tabIndex)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    for j = 1, #self.models do
      local model = self.models[j]
      local modelView = model:getChild("ModelView"):getOrInitModelView()
      if modelView then
        local oldActorBody = modelView:getActorBody()
        if oldActorBody then
          modelView:detachActorBody(oldActorBody)
        end
      end
    end
  end
  local param = self.define.defaultExample
  for i = 1, #param do
    if i == tabIndex then
      local example = param[tabIndex].example
      for j = 1, #self.models do
        local model = self.models[j]
        local modelView = model:getChild("ModelView"):getOrInitModelView()
        if j <= #example then
          local body = UIActorBodyManager:getExampleFCMBody(example[j][2], false)
          if body then
            if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
              modelView:attachActorBody(body)
            else
              body:attachUIModelView(modelView)
            end
          end
          local actorBody = modelView:getActorBody()
          if actorBody then
            actorBody:playAnimBySeqId(self.define.EXAMPLE_FRAME_DEFAULT_ACTION_ID, 0)
          end
          model:getChild("title"):setText(GetS(example[j][1]))
          model:setVisible(true)
        else
          model:setVisible(false)
        end
      end
    else
      local example = param[i].example
      for j = 1, #example do
        local body = UIActorBodyManager:getExampleFCMBody(example[j][2], false)
        if not body or MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        else
          body:detachUIModelView(nil, 0)
        end
      end
    end
  end
end

function FCMExampleView:UpdateExampleFrameModel(index)
  for i = 1, #self.models do
    local model = self.models[i]
    if i == index then
      model:getChild("Selected"):setVisible(true)
    else
      model:getChild("Selected"):setVisible(false)
    end
  end
end

function FCMExampleView:ConfirmBtnClicked()
  if self.exampleName and self.exampleName ~= "" then
    GetInst("UgcMsgHandler"):GetGameUI():dispatcher(UgcGameUIDef.common.create_fullycustom_model, self.exampleName)
    GetInst("MiniUIManager"):CloseUI("FCMExampleAutoGen")
  end
end
