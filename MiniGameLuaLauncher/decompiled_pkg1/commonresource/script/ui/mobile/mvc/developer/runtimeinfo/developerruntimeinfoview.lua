local DeveloperRuntimeInfoView = Class("DeveloperRuntimeInfoView", ClassList.UIBaseView)

function DeveloperRuntimeInfoView:Create(param)
  return ClassList.DeveloperRuntimeInfoView.new(param)
end

function DeveloperRuntimeInfoView:Init()
  self.data = {}
  self.data.TriggerFactorToEnum = _G.TriggerFactorToEnum
  self.titleName = getglobal("DeveloperRuntimeInfoTitleFrameName")
  self.TriggerFilter = {}
  self.TriggerFilter.TickBtn_Tick = getglobal("DeveloperRuntimeInfoRightTickBtnTick")
  self.TriggerFilter.RigthFrame = getglobal("DeveloperRuntimeInfoRight")
  self.TriggerFilter.GroupList = {}
  local boxUI = "DeveloperRuntimeInfoRightModList"
  local groupbtnHeight = self.define.groupbtnHeight
  local childItemHeight = self.define.childItemHeight
  local itemY = 0
  self.TriggerFilter.GroupList.tabview = getglobal(boxUI)
  self.TriggerFilter.FoldList = {}
  self.TriggerFilter.AllTriggerData = {}
  self.TriggerFilter.TickStatelist = {}
  self.TriggerFilter.selectTriggerinfo = {}
  self.TriggerFilter.GroupTypeList = {}
  self.InfoItemList = {
    boxUI = "DeveloperRuntimeInfoCenterInfoList"
  }
  local itemTemplate = "DeveloperRuntimeInfo_InfoItemTemplate"
  local itemChildTemplate = "DeveloperRuntimeInfo_InfoItemChildTemplate"
  local InfoListBoxUI = self.InfoItemList.boxUI
  local InfoItemCount = self.define.centerItemCount
  local InfoItemChildCount = self.define.centerItemChildCount
  local InfoItemChildParamCount = self.define.centerItemChildParamCount
  local planeY = 0
  self.InfoItemList.boxobj = getglobal(InfoListBoxUI)
  self.InfoItemList.planeobj = getglobal(InfoListBoxUI .. "Plane")
  for i = 1, InfoItemCount do
    local itemUI = InfoListBoxUI .. "Item" .. i
    local item = UIFrameMgr:CreateFrameByTemplate("Button", itemUI, itemTemplate, InfoListBoxUI)
    local itemNode = {}
    item:SetClientID(i)
    itemNode.frameobj = item
    itemNode.nameobj = getglobal(itemUI .. "TriggerBtnName")
    itemNode.dirobj = getglobal(itemUI .. "TriggerBtnDir")
    itemNode.childItemList = {}
    local childY = 20
    table.insert(self.InfoItemList, itemNode)
  end
  self.InfoItemIndexMap2UUID = {}
  self.varItemList = {
    boxUI = "DeveloperRuntimeInfoLeftVarList"
  }
  local itemTemplate = "DeveloperRuntimeInfo_VarItemTemplate"
  local boxUI = self.varItemList.boxUI
  local varItemCount = self.define.varItemCount
  local varLineHeight = self.define.varLineHeight
  self.varItemList.planeobj = getglobal(boxUI .. "Plane")
  for i = 1, varItemCount do
    local itemUI = boxUI .. "Item" .. i
    local item = UIFrameMgr:CreateFrameByTemplate("Button", itemUI, itemTemplate, boxUI)
    local itemNode = {}
    item:SetClientID(i)
    itemNode.frameobj = item
    itemNode.nameobj = getglobal(itemUI .. "Name")
    table.insert(self.varItemList, itemNode)
  end
  self.ScriptPage = {}
  self.ScriptPage.LogFrame = getglobal("DeveloperRuntimeInfoCenterScriptLog")
  self.ScriptPage.FilterFrame = getglobal("DeveloperRuntimeInfoScriptFilter")
  self.ScriptPage.LogContent = getglobal("DeveloperRuntimeInfoCenterScriptLogListContent")
  self.ScriptPage.LogFrameBox = getglobal("DeveloperRuntimeInfoCenterScriptLogList")
  self.ScriptPage.LogFramePlane = getglobal("DeveloperRuntimeInfoCenterScriptLogListPlane")
  self.ScriptPage.FilterFrameTick = getglobal("DeveloperRuntimeInfoScriptFilterTickBtnTick")
  self.ScriptPage.EmptyFrame = getglobal("DeveloperRuntimeInfoCenterEmptyFrame")
  self.ScriptPage.EmptyFrameDesc = getglobal("DeveloperRuntimeInfoCenterEmptyFrameTip")
  self.ScriptPage.filterItemList = {}
  local scriptFilterItemCount = self.define.scriptFilterItemCount
  local itemTemplate = "DeveloperRuntimeInfo_LogTagFilterTemp"
  local boxUI = "DeveloperRuntimeInfoScriptFilterTagList"
  local childItemHeight = self.define.childItemHeight
  self.ScriptPage.filterItemList.boxobj = getglobal(boxUI)
  self.ScriptPage.filterItemList.planeobj = getglobal(boxUI .. "Plane")
  for i = 1, scriptFilterItemCount do
    local itemUI = boxUI .. "Item" .. i
    local item = UIFrameMgr:CreateFrameByTemplate("Button", itemUI, itemTemplate, boxUI)
    local itemNode = {}
    item:SetClientID(i)
    itemNode.itemobj = item
    itemNode.nameobj = getglobal(itemUI .. "Name")
    itemNode.tickobj = getglobal(itemUI .. "TickBtnTick")
    table.insert(self.ScriptPage.filterItemList, itemNode)
  end
  self.titleName:SetText(GetS(15451))
end

function DeveloperRuntimeInfoView:GetCenterItemChildByIndex(itemIndex, childIndex)
  if self.InfoItemList and self.InfoItemList[itemIndex] and self.InfoItemList[itemIndex].childItemList and self.InfoItemList[itemIndex].childItemList[childIndex] then
    return self.InfoItemList[itemIndex].childItemList[childIndex]
  end
  local InfoListBoxUI = self.InfoItemList.boxUI
  local itemUI = InfoListBoxUI .. "Item" .. itemIndex
  local childUI = itemUI .. "Child" .. childIndex
  local itemChildTemplate = "DeveloperRuntimeInfo_InfoItemChildTemplate"
  local child = UIFrameMgr:CreateFrameByTemplate("Button", childUI, itemChildTemplate, itemUI)
  local childNode = {}
  local j = childIndex
  local childY = 20
  local InfoItemChildParamCount = self.define.centerItemChildParamCount
  child:SetClientID(j)
  if j == 1 then
    child:SetPoint("topleft", itemUI .. "TriggerBtn", "bottomleft", 10, childY)
  else
    local lastChildItemUI = itemUI .. "Child" .. j - 1
    child:SetPoint("topleft", lastChildItemUI, "bottomleft", 0, 0)
  end
  childY = childY + 40
  childNode.childobj = child
  childNode.nameobj = getglobal(childUI .. "Name")
  childNode.erroricon = getglobal(childUI .. "ErrorIcon")
  childNode.paramobjList = {}
  for k = 1, InfoItemChildParamCount do
    local paramUI = childUI .. "Param" .. k
    local paramobj = getglobal(paramUI)
    table.insert(childNode.paramobjList, paramobj)
    if k == 1 then
      paramobj:SetPoint("topleft", childUI .. "Name", "bottomleft", 20, 10)
    else
      local lastParamUI = childUI .. "Param" .. k - 1
      paramobj:SetPoint("topleft", lastParamUI, "bottomleft", 0, 10)
    end
  end
  table.insert(self.InfoItemList[itemIndex].childItemList, childNode)
  return childNode
end

function DeveloperRuntimeInfoView:GetGroupFrameHeight(isFolded, childNum)
  local groupbtnHeight = self.define.groupbtnHeight
  local childItemHeight = self.define.childItemHeight
  local height = 0
  if isFolded then
    height = groupbtnHeight
  else
    height = groupbtnHeight + childNum * childItemHeight
  end
  print("DeveloperRuntimeInfoView:GetGroupFrameHeight:height = ", height)
  return height
end

function DeveloperRuntimeInfoView:GetGroupTypeText(sstype)
  local text = ""
  if sstype then
    if sstype.name == "game" then
      text = GetS(13051)
    elseif sstype.name == "actor" then
      local id = 0
      local idname = ""
      if sstype.require then
        idname, id = next(sstype.require)
      end
      if id and 0 < id then
        local def = MonsterCsv:get(id)
        if def then
          text = text .. def.Name
        end
      end
    elseif sstype.name == "block" then
      local id = 0
      local idname = ""
      if sstype.require then
        idname, id = next(sstype.require)
      end
      if id and 0 < id then
        local def = ItemDefCsv:get(id)
        if def then
          text = text .. def.Name
        end
      end
    elseif ScriptSupportCtrl:checkLocalMainType(sstype.name) == true then
      local idname = ""
      local id = 0
      if sstype.require then
        idname, id = next(sstype.require)
      end
      local def
      if sstype.name == "blocklocal" then
        def = BlockDefCsv:get(id) or ItemDefCsv:get(id)
        if def then
          local name = self:GetModObjMultiLangName(def)
          if name and name ~= "" then
            def.Name = name
          end
        end
      elseif sstype.name == "actorlocal" then
        def = MonsterCsv:get(id)
      elseif sstype.name == "itemlocal" then
        def = ItemDefCsv:get(id)
      elseif sstype.name == "plotlocal" then
        def = DefMgr:getNpcPlotDef(id)
      elseif sstype.name == "craftlocal" then
        def = DefMgr:getCraftingDef(id)
        if def then
          def = ItemDefCsv:get(def.ResultID)
        end
      elseif sstype.name == "furnacelocal" then
        def = DefMgr:getFurnaceDef(id)
      elseif sstype.name == "statuslocal" then
        def = DefMgr:getStatusDef(id)
      end
      if def and def.Name then
        text = text .. def.Name
      end
    elseif sstype.name == "coustomui" then
      local uiid = sstype.require.coustomuiid
      if uiid then
        local info = ScriptSupportFunc:GetCsvConfig(uiid, "coustomUI")
        if info then
          text = info.Name
        end
      end
    end
  end
  return text
end

function DeveloperRuntimeInfoView:Reset()
end

function DeveloperRuntimeInfoView:GetEnumNameByValue(enumValue)
  if enumValue then
    for k, v in pairs(self.data.TriggerFactorToEnum) do
      if k and v and string.find(v, enumValue) then
        local factor = k
        local enumdef = ScriptSupportFunc:getTriggerEnumDef(factor)
        if enumdef then
          return enumdef.EnumName
        end
        break
      end
    end
  end
  return ""
end

function DeveloperRuntimeInfoView:FormatEventRunTimeParam(param)
  local uiTxt = ""
  if "table" == type(param) then
    for k, v in pairs(param) do
      if k and v then
        if param.x then
          uiTxt = uiTxt .. k .. " = " .. string.format("%.2f", v) .. "\t"
        else
          uiTxt = uiTxt .. k .. " = " .. tostring(v) .. "\t"
        end
      end
    end
  else
    uiTxt = tostring(param)
  end
  return uiTxt
end

function DeveloperRuntimeInfoView:SwitchPage(id)
  if id == 1 or id == 3 then
    self.TriggerFilter.RigthFrame:Show()
    self.InfoItemList.boxobj:Show()
    self.ScriptPage.LogFrame:Hide()
    self.ScriptPage.EmptyFrame:Hide()
    self.ScriptPage.FilterFrame:Hide()
  else
    self.TriggerFilter.RigthFrame:Hide()
    self.InfoItemList.boxobj:Hide()
    self.ScriptPage.LogFrame:Show()
    self.ScriptPage.FilterFrame:Show()
  end
end

function DeveloperRuntimeInfoView:UpdateScriptLogFrame(content, line, tagList, tickList, filterTickState)
  if filterTickState then
    self.ScriptPage.FilterFrameTick:Show()
  else
    self.ScriptPage.FilterFrameTick:Hide()
  end
  for i = 1, #self.ScriptPage.filterItemList do
    local node = self.ScriptPage.filterItemList[i]
    local item = node.itemobj
    local tickobj = node.tickobj
    local nameobj = node.nameobj
    if i <= #tagList then
      item:Show()
      nameobj:SetText(tagList[i])
      if tickList[i] then
        tickobj:Show()
      else
        tickobj:Hide()
      end
    else
      item:Hide()
    end
  end
  self.ScriptPage.filterItemList.boxobj:TileLayout(1, 2)
  if content and line and 0 < line then
    self:ShowEmptyFrame(false)
    self.ScriptPage.LogContent:SetText(content, 55, 54, 48)
    local boxHeight = 470
    local height = 23
    height = height * line
    height = boxHeight < height and height or boxHeight
    local offsetY = height - boxHeight
    local curPlaneH = self.ScriptPage.LogFramePlane:GetHeight()
    local curOffsetY = self.ScriptPage.LogFrameBox:getCurOffsetY()
    self.ScriptPage.LogContent:SetHeight(height)
    self.ScriptPage.LogFramePlane:SetHeight(height)
    if 10 < curPlaneH - boxHeight - -curOffsetY then
    else
      self.ScriptPage.LogFrameBox:setCurOffsetY(-offsetY)
    end
  else
    self.ScriptPage.LogContent:SetText(content, 55, 54, 48)
    self.ScriptPage.LogContent:SetHeight(0)
    self.ScriptPage.LogFramePlane:SetHeight(0)
    self:ShowEmptyFrame(true, "\230\178\161\230\156\137\232\132\154\230\156\172\230\137\147\229\141\176")
    self.ScriptPage.LogContent:Clear()
  end
  local bShowEmptyFrame = false
  local strEmptyFrameDesc = ""
  if not filterTickState or not tickList then
    bShowEmptyFrame = true
  else
    bShowEmptyFrame = true
    for i = 1, #tickList do
      if tickList[i] then
        bShowEmptyFrame = false
        break
      end
    end
  end
  if bShowEmptyFrame then
    strEmptyFrameDesc = GetS(15466)
  elseif content and line and 0 < line then
    bShowEmptyFrame = false
  else
    bShowEmptyFrame = true
    strEmptyFrameDesc = GetS(15465)
  end
  self:ShowEmptyFrame(bShowEmptyFrame, strEmptyFrameDesc)
end

function DeveloperRuntimeInfoView:ShowEmptyFrame(bShow, strDesc)
  if bShow then
    self.ScriptPage.EmptyFrame:Show()
    self.ScriptPage.EmptyFrameDesc:SetText(strDesc)
  else
    self.ScriptPage.EmptyFrame:Hide()
  end
end

function DeveloperRuntimeInfoView:UpdateGroupList(allGroupData, FoldList, tickList, selectIndex, filterTickState)
  local groupNum = 0
  local planeY = 0
  local groupTypeIndex = 1
  local planeUI = "DeveloperRuntimeInfoRightGroupListPlane"
  if allGroupData and 0 < #allGroupData then
    groupNum = #allGroupData
  end
  if filterTickState then
    self.TriggerFilter.TickBtn_Tick:Show()
  else
    self.TriggerFilter.TickBtn_Tick:Hide()
  end
  self.TriggerFilter.AllTriggerData = allGroupData
  self.TriggerFilter.FoldList = FoldList
  self.TriggerFilter.TickStatelist = tickList
  self.TriggerFilter.selectTriggerinfo = selectIndex
  self.TriggerFilter.GroupList.tabview:initData(262, 415, 10, 1, false)
end

function DeveloperRuntimeInfoView:UpdateInfoList(allGroupData, allInfoData, infoFoldList, tickList, selectIndex)
  local centerMaxCount = self.define.centerItemCount
  local triggerItemIndex = 0
  local triggerTitleHeight = 51
  local oneLineOffset = 10
  local oneLineHeight = 18
  local nameWidth = 445
  local planeY = 0
  local topOffset = 20
  local bottomOffset = 15
  local offsetY = 0
  local planeUI = self.InfoItemList.boxUI .. "Plane"
  local bHasItem = false
  local triggernameTxt = ""
  local triggerid = ""
  local modpacketid = ""
  local errorIconDef = {
    ok = {
      uvname = "icon_yes_w",
      abs_x = "31",
      abs_y = "24"
    },
    error = {
      uvname = "icon_no_w",
      abs_x = "22",
      abs_y = "22"
    }
  }
  if allInfoData then
    local startIndex = 1
    if centerMaxCount < #allInfoData then
      startIndex = #allInfoData - centerMaxCount + 1
    end
    for k = startIndex, #allInfoData do
      local InfoNode = allInfoData[k]
      local modpacketid = InfoNode.event and InfoNode.event.otherparams.modpacketid or ""
      local tickState = false
      local finded = false
      if InfoNode then
        for i = 1, #tickList do
          for j = 1, #tickList[i] do
            for z = 1, #tickList[i][j].childTickList do
              triggernameTxt = allGroupData and allGroupData[i] and allGroupData[i][j] and allGroupData[i][j][z] and allGroupData[i][j][z].title or ""
              triggerid = allGroupData and allGroupData[i] and allGroupData[i][j] and allGroupData[i][j][z] and allGroupData[i][j][z].triggerid or 0
              if triggerid == InfoNode.triggerid then
                finded = true
                tickState = tickList[i][j].childTickList[z]
                break
              end
            end
            if finded then
              break
            end
          end
          if finded then
            break
          end
        end
        if tickState then
          triggerItemIndex = triggerItemIndex + 1
          local UUID = triggerid .. k * self.define.runtimeItemFactor
          local isFolded = infoFoldList[UUID]
          self.InfoItemIndexMap2UUID[triggerItemIndex] = UUID
          local itemNode = self.InfoItemList[triggerItemIndex]
          local item = itemNode.frameobj
          local dirobj = itemNode.dirobj
          local nameobj = itemNode.nameobj
          local timestamp = 57600 + InfoNode.exetime or 0
          local exetime = os.date("%H:%M:%S", timestamp)
          local ItemHeight = 0
          print("UpdateInfoList:InfoNode:")
          item:Show()
          nameobj:SetText(triggernameTxt .. "(" .. exetime .. ")")
          bHasItem = true
          for m = 1, #itemNode.childItemList do
            local childNode = itemNode.childItemList[m]
            childNode.childobj:Hide()
          end
          if isFolded then
            dirobj:SetAngle(0)
          else
            dirobj:SetAngle(90)
            local childItemIndex = 1
            local prefixNameTxt = {
              15454,
              15455,
              15456
            }
            local formatInfoNode = {}
            table.insert(formatInfoNode, {
              InfoNode.event
            })
            table.insert(formatInfoNode, InfoNode.condition)
            table.insert(formatInfoNode, InfoNode.action)
            for m = 1, 3 do
              for n = 1, #formatInfoNode[m] do
                local childItemHeight = 0
                local childNode = self:GetCenterItemChildByIndex(triggerItemIndex, childItemIndex)
                local itemid = formatInfoNode[m][n].itemid
                childItemIndex = childItemIndex + 1
                childNode.childobj:Show()
                local data = {
                  factor = itemid,
                  param = formatInfoNode[m][n].settings,
                  rundata = formatInfoNode[m][n].rundata
                }
                local nameTxt = GetS(prefixNameTxt[m])
                local nameobj = childNode.nameobj
                nameTxt = nameTxt .. self:GetItemOptionNameByID(data, modpacketid)
                print(nameTxt)
                nameobj:SetText(nameTxt)
                local nameobjRectWidth = nameWidth
                local nameTxtWidth = nameobj:GetTextExtentWidth(nameTxt)
                local nameTxtHeight = nameobjRectWidth < nameTxtWidth and oneLineHeight * 2 + 6 or oneLineHeight
                nameobj:SetHeight(nameTxtHeight)
                childItemHeight = childItemHeight + nameTxtHeight + oneLineOffset
                local bFlag = formatInfoNode[m][n].result == nil and true or formatInfoNode[m][n].result
                local errorDef = bFlag and errorIconDef.ok or errorIconDef.error
                local colorDef = bFlag and self.define.erroriconColor.ok.desc or self.define.erroriconColor.error.desc
                local erroricon = childNode.erroricon
                erroricon:SetTexUV(errorDef.uvname)
                erroricon:SetSize(errorDef.abs_x, errorDef.abs_y)
                erroricon:SetColor(colorDef.r, colorDef.g, colorDef.b)
                for p = 1, #childNode.paramobjList do
                  local paramobj = childNode.paramobjList[p]
                  paramobj:Hide()
                end
                local otherparams = formatInfoNode[m][n].otherparams
                if otherparams then
                  local paramobjIndex = 0
                  local itemDef = ScriptSupportFunc:getTriggerItemDef(itemid)
                  if itemDef and itemDef.Type == 1 then
                    local strParams = itemDef.TriggerEventParams
                    local paramFactors = StringSplit(strParams, "|")
                    local paramsize = type(paramFactors) == "table" and #paramFactors or 0
                    for idx = 1, paramsize do
                      local paramId = tonumber(paramFactors[idx])
                      local paramTxt
                      local enumDef = ScriptSupportFunc:getTriggerEnumDef(paramId)
                      if enumDef then
                        paramTxt = enumDef.EnumName
                      end
                      local factorenumField
                      local factorenumTxt = _G.TriggerFactorToEnum[paramId]
                      if factorenumTxt then
                        local begi, endi = string.find(factorenumTxt, "CurEventParam.")
                        if endi then
                          factorenumField = string.sub(factorenumTxt, endi + 1)
                        end
                      end
                      local factorenumVal = factorenumField and otherparams[factorenumField]
                      factorenumVal = self:FormatEventRunTimeParam(factorenumVal)
                      if paramTxt and factorenumVal and factorenumVal ~= "nil" then
                        paramTxt = paramTxt .. ":" .. factorenumVal
                        paramobjIndex = paramobjIndex + 1
                        local paramobj = childNode.paramobjList[paramobjIndex]
                        paramobj:Show()
                        paramobj:SetText(paramTxt)
                        childItemHeight = childItemHeight + oneLineHeight + oneLineOffset
                      end
                    end
                  end
                end
                ItemHeight = ItemHeight + childItemHeight
                childNode.childobj:SetHeight(childItemHeight)
              end
            end
            ItemHeight = ItemHeight + topOffset + bottomOffset
          end
          ItemHeight = ItemHeight + triggerTitleHeight
          item:SetHeight(ItemHeight)
          item:SetPoint("top", planeUI, "top", -5, offsetY)
          offsetY = offsetY + ItemHeight + 4
          planeY = planeY + ItemHeight + 4
        end
      end
    end
  end
  for i = triggerItemIndex + 1, #self.InfoItemList do
    local item = self.InfoItemList[i].frameobj
    item:Hide()
  end
  planeY = 470 < planeY and planeY or 470
  self.InfoItemList.planeobj:SetHeight(planeY)
  local bShowEmptyFrame = false
  if not tickList then
    bShowEmptyFrame = true
  else
    bShowEmptyFrame = true
    for i = 1, #tickList do
      for j = 1, #tickList[i] do
        if tickList[i][j].tickState then
          bShowEmptyFrame = false
          break
        end
      end
      if bShowEmptyFrame == false then
        break
      end
    end
  end
  local strEmptyFrameDesc = ""
  if bShowEmptyFrame then
    strEmptyFrameDesc = GetS(15464)
  elseif bHasItem then
    bShowEmptyFrame = false
  else
    bShowEmptyFrame = true
    strEmptyFrameDesc = GetS(15463)
  end
  self:ShowEmptyFrame(bShowEmptyFrame, strEmptyFrameDesc)
end

function DeveloperRuntimeInfoView:InfoListGotoBottom()
  local planeY = self.InfoItemList.planeobj:GetHeight()
  self.InfoItemList.boxobj:setCurOffsetY(-planeY)
end

function DeveloperRuntimeInfoView:UpdateVarList(allVarData)
  local planeY = 0
  local nameWidth = 180
  local bottomOffset = 5
  local planeUI = self.varItemList.boxUI .. "Plane"
  for i = 1, #self.varItemList do
    local itemNode = self.varItemList[i]
    local item = itemNode.frameobj
    local nameobj = itemNode.nameobj
    local itemHeight = 0
    if allVarData and i <= #allVarData then
      item:Show()
      local text = self:formatVarString(allVarData[i])
      local w = nameobj:GetTextExtentWidth(text)
      local row = math.ceil(w / nameWidth)
      local h = self.define.varLineHeight * row
      nameobj:SetText(text)
      nameobj:SetHeight(h)
      itemHeight = itemHeight + h
      item:SetHeight(itemHeight)
      item:SetPoint("top", planeUI, "top", 0, planeY)
      itemHeight = itemHeight + bottomOffset
    else
      item:Hide()
    end
    planeY = planeY + itemHeight
  end
  local boxH = 390
  planeY = planeY > boxH and planeY or boxH
  self.varItemList.planeobj:SetHeight(planeY)
end

function DeveloperRuntimeInfoView:formatVarString(varData)
  if varData then
    local playerName = varData.pname
    local key = varData.vname
    local value = varData.value
    local text = ""
    local colorblue = self.define.textColor.blue
    local colororange = self.define.textColor.orange
    text = "#c" .. colorblue
    if playerName then
      text = text .. playerName .. "\231\154\132"
    end
    text = text .. key .. "#n:"
    if "table" == type(value) then
      for j = 1, #value do
        text = text .. "#c" .. colororange .. j .. "#n" .. value[j]
      end
    elseif value then
      text = text .. value
    end
    return text
  end
  return ""
end

function DeveloperRuntimeInfoView:GetItemOptionNameByID(data, modpacketid)
  local name = ""
  local id = data.factor
  local config = ScriptSupportFunc:getTriggerItemDef(id)
  if not config then
    return name
  end
  local desc = config.Desc
  local stringTable = StringSplit(desc, "|")
  for i = 1, #stringTable do
    local aString = stringTable[i]
    local flag = string.sub(aString, 1, 1)
    if flag == "@" then
      local paramIndex = string.sub(aString, 2, #aString)
      local dataParam = data.param[tonumber(paramIndex)]
      local configParam = config["Param" .. paramIndex]
      local configParamStringTable = StringSplit(configParam, ",")
      local configParamSetIndex = configParamStringTable[1]
      local triggerParamDef = DefMgr:getTriggerParamDef(tonumber(configParamSetIndex))
      local bIsValueParam = false
      if dataParam ~= nil then
        if type(dataParam) == "table" then
          local id = dataParam.factor
          if id then
            if id == DeveloperEnumTypeID then
              local configName = "TriggerEnum"
              local config = ScriptSupportFunc:GetCsvConfig(dataParam.param, configName)
              local desc = config and config.EnumName or ""
              local textColor = self.define.textColor.blue
              name = name .. "#c" .. textColor .. desc .. "#n"
            elseif id == DeveloperLibraryTypeID then
              local childType = dataParam.param.factor
              local childId = dataParam.param.param
              if childType == 12 then
                local desc = ScriptSupportFunc:GetModelName(childId)
                local textColor = self.define.textColor.blue
                name = name .. "#c" .. textColor .. desc .. "#n"
              else
                local libcur = self.define.libraryType[childType]
                local configName = libcur and libcur.configName
                print("configName = ", configName, ", childId = ", childId)
                if modpacketid ~= "" and (configName == "buffdef" or configName == "itemdef" or configName == "monster") then
                  local typename = configName == "buffdef" and "status" or configName == "itemdef" and "item" or "actor"
                  if childType == 1 then
                    typename = "block"
                  end
                  local PluginAllocate = SSMgrResource:GetPluginAllocate()
                  if PluginAllocate then
                    childId = configName == "buffdef" and ScriptSupportFunc:Buff2Csvid(childId) or childId
                    childId = PluginAllocate:TransfomOrigin2Current(modpacketid, typename, childId, true)
                  end
                end
                local config = configName and ScriptSupportFunc:GetCsvConfig(childId, configName)
                local desc = config and config.Name or ""
                local textColor = self.define.textColor.blue
                name = name .. "#c" .. textColor .. desc .. "#n"
              end
            elseif id == DeveloperVariableTypeID then
              local childId = dataParam.param
              local desc = ""
              local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns()
              local info = SSLibVar and SSLibVar:GetLibvar(childId)
              if info then
                desc = info.name
              end
              local textColor = self.define.textColor.blue
              name = name .. "#c" .. textColor .. desc .. "#n"
            elseif id == DeveloperObjTypeID then
              local childId = dataParam.param
              if TriggerObjLibMgr then
                local data = TriggerObjLibMgr:getAreaDataByUUID(childId)
                if not data then
                  data = TriggerObjLibMgr:getPositionByUUID(childId)
                  data = data or LivingToolMgr:getLivingTool(childId)
                end
                local desc = data and data.name or childId
                local textColor = self.define.textColor.blue
                name = name .. "#c" .. textColor .. desc .. "#n"
              end
            elseif id == DeveloperTriggerTypeID then
              local childType = dataParam.param.factor
              local childIds = dataParam.param.param
              local desc = ""
              local triggerInfo
              if tonumber(childType) == 1 then
                triggerInfo = ScriptSupportCtrl:getInfoByTriggerid(childIds[1])
                if triggerInfo then
                  desc = triggerInfo.title
                end
              else
                triggerInfo = ScriptSupportCtrl:getGroupByTriggerid(childIds[1])
                if triggerInfo then
                  desc = triggerInfo.groupname
                end
              end
              local textColor = self.define.textColor.blue
              name = name .. "#c" .. textColor .. desc .. "#n"
            elseif id == DeveloperScriptTypeID then
              bIsValueParam = true
              local param = dataParam.param
              local scriptData = {}
              scriptData.content = param and param[1]
              scriptData.title = param and param[2] or ""
              local desc = scriptData.title
              local textColor = self.define.textColor.blue
              name = name .. "#c" .. textColor .. desc .. "#n"
            elseif id == DeveloperDevGoodsFactorID then
              bIsValueParam = true
              local param = dataParam.param
              local scriptData = {}
              scriptData.content = param and param[1]
              scriptData.title = param and param[2] or ""
              local desc = scriptData.title
              local textColor = self.define.textColor.blue
              name = name .. "#c" .. textColor .. desc .. "#n"
            else
              local configName = "TriggerFunction"
              local config = ScriptSupportFunc:GetCsvConfig(id, configName)
              local desc = config and config.Name or ""
              local textColor = self.define.textColor.green
              name = name .. "#c" .. textColor .. desc .. "#n"
            end
          else
            local desc = triggerParamDef.DefaultValue
            if desc == "" then
              desc = triggerParamDef.Desc
            end
            local textColor = self.define.textColor.red
            name = name .. "#c" .. textColor .. desc .. "#n"
          end
        else
          bIsValueParam = true
          local desc = dataParam
          local textColor = self.define.textColor.blue
          name = name .. "#c" .. textColor .. desc .. "#n"
        end
      else
        local desc = triggerParamDef.DefaultValue
        if desc == "" then
          desc = triggerParamDef.Desc
        end
        local textColor = self.define.textColor.red
        name = name .. "#c" .. textColor .. desc .. "#n"
      end
      local rundata = data.rundata
      local dataIndex = tonumber(paramIndex)
      if not bIsValueParam and rundata then
        if rundata[dataIndex] ~= nil then
          if "table" == type(rundata[dataIndex]) then
            print(rundata[dataIndex])
          else
            name = name .. "(" .. tostring(rundata[dataIndex]) .. ")"
          end
        elseif data.factor ~= 1120006 then
          local textColor = self.define.textColor.red
          name = name .. "#c" .. textColor .. "(nil)" .. "#n"
        end
      end
    else
      local desc = aString
      local textColor = self.define.textColor.black
      name = name .. "#c" .. textColor .. desc .. "#n"
    end
  end
  return name
end

function DeveloperRuntimeInfoView:getUUIDByItemIndex(itemIndex)
  print("getUUIDByItemIndex: itemIndex = ", itemIndex)
  local UUID = self.InfoItemIndexMap2UUID[itemIndex] or 0
  print(UUID)
  return UUID
end

function DeveloperRuntimeInfoView:UpdateLabelBtnState(index)
  local nameList = {
    GetS(15460),
    GetS(15461),
    GetS(15460)
  }
  local b, e = 1, 2
  local worldDesc = AccountManager:getCurWorldDesc()
  if worldDesc and worldDesc.editorSceneSwitch and worldDesc.editorSceneSwitch == 1 then
    b, e = 2, 3
  end
  for i = b, e do
    local ui = "DeveloperRuntimeInfoLabelListBtn" .. i
    local btn = getglobal(ui)
    local checkedBkg = getglobal(ui .. "CheckedBG")
    local checkedName = getglobal(ui .. "CheckedName")
    local name = getglobal(ui .. "Name")
    if index == i then
      name:Hide()
      checkedBkg:Show()
      checkedName:Show()
      checkedName:SetText(nameList[i])
    else
      name:Show()
      checkedBkg:Hide()
      checkedName:Hide()
      name:SetText(nameList[i])
    end
  end
end

function DeveloperRuntimeInfoView:setModData(cell, data, foldlist)
  if not data then
    return
  end
  local title = self:GetChild("Name", cell)
  if title then
    title:SetText(self:GetGroupTypeText(data.sstype))
  end
  local grouplist = self:GetChild("TriggerList", cell)
  grouplist:Show()
  local hight = 0
  for i = 1, #data do
    if i <= 4 then
      hight = hight + self.define.groupbtnHeight
      if foldlist[i] == false then
        hight = hight + self.define.childItemHeight * (4 <= #data[i] and 4 or #data[i])
      end
    else
      break
    end
  end
  grouplist:SetSizeNoRecal(250, hight)
  grouplist:initData(250, hight, 4, 1, false)
end

function DeveloperRuntimeInfoTriggerFilter_tableCellAtIndex(tableview, idx)
  local self = DeveloperRuntimeInfoView
  local cell, uiidx = tableview:dequeueCell(0)
  local listUI = tableview:GetName()
  cell = cell or UIFrameMgr:CreateFrameByTemplate("Frame", listUI .. "Mob" .. uiidx, "DeveloperRuntimeInfo_GroupTypeTemplate", listUI)
  cell:Show()
  cell:SetClientID(idx)
  local moddata = self.TriggerFilter.AllTriggerData[idx + 1]
  local foldlist = self.TriggerFilter.FoldList[idx + 1]
  self:setModData(cell, moddata, foldlist)
  return cell
end

function DeveloperRuntimeInfoTriggerFilter_numberOfCellsInTableView(tableview)
  local self = DeveloperRuntimeInfoView
  return #self.TriggerFilter.AllTriggerData
end

function DeveloperRuntimeInfoTriggerFilter_tableCellSizeForIndex(tableview, idx)
  local self = DeveloperRuntimeInfoView
  local hight = self.define.groupTypeHeight
  local moddata = self.TriggerFilter.AllTriggerData[idx + 1]
  local foldlist = self.TriggerFilter.FoldList[idx + 1]
  if moddata and foldlist then
    for i = 1, #moddata do
      if i <= 4 then
        hight = hight + self.define.groupbtnHeight
        if foldlist[i] == false then
          hight = hight + 56 * (4 <= #moddata[i] and 4 or #moddata[i])
        end
      else
        break
      end
    end
  end
  return 0, 0, 250, hight
end

function DeveloperRuntimeInfoTriggerFilter_tableCellWillRecycle(tableview, cell)
  if cell then
    cell:Hide()
  end
end

function DeveloperRuntimeInfoView:setGroupData(cell, data, bfod, tickstate)
  if not data then
    return
  end
  local title = self:GetChild("GroupBtnName", cell)
  if title then
    title:SetText(data.groupname)
  end
  local dirobj = self:GetChild("GroupBtnDir", cell)
  if bfod then
    dirobj:SetAngle(0)
  else
    dirobj:SetAngle(90)
  end
  local tickbtn = self:GetChild("GroupBtnTickBtnTick", cell)
  if tickbtn and tickstate then
    tickbtn:Show()
  else
    tickbtn:Hide()
  end
  local grouplist = self:GetChild("GroupList", cell)
  if bfod == false then
    grouplist:Show()
    local hight = self.define.childItemHeight * (4 <= #data and 4 or #data)
    grouplist:SetSizeNoRecal(250, hight)
    grouplist:initData(250, hight, 4, 1, false)
  else
    grouplist:Hide()
  end
end

function DeveloperRuntimeInfoTriggerGroup_tableCellAtIndex(tableview, idx)
  local self = DeveloperRuntimeInfoView
  local cell, uiidx = tableview:dequeueCell(0)
  local listUI = tableview:GetName()
  cell = cell or UIFrameMgr:CreateFrameByTemplate("Button", listUI .. "Group" .. uiidx, "DeveloperRuntimeInfo_GroupTemplate", listUI)
  cell:Show()
  cell:SetClientID(idx)
  local modix = tableview:GetParentFrame():GetClientID()
  local groupDataList = self.TriggerFilter.AllTriggerData[modix + 1][idx + 1]
  local bopen = self.TriggerFilter.FoldList[modix + 1][idx + 1]
  local tickstate = self.TriggerFilter.TickStatelist[modix + 1][idx + 1].tickState
  self:setGroupData(cell, groupDataList, bopen, tickstate)
  return cell
end

function DeveloperRuntimeInfoTriggerGroup_numberOfCellsInTableView(tableview)
  local groupIndex = tableview:GetParentFrame():GetClientID()
  if groupIndex == -1 then
    return 0
  end
  local self = DeveloperRuntimeInfoView
  if not self.TriggerFilter.AllTriggerData then
    return 0
  end
  local data = self.TriggerFilter.AllTriggerData[groupIndex + 1]
  local number = data and #data or 0
  return number
end

function DeveloperRuntimeInfoTriggerGroup_tableCellSizeForIndex(tableview, idx)
  local self = DeveloperRuntimeInfoView
  local hight = self.define.groupbtnHeight
  local modix = tableview:GetParentFrame():GetClientID()
  local groupdata = self.TriggerFilter.AllTriggerData[modix + 1][idx + 1]
  local bopen = self.TriggerFilter.FoldList[modix + 1][idx + 1]
  if bopen == false then
    hight = hight + self.define.childItemHeight * (4 < #groupdata and 4 or #groupdata)
  end
  return 0, 0, 250, hight
end

function DeveloperRuntimeInfoTriggerGroup_tableCellWillRecycle(tableview, cell)
  if cell then
    cell:Hide()
  end
end

function DeveloperRuntimeInfoView:setGroupChildData(cell, data, tickstate, select)
  if not data then
    return
  end
  local title = self:GetChild("Name", cell)
  if title then
    title:SetText(data.title)
  end
  local childtick = self:GetChild("TickBtnTick", cell)
  if tickstate then
    childtick:Show()
  else
    childtick:Hide()
  end
  local childcheck = self:GetChild("Checked", cell)
  if select then
    childcheck:Show()
  else
    childcheck:Hide()
  end
end

function DeveloperRuntimeInfoTriggerGroupChild_tableCellAtIndex(tableview, idx)
  local self = DeveloperRuntimeInfoView
  local cell, uiidx = tableview:dequeueCell(0)
  local listUI = tableview:GetName()
  cell = cell or UIFrameMgr:CreateFrameByTemplate("Button", listUI .. "Child" .. uiidx, "DeveloperRuntimeInfo_GroupChildTemplate", listUI)
  cell:Show()
  cell:SetClientID(idx)
  local groupix = tableview:GetParentFrame():GetClientID()
  local mobix = tableview:GetParentFrame():GetParentFrame():GetParentFrame():GetClientID()
  local data = self.TriggerFilter.AllTriggerData[mobix + 1][groupix + 1]
  local tickstate = self.TriggerFilter.TickStatelist[mobix + 1][groupix + 1].childTickList[idx + 1]
  local select = false
  if mobix + 1 == self.TriggerFilter.selectTriggerinfo.modix and groupix + 1 == self.TriggerFilter.selectTriggerinfo.groupIndex and idx + 1 == self.TriggerFilter.selectTriggerinfo.childIndex then
    select = true
  end
  self:setGroupChildData(cell, data[idx + 1], tickstate, select)
  return cell
end

function DeveloperRuntimeInfoTriggerGroupChild_numberOfCellsInTableView(tableview)
  local groupix = tableview:GetParentFrame():GetClientID()
  local mobix = tableview:GetParentFrame():GetParentFrame():GetParentFrame():GetClientID()
  if groupix == -1 or mobix == -1 then
    return 0
  end
  local self = DeveloperRuntimeInfoView
  if not self.TriggerFilter.AllTriggerData then
    return 0
  end
  local triggerlist = self.TriggerFilter.AllTriggerData[mobix + 1][groupix + 1]
  local number = triggerlist and #triggerlist or 0
  return number
end

function DeveloperRuntimeInfoTriggerGroupChild_tableCellSizeForIndex(tableview, idx)
  local self = DeveloperRuntimeInfoView
  return 0, 0, 235, self.define.childItemHeight
end

function DeveloperRuntimeInfoTriggerGroupChild_tableCellWillRecycle(tableview, cell)
  if cell then
    cell:Hide()
  end
end

function DeveloperRuntimeInfoView:GetModObjMultiLangName(object)
  if object.MultiLangName ~= "" then
    local obj = JSON:decode(object.MultiLangName)
    if obj and obj.originalID then
      return obj.textList[tostring(obj.originalID)]
    end
  end
  return ""
end

function DeveloperRuntimeInfoView:UpdateBlockInfoList(allGroupData, FoldList, tickList, selectIndex, filterTickState)
  local groupNum = 0
  local planeY = 0
  local groupTypeIndex = 1
  local planeUI = "DeveloperRuntimeInfoRightGroupListPlane"
  if allGroupData and 0 < #allGroupData then
    groupNum = #allGroupData
  end
  if filterTickState then
    self.TriggerFilter.TickBtn_Tick:Show()
  else
    self.TriggerFilter.TickBtn_Tick:Hide()
  end
  self.TriggerFilter.AllTriggerData = allGroupData
  self.TriggerFilter.FoldList = FoldList
  self.TriggerFilter.TickStatelist = tickList
  self.TriggerFilter.selectTriggerinfo = selectIndex
  self.TriggerFilter.GroupList.tabview:initData(262, 415, 10, 1, false)
end

function DeveloperRuntimeInfoView:UpdateBlockRundataList(allGroupData, groupdata, allInfoData, infoFoldList, tickList, selectIndex)
  local centerMaxCount = self.define.centerItemCount
  local triggerItemIndex = 0
  local triggerTitleHeight = 51
  local oneLineOffset = 10
  local oneLineHeight = 18
  local nameWidth = 445
  local planeY = 0
  local topOffset = 20
  local bottomOffset = 15
  local offsetY = 0
  local planeUI = self.InfoItemList.boxUI .. "Plane"
  local bHasItem = false
  local triggernameTxt = ""
  local triggerid = ""
  local modpacketid = ""
  local errorIconDef = {
    ok = {
      uvname = "icon_yes_w",
      abs_x = "31",
      abs_y = "24"
    },
    error = {
      uvname = "icon_no_w",
      abs_x = "22",
      abs_y = "22"
    }
  }
  if allInfoData then
    local startIndex = 1
    if centerMaxCount < #allInfoData then
      startIndex = #allInfoData - centerMaxCount + 1
    end
    for k = startIndex, #allInfoData do
      local InfoNode = allInfoData[k]
      local modpacketid = InfoNode.event and InfoNode.event.otherparams.modpacketid or ""
      local tickState = false
      local finded = false
      if InfoNode then
        for i = 1, #tickList do
          for j = 1, #tickList[i] do
            for z = 1, #tickList[i][j].childTickList do
              triggernameTxt = allGroupData and allGroupData[i] and allGroupData[i][j] and allGroupData[i][j][z] and allGroupData[i][j][z].title or ""
              triggerid = allGroupData and allGroupData[i] and allGroupData[i][j] and allGroupData[i][j][z] and allGroupData[i][j][z].triggerid or 0
              if triggerid == InfoNode.triggerid then
                finded = true
                tickState = tickList[i][j].childTickList[z]
                break
              end
            end
            if finded then
              break
            end
          end
          if finded then
            break
          end
        end
        if tickState then
          triggerItemIndex = triggerItemIndex + 1
          local UUID = triggerid .. k * self.define.runtimeItemFactor
          local isFolded = infoFoldList[UUID]
          self.InfoItemIndexMap2UUID[triggerItemIndex] = UUID
          local itemNode = self.InfoItemList[triggerItemIndex]
          local item = itemNode.frameobj
          local dirobj = itemNode.dirobj
          local nameobj = itemNode.nameobj
          local timestamp = 57600 + InfoNode.exetime or 0
          local exetime = os.date("%H:%M:%S", timestamp)
          local ItemHeight = 0
          item:Show()
          nameobj:SetText(triggernameTxt .. "(" .. exetime .. ")")
          bHasItem = true
          for m = 1, #itemNode.childItemList do
            local childNode = itemNode.childItemList[m]
            childNode.childobj:Hide()
          end
          if isFolded then
            dirobj:SetAngle(0)
          else
            dirobj:SetAngle(90)
            local childItemIndex = 1
            local prefixNameTxt = {
              15454,
              15455,
              15456
            }
            for n = 1, #InfoNode.items do
              local formatInfoNode = InfoNode.items[n]
              local childItemHeight = 0
              local childNode = self:GetCenterItemChildByIndex(triggerItemIndex, childItemIndex)
              childItemIndex = childItemIndex + 1
              childNode.childobj:Show()
              local data
              local itemid = formatInfoNode.paramid
              local ix = 0
              local nameTxt = ""
              local key = {
                "event",
                "condition",
                "action"
              }
              local setting = {}
              if itemid then
                if type(itemid) == "number" then
                  local defcfg = GetInst("CsvConfig"):GetOneLineById("CodeBlockConfig", itemid)
                  if defcfg then
                    local idxx = defcfg.Type
                    if 3 < idxx then
                      idxx = 3
                    end
                    nameTxt = GetS(prefixNameTxt[idxx])
                    for idx = 1, 10 do
                      local paramType = defcfg["ParamType" .. idx]
                      if not paramType or paramType == "" then
                        break
                      end
                      setting[idx] = SplitStrWithType(paramType, "|", true)[1]
                    end
                    setting.desc = defcfg.Desc
                  else
                    nameTxt = GetS(prefixNameTxt[1])
                  end
                elseif formatInfoNode.func then
                  ix = 1
                  nameTxt = GetS(300178)
                  setting = groupdata[InfoNode.vcgid][itemid].event[1]
                else
                  ix = 3
                  nameTxt = GetS(prefixNameTxt[ix])
                  setting = groupdata[InfoNode.vcgid][itemid].event[1]
                end
              end
              data = {
                factor = itemid,
                param = setting,
                rundata = formatInfoNode.rundata
              }
              local nameobj = childNode.nameobj
              nameTxt = nameTxt .. self:GetBlockItemOptionNameByID(data, modpacketid)
              nameobj:SetText(nameTxt)
              local nameobjRectWidth = nameWidth
              local nameTxtWidth = nameobj:GetTextExtentWidth(nameTxt)
              local nameTxtHeight = nameobjRectWidth < nameTxtWidth and oneLineHeight * 2 + 6 or oneLineHeight
              nameobj:SetHeight(nameTxtHeight)
              childItemHeight = childItemHeight + nameTxtHeight + oneLineOffset
              local bFlag = formatInfoNode.result == nil and true or formatInfoNode.result
              local errorDef = bFlag and errorIconDef.ok or errorIconDef.error
              local colorDef = bFlag and self.define.erroriconColor.ok.desc or self.define.erroriconColor.error.desc
              local erroricon = childNode.erroricon
              erroricon:SetTexUV(errorDef.uvname)
              erroricon:SetSize(errorDef.abs_x, errorDef.abs_y)
              erroricon:SetColor(colorDef.r, colorDef.g, colorDef.b)
              for p = 1, #childNode.paramobjList do
                local paramobj = childNode.paramobjList[p]
                paramobj:Hide()
              end
              local otherparams = formatInfoNode.otherparams
              if otherparams then
                local paramobjIndex = 0
                local itemDef = ScriptSupportFunc:getTriggerItemDef(itemid)
                if itemDef and itemDef.Type == 1 then
                  local strParams = itemDef.TriggerEventParams
                  local paramFactors = StringSplit(strParams, "|")
                  local paramsize = type(paramFactors) == "table" and #paramFactors or 0
                  for idx = 1, paramsize do
                    local paramId = tonumber(paramFactors[idx])
                    local paramTxt
                    local enumDef = ScriptSupportFunc:getTriggerEnumDef(paramId)
                    if enumDef then
                      paramTxt = enumDef.EnumName
                    end
                    local factorenumField
                    local factorenumTxt = _G.TriggerFactorToEnum[paramId]
                    if factorenumTxt then
                      local begi, endi = string.find(factorenumTxt, "CurEventParam.")
                      if endi then
                        factorenumField = string.sub(factorenumTxt, endi + 1)
                      end
                    end
                    local factorenumVal = factorenumField and otherparams[factorenumField]
                    factorenumVal = self:FormatEventRunTimeParam(factorenumVal)
                    if paramTxt and factorenumVal and factorenumVal ~= "nil" then
                      paramTxt = paramTxt .. ":" .. factorenumVal
                      paramobjIndex = paramobjIndex + 1
                      local paramobj = childNode.paramobjList[paramobjIndex]
                      if paramobj then
                        paramobj:Show()
                        paramobj:SetText(paramTxt)
                      end
                      childItemHeight = childItemHeight + oneLineHeight + oneLineOffset
                    end
                  end
                end
              end
              ItemHeight = ItemHeight + childItemHeight
              childNode.childobj:SetHeight(childItemHeight)
            end
            ItemHeight = ItemHeight + topOffset + bottomOffset
          end
          ItemHeight = ItemHeight + triggerTitleHeight
          item:SetHeight(ItemHeight)
          item:SetPoint("top", planeUI, "top", -5, offsetY)
          offsetY = offsetY + ItemHeight + 4
          planeY = planeY + ItemHeight + 4
        end
      end
    end
  end
  for i = triggerItemIndex + 1, #self.InfoItemList do
    local item = self.InfoItemList[i].frameobj
    item:Hide()
  end
  planeY = 470 < planeY and planeY or 470
  self.InfoItemList.planeobj:SetHeight(planeY)
  local bShowEmptyFrame = false
  if not tickList then
    bShowEmptyFrame = true
  else
    bShowEmptyFrame = true
    for i = 1, #tickList do
      for j = 1, #tickList[i] do
        if tickList[i][j].tickState then
          bShowEmptyFrame = false
          break
        end
      end
      if bShowEmptyFrame == false then
        break
      end
    end
  end
  local strEmptyFrameDesc = ""
  if bShowEmptyFrame then
    strEmptyFrameDesc = GetS(15464)
  elseif bHasItem then
    bShowEmptyFrame = false
  else
    bShowEmptyFrame = true
    strEmptyFrameDesc = GetS(15463)
  end
  self:ShowEmptyFrame(bShowEmptyFrame, strEmptyFrameDesc)
end

local VarDatacfg = {
  [1018] = {
    sortid = 3,
    titleIdx = 4,
    isgroup = false,
    checktype = 17
  },
  [1019] = {
    sortid = 3,
    titleIdx = 4,
    isgroup = true,
    checktype = 18
  },
  [1031] = {
    sortid = 4,
    titleIdx = 3,
    isgroup = false,
    checktype = 30
  },
  [1033] = {
    sortid = 4,
    titleIdx = 3,
    isgroup = true,
    checktype = 32
  },
  [1025] = {
    sortid = 5,
    titleIdx = 9,
    isgroup = false,
    checktype = 24
  },
  [1067] = {
    sortid = 5,
    titleIdx = 9,
    isgroup = true,
    checktype = 66
  },
  [1028] = {
    sortid = 6,
    titleIdx = 10,
    isgroup = false,
    checktype = 27
  },
  [1068] = {
    sortid = 6,
    titleIdx = 10,
    isgroup = true,
    checktype = 67
  },
  [1040] = {
    sortid = 12,
    titleIdx = 12,
    isgroup = false,
    checktype = 39
  },
  [1070] = {
    sortid = 12,
    titleIdx = 12,
    isgroup = true,
    checktype = 69
  },
  [1045] = {
    sortid = 14,
    titleIdx = 11,
    isgroup = false,
    checktype = 44
  },
  [1071] = {
    sortid = 14,
    titleIdx = 11,
    isgroup = true,
    checktype = 70
  },
  [1001] = {
    sortid = 21,
    titleIdx = 6,
    isgroup = false,
    checktype = 2
  },
  [1063] = {
    sortid = 21,
    titleIdx = 6,
    isgroup = true,
    checktype = 62
  },
  [1002] = {
    sortid = 22,
    titleIdx = 5,
    isgroup = false,
    checktype = 3
  },
  [1062] = {
    sortid = 22,
    titleIdx = 5,
    isgroup = true,
    checktype = 61
  },
  [1005] = {
    sortid = 23,
    titleIdx = 1,
    isgroup = false,
    checktype = 6
  },
  [1064] = {
    sortid = 23,
    titleIdx = 1,
    isgroup = true,
    checktype = 63
  },
  [1010] = {
    sortid = 24,
    titleIdx = 2,
    isgroup = false,
    checktype = 11
  },
  [1065] = {
    sortid = 24,
    titleIdx = 2,
    isgroup = true,
    checktype = 64
  },
  [1014] = {
    sortid = 25,
    titleIdx = 7,
    isgroup = false,
    checktype = 13
  },
  [1066] = {
    sortid = 25,
    titleIdx = 7,
    isgroup = true,
    checktype = 65
  },
  [1032] = {
    sortid = 26,
    titleIdx = 8,
    isgroup = false,
    checktype = 31
  },
  [1069] = {
    sortid = 26,
    titleIdx = 8,
    isgroup = true,
    checktype = 68
  },
  [1084] = {
    sortid = 27,
    titleIdx = 13,
    isgroup = false,
    checktype = 83
  },
  [1085] = {
    sortid = 28,
    titleIdx = 14,
    isgroup = false,
    checktype = 84
  }
}

function DeveloperRuntimeInfoView:GetBlockItemOptionNameByID(data, modpacketid)
  local id = data.factor
  local desc = ""
  if data.param.desc then
    desc = data.param.desc
  end
  if next(data.rundata) then
    local ix = 1
    while true do
      local paramid = data.param[ix] or data.param[tostring(ix)]
      local i = ix
      ix = ix + 1
      if paramid then
        if data.rundata[i] then
          local strname, _ = GetInst("VisualCodeDataManager"):GetResourceByType(paramid, data.rundata[i])
          if _ and strname then
            local str = "#c" .. self.define.textColor.blue .. tostring(strname) .. "(" .. tostring(data.rundata[i]) .. ")#n"
            desc = string.gsub(desc, "%%" .. i, str, 1)
          else
            local tmcfg = GetInst("CsvConfig"):GetOneLineById("CodeBlockParam", paramid)
            if not tmcfg then
              return ""
            end
            local str = tmcfg.UseEnum
            str = utils.split(str, "|")
            if str[1] and str[1] ~= "" and str[1] ~= "0" then
              local itype = tonumber(str[1])
              local num = data.rundata[i]
              if type(num) == "boolean" then
                if num then
                  num = 1
                else
                  num = 2
                end
              elseif itype == 1 or itype == 70 or itype == 15 then
                num = num + 1
              elseif itype == 71 then
                local tm = {
                  2,
                  1,
                  3
                }
                num = tm[num]
              end
              if type(num) == "number" then
                local enumid = itype * 10000 + num
                local enumcfg = GetInst("CsvConfig"):GetOneLineById("CodeBlockEnum", enumid)
                if enumcfg then
                  local str = "#c" .. self.define.textColor.blue .. enumcfg.Name .. "#n(" .. tostring(data.rundata[i]) .. ")"
                  desc = string.gsub(desc, "%%" .. i, str, 1)
                else
                  local str = "#c" .. self.define.textColor.blue .. tostring(data.rundata[i]) .. "#n"
                  desc = string.gsub(desc, "%%" .. i, str, 1)
                end
              else
                desc = string.gsub(desc, "%%" .. i, data.rundata[i], 1)
              end
            elseif paramid == 1018 or paramid == 1039 then
              local str = "#c" .. self.define.textColor.blue .. tmcfg.Name .. "#n(" .. tostring(data.rundata[i]) .. ")"
              desc = string.gsub(desc, "%%" .. i, str, 1)
            elseif paramid == 1002 then
              local str = "#c" .. self.define.textColor.blue .. tmcfg.Name .. "#n(" .. table2json(data.rundata[i]) .. ")"
              desc = string.gsub(desc, "%%" .. i, str, 1)
            else
              local str = "#c" .. self.define.textColor.blue
              if type(data.rundata[i]) == "table" then
                str = str .. "(" .. table2json(data.rundata[i]) .. ")#n"
              else
                str = str .. "(" .. tostring(data.rundata[i]) .. ")#n"
              end
              desc = string.gsub(desc, "%%" .. i, str, 1)
            end
          end
        elseif data.rundata[i] == false then
          desc = string.gsub(desc, "%%" .. i, "(false)", 1)
        else
          desc = string.gsub(desc, "%%" .. i, "(nil)", 1)
        end
      else
        break
      end
    end
  else
    local paramid = data.param[1]
    local tmcfg = GetInst("CsvConfig"):GetOneLineById("CodeBlockParam", paramid)
    if tmcfg and paramid == 1018 then
      local str = "#c" .. self.define.textColor.blue .. tmcfg.Name .. "#n"
      desc = string.gsub(desc, "%%1", str, 1)
    end
  end
  return desc
end

function DeveloperRuntimeInfoView:InitLeftTabView()
  local worldDesc = AccountManager:getCurWorldDesc()
  if worldDesc and worldDesc.editorSceneSwitch and worldDesc.editorSceneSwitch == 1 then
    local btn = getglobal("DeveloperRuntimeInfoLabelListBtn1")
    btn:Hide()
    local btn2 = getglobal("DeveloperRuntimeInfoLabelListBtn3")
    btn2:Show()
    btn2:SetPoint("top", "DeveloperRuntimeInfoLabelList", "top", 0, 0)
  else
    local btn = getglobal("DeveloperRuntimeInfoLabelListBtn1")
    btn:Show()
    local btn2 = getglobal("DeveloperRuntimeInfoLabelListBtn3")
    btn2:Hide()
  end
end
