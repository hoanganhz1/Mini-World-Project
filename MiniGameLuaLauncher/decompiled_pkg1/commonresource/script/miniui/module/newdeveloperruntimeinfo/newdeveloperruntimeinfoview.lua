local NewDeveloperRuntimeInfoView = Class("NewDeveloperRuntimeInfoView", ClassList.UIBaseView)

function NewDeveloperRuntimeInfoView:Create(param)
  return ClassList.NewDeveloperRuntimeInfoView.new(param)
end

function NewDeveloperRuntimeInfoView:Init(param)
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
    self.root:SetFrameLevel(2606)
    local mainCenter = self.root:getChildByPath("Main.Center")
    self.centerController = mainCenter:getController("controller")
    local mainRight = self.root:getChildByPath("Main.Right")
    self.rightController = mainRight:getController("controller")
  end
  self.define.libraryType = {
    {configName = "itemdef"},
    {configName = "itemdef"},
    {configName = "itemdef"},
    {configName = "monster"},
    {configName = "buffdef"},
    {configName = "triggeract"},
    {
      configName = "particledef"
    },
    {configName = "sounddef"},
    {},
    {},
    {},
    {},
    {configName = "coustomUI"},
    {configName = "elementID"},
    {configName = "textureID"},
    {configName = "pageIndex"},
    {configName = "qqMusicId"}
  }
end

function NewDeveloperRuntimeInfoView:initView()
  self.components = {}
  self.components.triggerBtn = class.NDRLabelButton.new({
    btn = self.widgets.trigger,
    selected = 0,
    textId = 15460,
    value = 1
  })
  self.components.scriptBtn = class.NDRLabelButton.new({
    btn = self.widgets.script,
    selected = 0,
    textId = 15461,
    value = 2
  })
  self.components.switch = class.NDRSwitch.new({
    switch = self.widgets.mainTitleDebugBtn,
    selected = 0
  })
  self.components.checkbox = class.NDRCheckbox.new({
    checkbox = self.widgets.mainRightTitleCheckBox,
    selected = true,
    nameId = 15453
  })
  if self.widgets.mainLeftVarList then
    self.widgets.mainLeftVarList:setVirtual()
  end
  if self.widgets.mainRightTriggerList then
    self.widgets.mainRightTriggerList:setVirtual()
  end
  if self.widgets.mainRightScriptTagsList then
    self.widgets.mainRightScriptTagsList:setVirtual()
  end
  if self.widgets.mainCenterTiggerLog then
    self.widgets.mainCenterTiggerLog:setVirtual()
  end
  if self.widgets.mainCenterScriptLogLogView then
    self.widgets.mainCenterScriptLogLogView:setVirtual()
  end
end

function NewDeveloperRuntimeInfoView:formatVarString(varData)
  if varData then
    local playerName = varData.pname
    local key = varData.vname
    local value = varData.value
    local text = ""
    local colorblue = self.define.textColor.blue
    local colororange = self.define.textColor.orange
    text = colorblue
    if playerName then
      text = text .. playerName .. "\231\154\132"
    end
    text = text .. key .. ":" .. self.define.textColorEnd .. " "
    if "table" == type(value) then
      for j = 1, #value do
        if 5 < j then
          text = text .. "..."
          break
        end
        text = text .. j .. colororange .. value[j] .. self.define.textColorEnd
      end
    elseif value then
      text = text .. value
    end
    if Utf8StringLen(text) > 150 then
      text = Utf8StringSub(text, 150) .. "..."
    end
    return text
  end
  return ""
end

function NewDeveloperRuntimeInfoView:RefreshVars(vars)
  local num = #vars
  self.widgets.mainLeftVarList:setNumItems(num)
end

function NewDeveloperRuntimeInfoView:showCenterContent(type)
  if self.centerController then
    self.centerController:setSelectedIndex(type)
  end
end

function NewDeveloperRuntimeInfoView:showRightFilterList(type)
  if self.rightController then
    self.rightController:setSelectedIndex(type)
  end
end

function NewDeveloperRuntimeInfoView:UpdateScriptLogTags(tagList)
  self:showRightFilterList(2)
  if tagList then
    local num = #tagList
    self.widgets.mainRightScriptTagsList:setNumItems(num)
  end
end

function NewDeveloperRuntimeInfoView:UpdateScriptLogFrame(content, line, tagList, tickList, filterTickState)
  if filterTickState and line and 0 < line then
    self:showCenterContent(2)
  else
    self:showCenterContent(0)
  end
  if content and line and 0 < line then
    self.widgets.mainCenterScriptLogLogView:setNumItems(line)
  end
end

function NewDeveloperRuntimeInfoView:UpdateGroupList(allGroupData, foldList, tickList, curSelectedIndex, filterTickState)
end

function NewDeveloperRuntimeInfoView:UpdateInfoList(allGroupData, allInfoData, infoFoldList, tickList, curSelectedIndex)
end

function NewDeveloperRuntimeInfoView:UpdateBlockInfoList(groupInfos)
  self:showRightFilterList(1)
  if groupInfos then
    local num = #groupInfos
    self.widgets.mainRightTriggerList:setNumItems(num)
  end
end

function NewDeveloperRuntimeInfoView:UpdateBlockRundataList(allLogInfos)
  if allLogInfos and 0 < #allLogInfos then
    self:showCenterContent(1)
    local num = #allLogInfos
    self.widgets.mainCenterTiggerLog:setNumItems(num)
    self.widgets.mainCenterTiggerLog:getScrollPane():scrollBottom()
  else
    self:showCenterContent(0)
  end
end
