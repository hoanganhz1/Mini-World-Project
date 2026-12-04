local DeveloperEditTriggerVarLibCtrl = Class("DeveloperEditTriggerVarLibCtrl", ClassList.UIBaseCtrl)

function DeveloperEditTriggerVarLibCtrl:Create(param)
  return ClassList.DeveloperEditTriggerVarLibCtrl.new(param)
end

function DeveloperEditTriggerVarLibCtrl:Init(param)
  self.selItemFuncIdx = 0
  self.IsNewVar = true
  self.CtrlVarType = 0
  self.CtrlVarSeatID = 0
  self.SaveCallBack = nil
  self.define.maxCloudVarNum = 10
  self.define.maxCloudVarNumTips = GetS(34631)
  self.define.cloudVarTitle = "#L#c373631" .. GetS(34630)
  self.define.cloudVarTips = GetS(34632)
  self.define.deleteCloudVarTips = GetS(34633)
  self.define.GIEditIx = 0
  self.define.ShowCloub = false
  self.define.CanAdditem = false
  self.define.CurEditFram = nil
  self.m_createValByTrigger = nil
end

function DeveloperEditTriggerVarLibCtrl:Start()
  self:Refresh()
end

function DeveloperEditTriggerVarLibCtrl:Refresh()
  self.model:RefreshData()
  local modpacketid = self.model:GetModUUID()
  self.view:UpdateTabName(modpacketid ~= "")
  local scope = self.model:GetCurrTabType()
  local typeList = self.model:GetDataList(scope)
  local isEmptys = typeList and #typeList == 0 or true
  self.view:UpdateTab(scope, isEmptys)
  self:RefreshItemList()
  self.view:UpdateCloudVarTitle(scope)
  self.define.CurEditFram = nil
end

function DeveloperEditTriggerVarLibCtrl:ResetParam(param)
  self.model:ResetParam(param)
end

function DeveloperEditTriggerVarLibCtrl:Reset()
  self:SelectTabType(self.model.data.curTab)
end

function DeveloperEditTriggerVarLibCtrl:SelectTabType(selTab)
  if self.model and self.view and selTab ~= self.model:GetCurrTabType() then
    self.model:SetCurrTabType(selTab)
    self.view:UpdateTab(selTab)
    self:RefreshItemList()
    self.view:UpdateCloudVarTitle(selTab)
  end
end

function DeveloperEditTriggerVarLibCtrl:RefreshItemList()
  local config = self.model.def.itemcfg
  local selTab = self.model:GetCurrTabType()
  local dataList = self.model:GetDataList(selTab)
  local typeList = self.model:GetTotalType(selTab)
  self.view:changePanelStateByTab(selTab)
  self.view:UpdateList(config, selTab, dataList, typeList)
end

function DeveloperEditTriggerVarLibCtrl:TabBtnClicked()
  local frame = self.view:GetCurrShownVarEditFrame()
  if frame then
    self:CloseBtnClicked()
  end
  local tabBtnId = this:GetClientID()
  self:SelectTabType(tabBtnId)
  self.view:HideGroupItemMenu()
end

function DeveloperEditTriggerVarLibCtrl:TypeGroupBtnClicked()
  local config = self.model.def.itemcfg
  local curTab = self.model:GetCurrTabType()
  local groudId = this:GetClientID()
  local dataList = self.model:GetDataList(curTab)
  local typeList = self.model:GetTotalType(curTab)
  self.view:UpdateList(config, curTab, dataList, typeList, groudId)
end

function DeveloperEditTriggerVarLibCtrl:GroupChildFucBtnClicked()
  local frame = this:GetParentFrame()
  local itemName = frame:GetName()
  local curTab = self.model:GetCurrTabType()
  self.view:SetMenuFrameDialogPosition(itemName, curTab)
  self.CtrlVarType = frame:GetParentFrame():GetClientID()
  self.CtrlVarSeatID = frame:GetClientID()
  self.selItemFuncIdx = frame:GetClientID()
  self.define.CurEditFram = frame
end

function DeveloperEditTriggerVarLibCtrl:datalistinerduce()
  local param = {}
  param.titleStr = GenerateUBBStr(self.CtrlVarType == 26 and GetS(15018) or GetS(15017))
  param.contentStr = GenerateUBBStr(self.CtrlVarType == 26 and GetS(15027) or GetS(15026))
  param.frameLevel = 27000
  GetInst("MiniUIManager"):OpenUI("ExplainFrame", "miniui/miniworld/ugc_explain", "ExplainFrameAutoGen", param)
end

function DeveloperEditTriggerVarLibCtrl:RankInfo_Click()
  MessageBox(4, GetS(15022))
end

function DeveloperEditTriggerVarLibCtrl:TypeBtnClicked()
  local frame = self.view:GetCurrShownVarEditFrame()
  if frame then
    self:CloseBtnClicked()
  end
  self.CtrlVarType = this:GetParentFrame():GetClientID()
  self.CtrlVarSeatID = this:GetClientID()
  self.selItemFuncIdx = this:GetClientID()
  self:OpenEditItem()
  self.view:ShowValueSelectFrame(this, true)
end

function DeveloperEditTriggerVarLibCtrl:DevTriggerVarLibList_Scroll()
end

function DeveloperEditTriggerVarLibCtrl:CloseBtnClicked(ingnore)
  self.view:HideGroupItemMenu()
  local newinfo = self.view:GetEditValue()
  if type(newinfo.value) == "table" then
    newinfo.value = self.model.newVarData.value
  else
    local tabType = self.model.newVarData.type
    if tabType == 25 or tabType == 26 then
      local var = self.model:CheckDatalistName(tabType, newinfo.value, 1)
      if not ingnore and var ~= 0 then
        self.model:SaveVarLibInfo()
        GetInst("UIManager"):Close("DeveloperEditTriggerVarLib")
        ShowGameTips("\228\184\170\230\149\176\232\182\133\233\153\144", 3)
        return false
      end
    end
    local str = newinfo.value
    newinfo.value = str
  end
  local isSuccess = self.view:CloseVarEditFrame()
  if isSuccess then
    self.IsNewVar = false
    self:NewVarConfirmBtn_OnClick(newinfo)
    if self.SaveCallBack then
      local frame = getglobal("DeveloperEditTriggerVarLibMask2")
      if frame then
        frame:Hide()
      end
      self.view:ShowEditFrameCloseBtn(1)
      self.SaveCallBack()
      self.SaveCallBack = nil
    end
    return
  end
  self.model:SaveVarLibInfo()
  GetInst("UIManager"):Close("DeveloperEditTriggerVarLib")
end

function DeveloperEditTriggerVarLibCtrl:ShowOrHideFuncTip(optType, tipIdx)
  local curTab = self.model:GetCurrTabType()
  local curType = self.CtrlVarType
  local selIdx = tipIdx or self.selItemFuncIdx
  if tipIdx ~= nil then
    self.selItemFuncIdx = tipIdx
  else
    self.selItemFuncIdx = 0
  end
  self.view:ShowFuncTips(curTab, curType, selIdx, optType)
end

function DeveloperEditTriggerVarLibCtrl:FuncCloseClicked()
  self.view:CloseSetupMenuFrame()
end

function DeveloperEditTriggerVarLibCtrl:FuncCopyClicked()
  local tabType = self.model:GetCurrTabType()
  if self.CtrlVarType == 25 or self.CtrlVarType == 26 then
    self:FuncCloseClicked()
    ShowGameTips(GetS(15028), 3)
    return
  end
  local varModel = self.model.data.varsType[self.CtrlVarType]
  if not varModel then
    ShowGameTips(GetS(15016))
    return
  end
  local tempNewVar = {}
  local varname, rankname = self:CreateNewAddVarName(varModel.Name)
  tempNewVar.name = varname
  if varModel.Def == nil then
    tempNewVar.def = nil
  else
    local libvar = self.model:GetDataList(tabType, self.CtrlVarType, self.CtrlVarSeatID)
    tempNewVar.def = type(libvar.def) == "table" and copy_table(libvar.def) or libvar.def
  end
  tempNewVar.iscloud = false
  tempNewVar.id = self.model:GensVarIdx(tabType, self.CtrlVarType)
  local isCanNewVar = self.model:IsCanNewVar()
  if isCanNewVar then
    self.model:AddVarToLib(tabType, self.CtrlVarType, tempNewVar)
  else
    local scope = self.model:GetCurrTabType()
    local sTitle = scope == 1 and GetS(15000) or GetS(15001)
    ShowGameTips(sTitle .. GetS(12025))
    return
  end
  self.view:UpdateTab(tabType)
  self:RefreshItemList()
  self:FuncCloseClicked()
end

function DeveloperEditTriggerVarLibCtrl:FuncEditClicked()
  self:OpenEditItem()
  if self.define.CurEditFram then
    self.view:ShowValueSelectFrame(self.define.CurEditFram, true)
    self.define.CurEditFram = nil
  end
end

function DeveloperEditTriggerVarLibCtrl:OpenEditItem()
  self.IsNewVar = false
  local tabType = self.model:GetCurrTabType()
  local varInfo = self.model:GetDataList(tabType, self.CtrlVarType, self.CtrlVarSeatID)
  local varsType = self.model.data.varsType
  self:UpdateSwitchCloub()
  self.model.newVarData.id = varInfo.id
  self.model.newVarData.type = self.CtrlVarType
  self.model.newVarData.value = varInfo.def
  self.model.newVarData.iscloud = varInfo.iscloud
  local typename = DefMgr:getTriggerParamDef(varsType[self.CtrlVarType].NameID).Desc
  local newinfo = {
    curtab = tabType,
    name = varInfo.name,
    type = typename,
    value = varInfo.def,
    fun = varsType[self.CtrlVarType].fun,
    vartype = self.CtrlVarType,
    iscloud = varInfo.iscloud or false,
    showcloud = self.ShowCloub
  }
  self.define.CanAdditem = varsType[self.CtrlVarType].group and (varsType[self.CtrlVarType].fun or varsType[self.CtrlVarType].Def ~= nil and true) or false
  if newinfo.fun then
    local vname, typename = self:GetSelectItemName(newinfo.value, self.CtrlVarType)
    newinfo.itemname = vname
    newinfo.itemtype = typename
  end
  if varsType[self.CtrlVarType].group then
    self.view:OpenVarEditFrameInputSlide(newinfo)
  else
    self.view:OpenVarEditFrame(newinfo)
  end
  self:FuncCloseClicked()
end

function DeveloperEditTriggerVarLibCtrl:FuncDelClicked()
  self.view:CloseVarEditFrame()
  self.view:HideGroupItemMenu()
  
  local function callback(flag, data)
    if flag == "left" then
      local tabType = self.model:GetCurrTabType()
      self.model:DelVarToLib(tabType, self.CtrlVarType, self.CtrlVarSeatID)
      self.view:UpdateTab(tabType)
      self:RefreshItemList()
      self:FuncCloseClicked()
    end
  end
  
  local callbackData = {}
  callbackData.curTab = self.model:GetCurrTabType()
  callbackData.curType = self.CtrlVarType
  callbackData.selIdx = this:GetParentFrame():GetClientID()
  local isCloudVar = self.model.newVarData.iscloud
  if not isCloudVar then
    MessageBox(5, GetS(15012), callback, callbackData)
  else
    MessageBox(5, self.define.deleteCloudVarTips, callback, callbackData)
  end
end

function DeveloperEditTriggerVarLibCtrl:EditItemAddBtnClicked()
  if not self.define.CanAdditem then
    return
  end
  local typeID = self.model.newVarData.type
  local definfo = self.model.data.varsType[typeID]
  local tabType = self.model:GetCurrTabType()
  local varInfo = self.model:GetDataList(tabType, self.CtrlVarType, self.CtrlVarSeatID)
  if definfo.fun then
    self.model:AddGroupItemValue(0)
  else
    self.model:AddGroupItemValue(definfo.Def)
  end
  local varInfo3 = self.model:GetDataList(tabType, self.CtrlVarType, self.CtrlVarSeatID)
  self.model.newVarData.value = varInfo3.def
  local newinfo = self.view:GetEditValue()
  if newinfo and newinfo.name ~= "" then
    self.model.newVarData.name = newinfo.name
    varInfo3.name = newinfo.name
  end
  local typename = DefMgr:getTriggerParamDef(definfo.NameID).Desc
  local newinfo = {
    curtab = tabType,
    name = varInfo3.name,
    type = typename,
    value = varInfo3.def,
    fun = definfo.fun,
    vartype = self.CtrlVarType,
    iscloud = self.model.newVarData.iscloud,
    showcloud = self.ShowCloub
  }
  self.define.CanAdditem = definfo.group and (definfo.fun or definfo.Def ~= nil and true) or false
  self.view:OpenVarEditFrameInputSlide(newinfo, true)
end

function DeveloperEditTriggerVarLibCtrl:OpenCreateNewVarUI()
  local isCanNewVar = self.model:IsCanNewVar()
  if isCanNewVar then
    local frame = self.view:GetCurrShownVarEditFrame()
    if frame then
      self:CloseBtnClicked(true)
    end
    self.IsNewVar = true
    local scope = self.model:GetCurrTabType()
    self.view:ShowVarListBox(self.model.data.varsType, scope, self.model:GetModUUID())
  else
    local scope = self.model:GetCurrTabType()
    local sTitle = scope == 1 and GetS(15000) or GetS(15001)
    ShowGameTips(sTitle .. GetS(12025))
  end
  self.view:HideGroupItemMenu()
end

function DeveloperEditTriggerVarLibCtrl:OpenCreateNewTypeVarUI(scope, type, callback)
  if (type == 25 or type == 26) and self.model:CheckDatalistName(type) ~= 0 then
    local str = string.gsub(type == 25 and GetS(15023) or GetS(15024), "@1", self.model.def.datacfg.datalist[type])
    ShowGameTips(str, 3)
    return false
  end
  self:createVarByTrigger(scope, type, callback)
end

function DeveloperEditTriggerVarLibCtrl:createVarByTrigger(scope, type, callback, sorttype)
  if scope == 1 then
    self.model.data.curTab = 1
  elseif scope == 2 then
    self.model.data.curTab = 2
  else
    return
  end
  local valTypeConf = self.model.data.varsType[type]
  if not valTypeConf then
    assert(false)
    return
  end
  local isCanNewVar = self.model:IsCanNewVar()
  if isCanNewVar then
    self.SaveCallBack = callback
    self.IsNewVar = true
    self.CtrlVarType = type
    self.model.newVarData.type = type
    self:UpdateSwitchCloub()
    local varname, rankname = self:CreateNewAddVarName(valTypeConf.Name)
    local typename = DefMgr:getTriggerParamDef(self.model.data.varsType[type].NameID).Desc
    local newinfo = {
      curtab = scope,
      name = varname,
      type = typename,
      value = valTypeConf.group == 1 and {} or valTypeConf.Def,
      fun = valTypeConf.fun,
      vartype = type,
      iscloud = false,
      showcloud = self.ShowCloub
    }
    if valTypeConf.fun then
      newinfo.itemname = ""
      newinfo.itemtype = ""
      newinfo.value = valTypeConf.group == 1 and {} or nil
    end
    if rankname then
      newinfo.value = rankname
    end
    self.model.newVarData.iscloud = false
    self.model.newVarData.value = newinfo.value
    self:NewVarConfirmBtn_OnClick(newinfo)
    local dataList = self.model:GetDataList(scope)
    self.CtrlVarSeatID = dataList and #dataList[type] or 1
    self.define.CanAdditem = valTypeConf.group and (valTypeConf.fun or valTypeConf.Def ~= nil and true) or false
    local frame = getglobal("DeveloperEditTriggerVarLibMask2")
    if frame then
      frame:Show()
    end
    self.view:ShowEditFrameCloseBtn(2)
    if valTypeConf.group then
      self.view:OpenVarEditFrameInputSlide(newinfo)
    else
      self.view:OpenVarEditFrame(newinfo)
    end
  else
    scope = scope and scope or self.model:GetCurrTabType()
    local sTitle = scope == 1 and GetS(15000) or GetS(15001)
    ShowGameTips(sTitle .. GetS(12025))
  end
  self.view:UpdateCloudVarTitle(scope)
end

function DeveloperEditTriggerVarLibCtrl:GetScopeTypeVarGrop(scope, vtype)
  local info = self.model:GetDataList(scope, vtype)
  return info
end

function DeveloperEditTriggerVarLibCtrl:GetScopeTypeVar(id)
  local libvar = self.model:GetDataByVarid(id)
  return libvar
end

function DeveloperEditTriggerVarLibCtrl:CreateNewAddVarName(namehead)
  local varName, varName2
  namehead = namehead or GetS(15005)
  local tabType = self.model:GetCurrTabType()
  local newnameid = self.model:CalcNewNameID(tabType, self.CtrlVarType) or 1
  repeat
    varName = namehead .. string.format("%02d", newnameid)
    newnameid = newnameid + 1
  until not self.model:IsSameName(tabType, self.CtrlVarType, varName)
  if self.CtrlVarType == 25 then
    varName2 = "rank_" .. os.time()
  elseif self.CtrlVarType == 26 then
    varName2 = "datalist_" .. os.time()
  end
  return varName, varName2
end

function DeveloperEditTriggerVarLibCtrl:NewBoxCloseClicked()
  local selTab = self.model:GetCurrTabType()
  self.view:ShowNewVarBox(self.IsNewVar)
end

function DeveloperEditTriggerVarLibCtrl:SelectTypeBtnClicked()
  local scope = self.model:GetCurrTabType()
  self.view:ShowVarListBox(self.model.data.varsType, scope, self.model:GetModUUID())
end

function DeveloperEditTriggerVarLibCtrl:GetModObjMultiLangName(object)
  if object.MultiLangName ~= "" then
    local obj = JSON:decode(object.MultiLangName)
    if obj and obj.originalID then
      return obj.textList[tostring(obj.originalID)]
    end
  end
  return ""
end

function DeveloperEditTriggerVarLibCtrl:GetSelectItemName(currid, typeID, hasdefault)
  local vname = ""
  local def
  local type = ""
  local modpacketid = self.model:GetModUUID()
  local PluginAllocate = SSMgrResource:GetPluginAllocate()
  if currid and tonumber(currid) and tonumber(currid) > 0 then
    if ModEditorMgr and modpacketid ~= "" then
      if typeID == 8 or typeID == 20 then
        if PluginAllocate then
          currid = PluginAllocate:TransfomOrigin2Current(self.model:GetModUUID(), "block", currid, true)
        end
        type = "block"
        def = ModEditorMgr:getBlockDefById(currid)
      elseif typeID == 9 or typeID == 21 then
        if PluginAllocate then
          currid = PluginAllocate:TransfomOrigin2Current(self.model:GetModUUID(), "item", currid, true)
        end
        type = "item"
        def = ModEditorMgr:getItemDefById(currid)
      elseif typeID == 11 or typeID == 24 then
        if PluginAllocate then
          currid = PluginAllocate:TransfomOrigin2Current(self.model:GetModUUID(), "actor", currid, true)
        end
        type = "actor"
        def = ModEditorMgr:getMonsterDefById(currid)
        def = def or ItemDefCsv:get(currid)
      end
      if def then
        local name = self:GetModObjMultiLangName(def)
        if name and name ~= "" then
          def.Name = name
        end
      end
    end
    if def == nil then
      if typeID == 8 or typeID == 20 then
        if PluginAllocate then
          currid = PluginAllocate:TransfomOrigin2Current(self.model:GetModUUID(), "block", currid, true)
        end
        type = "block"
        def = BlockDefCsv:get(currid)
        local name = self:GetModObjMultiLangName(def)
        if name and name ~= "" then
          def.Name = name
        end
      elseif typeID == 9 or typeID == 21 then
        if PluginAllocate then
          currid = PluginAllocate:TransfomOrigin2Current(self.model:GetModUUID(), "item", currid, true)
        end
        type = "item"
        def = ItemDefCsv:get(currid)
      elseif typeID == 11 or typeID == 22 then
        if PluginAllocate then
          currid = PluginAllocate:TransfomOrigin2Current(self.model:GetModUUID(), "actor", currid, true)
        end
        type = "actor"
        def = MonsterCsv:get(currid)
      elseif typeID == 14 or typeID == 24 then
        type = "particle"
        def = DefMgr:getParticleDef(currid)
      end
    end
  end
  if def then
    vname = def.Name
  elseif hasdefault then
    vname = GetS(15013)
  end
  return vname, type
end

function DeveloperEditTriggerVarLibCtrl:DefSelectBtnClicked()
  local typeID = self.model.newVarData.type
  local cell = this:GetParentFrame()
  
  local function callback(info)
    local currid = tonumber(info)
    local vname, type = self:GetSelectItemName(currid, typeID)
    local btn = self.view:GetChild("MenuBtn", cell)
    if btn and btn:IsShown() then
      local index = btn:GetClientID()
      local varinfo = self.model.data.varsType[typeID]
      if varinfo.group then
        self.model.newVarData.value[index] = currid
      end
    end
    self.view:EditSelectItemInputFrameReset(cell, currid or 0, vname, type)
  end
  
  local valTypeConf = self.model.data.varsType[typeID]
  if valTypeConf.fun then
    local param = {}
    local useLibrary = valTypeConf.fun
    param.useLibrary = useLibrary
    param.callback = callback
    if useLibrary and useLibrary == 7 then
      GetInst("MiniUIManager"):OpenUI("SpecialEffectFrame", "miniui/miniworld/ugc_specialeffect", "SpecialEffectFrameAutoGen", param)
    else
      local sstype = self.model:GetIncomingParam().sstype or nil
      if sstype then
        param.sstype = {
          modpacketid = sstype.modpacketid or "",
          modlib = sstype.name ~= "game"
        }
      else
        param.sstype = {modpacketid = "", modlib = false}
      end
      GetInst("MiniUIManager"):OpenUI("ResourceSelectorFrame", "miniui/miniworld/ugc_resourceselector", "ResourceSelectorFrameAutoGen", param)
    end
  end
end

function DeveloperEditTriggerVarLibCtrl:VarListTypeBtnClicked()
  local typeID = this:GetClientID()
  if typeID == 25 then
    local val = self.model:CheckDatalistName(typeID)
    if val == 0 then
      self:createVar(typeID)
    else
      local str = string.gsub(GetS(15023), "@1", self.model.def.datacfg.datalist[typeID])
      ShowGameTips(str, 3)
    end
  elseif typeID == 26 then
    local val = self.model:CheckDatalistName(typeID)
    if val == 0 then
      self:createVar(typeID)
    else
      local str = string.gsub(GetS(15024), "@1", self.model.def.datacfg.datalist[typeID])
      ShowGameTips(str, 3)
    end
  else
    self:createVar(typeID)
  end
end

function DeveloperEditTriggerVarLibCtrl:createVar(typeID)
  self.model.newVarData.type = typeID
  local varinfo = self.model.data.varsType[typeID]
  self.CtrlVarType = varinfo.ID
  local varname, rankname = self:CreateNewAddVarName(varinfo.Name)
  local typename = DefMgr:getTriggerParamDef(self.model.data.varsType[typeID].NameID).Desc
  if varinfo then
    self.IsNewVar = true
    local curtab = self.model:GetCurrTabType()
    self:UpdateSwitchCloub()
    local newinfo = {
      curtab = curtab,
      name = varname,
      type = typename,
      value = varinfo.group == 1 and {} or varinfo.Def,
      fun = varinfo.fun,
      vartype = typeID,
      iscloud = false,
      showcloud = self.ShowCloub
    }
    if newinfo.fun then
      newinfo.itemname = ""
      newinfo.itemtype = typename
      newinfo.value = varinfo.group == 1 and {} or nil
    end
    if rankname then
      newinfo.value = rankname
    end
    self.model.newVarData.iscloud = false
    self.model.newVarData.value = newinfo.value
    local varIdx = self:NewVarConfirmBtn_OnClick(newinfo)
    local dataList = self.model:GetDataList(curtab)
    self.CtrlVarSeatID = dataList[typeID] and #dataList[typeID] or 1
    self.selItemFuncIdx = self.CtrlVarSeatID
    self.define.CanAdditem = varinfo.group and (varinfo.fun or varinfo.Def ~= nil and true) or false
    if varinfo.group then
      self.view:OpenVarEditFrameInputSlide(newinfo)
    else
      self.view:OpenVarEditFrame(newinfo)
    end
    self:VarListBoxCloseBtnClicked()
    local config = self.model.def.itemcfg
    local typeList = self.model:GetTotalType(curtab)
    self.view:SetIsExpanMenu(config, curtab, dataList, typeList, typeID, true)
    self.view:SetSelectFrameById(curtab, typeID, varIdx, dataList, config)
  end
end

function DeveloperEditTriggerVarLibCtrl:VarListBoxCloseBtnClicked()
  self.view.varTypeListBox:Hide()
end

function DeveloperEditTriggerVarLibCtrl:NewVarConfirmBtn_OnClick(newinfo)
  if not (newinfo and newinfo.name) or newinfo.name == "" then
    return
  end
  local varType = self.model.newVarData.type
  self.model.newVarData.name = newinfo.name
  if CheckFilterString(self.model.newVarData.name) then
    return
  end
  local defInfo = self.model.data.varsType[varType]
  local isgroup = defInfo.group == 1
  if defInfo.ValType == 2 then
    local textVal = newinfo.value
    if textVal == "" then
      isgroup = false
    else
      isgroup = true
    end
    self.model.newVarData.value = isgroup and textVal or tonumber(defInfo.Def)
  elseif defInfo.ValType == 3 then
    local textVal = newinfo.value
    self.model.newVarData.value = isgroup and textVal or tostring(textVal)
    if not isgroup and CheckFilterString(self.model.newVarData.value) then
      return
    end
  elseif defInfo.ValType == 4 then
    local textVal = newinfo.value
    self.model.newVarData.value = isgroup and textVal or newinfo.value
  elseif defInfo.fun ~= nil then
    local textVal = newinfo.value
    self.model.newVarData.value = isgroup and textVal or tonumber(textVal)
  elseif defInfo.ValType == 1 then
  elseif defInfo.ValType == 5 then
    self.model.newVarData.value = newinfo.value
  end
  local tempNewVar = {}
  tempNewVar.name = self.model.newVarData.name
  tempNewVar.def = self.model.newVarData.value
  local tabType = self.model:GetCurrTabType()
  local varSeat
  if not self.IsNewVar then
    varSeat = self.CtrlVarSeatID
  end
  if self.model:IsSameName(tabType, varType, tempNewVar.name, varSeat) then
    ShowGameTips(GetS(15015))
    return
  end
  tempNewVar.iscloud = self.model.newVarData.iscloud
  if self.IsNewVar then
    local id = self.model:GensVarIdx(tabType, varType)
    tempNewVar.id = id
    self.model.newVarData.id = id
  else
    tempNewVar.id = self.model.newVarData.id
  end
  if self.IsNewVar then
    self.model:AddVarToLib(tabType, varType, tempNewVar)
  else
    self.model:EditVarToLib(tabType, varType, tempNewVar, self.CtrlVarSeatID)
  end
  self.view:UpdateTab(tabType)
  self:RefreshItemList()
  if defInfo.ValType == 3 then
    local libvarid = tempNewVar.id
    local defstr = tempNewVar.def
    if libvarid then
      if type(defstr) == "string" then
        if ScriptSupportReport and ScriptSupportReport.SyncLibvarSetString then
          ScriptSupportReport:SyncLibvarSetString(libvarid, defstr)
        end
      elseif isgroup and type(defstr) == "table" and 0 < #defstr then
        local newStr = defstr[1]
        for i = 2, #defstr do
          if 0 < #defstr[i] then
            newStr = newStr .. ";" .. defstr[i]
          end
        end
        if ScriptSupportReport and ScriptSupportReport.SyncLibvarSetString then
          ScriptSupportReport:SyncLibvarSetString(libvarid, newStr)
        end
      end
    end
  end
  return tempNewVar.id
end

function DeveloperEditTriggerVarLibCtrl:NewVarCloudSwitchBtn_OnClick()
  local canNewCVar = self.model:IsCanNewCloudVar()
  self.view:UpdateCloudSwitch(this, canNewCVar)
  local tick = self.view:GetChild("Tick", this)
  if tick then
    self.model.newVarData.iscloud = tick:IsShown()
  end
end

function DeveloperEditTriggerVarLibCtrl:NewVarCloudSwitchText_OnClick()
  self.view:ShowCloudTips()
end

function DeveloperEditTriggerVarLibCtrl:NewVarBox_OnClick()
end

function DeveloperEditTriggerVarLibCtrl:VarEditHelpBtnClicked()
  local param = {}
  param.titleStr = GenerateUBBStr(GetS(19990))
  param.contentStr = GenerateUBBStr(GetS(19991))
  GetInst("MiniUIManager"):OpenUI("ExplainFrame", "miniui/miniworld/ugc_explain", "ExplainFrameAutoGen", param)
end

function DeveloperEditTriggerVarLibCtrl:EditItemInputResetBtnClicked()
  local farme = this:GetParentFrame()
  local varType = self.model.newVarData.type
  local defInfo = self.model.data.varsType[varType]
  if defInfo and defInfo.fun then
    self.view:EditSelectItemInputFrameReset(farme, 0)
  else
    self.view:EditItemInputItemFrameReset(farme, defInfo.Def, varType)
  end
end

function DeveloperEditTriggerVarLibCtrl:EditItemSelectBoolBtnClicked()
  local farme = this:GetParentFrame()
  local point = self.view:GetChild("Point", this)
  if not point then
    return
  end
  local posx = point:GetAnchorOffsetX()
  self.view:EditBoolenItemFrameReset(farme, posx < 10 and true or false)
  local typeID = self.model.newVarData.type
  local varinfo = self.model.data.varsType[typeID]
  if varinfo.group then
    local btn = self.view:GetChild("MenuBtn", farme)
    if btn and btn:IsShown() then
      local index = btn:GetClientID()
      posx = point:GetAnchorOffsetX()
      self.model.newVarData.value[index] = 10 < posx and true or false
    end
  end
end

function DeveloperEditTriggerVarLibCtrl:EditFrameClicked()
end

function DeveloperEditTriggerVarLibCtrl:EditItemGroupCellMenuBtnClicked()
  local itemname = this:GetName()
  self.view:ShowGroupItemMenu(itemname)
  self.define.GIEditIx = this:GetClientID()
end

function DeveloperEditTriggerVarLibCtrl:GroupItemAddValue()
  self.view:HideGroupItemMenu()
  local typeID = self.model.newVarData.type
  local definfo = self.model.data.varsType[typeID]
  local tabType = self.model:GetCurrTabType()
  self.model:AddGroupItemValue(definfo.Def, self.define.GIEditIx)
  local varInfo3 = self.model:GetDataList(tabType, self.CtrlVarType, self.CtrlVarSeatID)
  self.model.newVarData.value = varInfo3.def
  local newinfo = self.view:GetEditValue()
  if newinfo and newinfo.name ~= "" then
    self.model.newVarData.name = newinfo.name
    varInfo3.name = newinfo.name
  end
  local typename = DefMgr:getTriggerParamDef(definfo.NameID).Desc
  local newinfo = {
    curtab = tabType,
    name = varInfo3.name,
    type = typename,
    value = varInfo3.def,
    fun = definfo.fun,
    vartype = self.CtrlVarType,
    iscloud = self.model.newVarData.iscloud,
    showcloud = self.ShowCloub
  }
  self.define.CanAdditem = definfo.group and (definfo.fun or definfo.Def ~= nil and true) or false
  self.view:OpenVarEditFrameInputSlide(newinfo, nil, self.define.GIEditIx)
  self.define.GIEditIx = 0
end

function DeveloperEditTriggerVarLibCtrl:GroupItemDeleteValue()
  self.view:HideGroupItemMenu()
  self.model:RemoveGroupValueByIndex(self.define.GIEditIx)
  local typeID = self.model.newVarData.type
  local definfo = self.model.data.varsType[typeID]
  local tabType = self.model:GetCurrTabType()
  local varInfo3 = self.model:GetDataList(tabType, self.CtrlVarType, self.CtrlVarSeatID)
  self.model.newVarData.value = varInfo3.def
  local newinfo = self.view:GetEditValue()
  if newinfo and newinfo.name ~= "" then
    self.model.newVarData.name = newinfo.name
    varInfo3.name = newinfo.name
  end
  local typename = DefMgr:getTriggerParamDef(definfo.NameID).Desc
  local newinfo = {
    curtab = tabType,
    name = varInfo3.name,
    type = typename,
    value = varInfo3.def,
    fun = definfo.fun,
    vartype = self.CtrlVarType,
    iscloud = self.model.newVarData.iscloud,
    showcloud = self.ShowCloub
  }
  self.define.CanAdditem = definfo.group and (definfo.fun or definfo.Def ~= nil and true) or false
  self.view:OpenVarEditFrameInputSlide(newinfo, nil, self.define.GIEditIx)
  self.define.GIEditIx = 0
end

function DeveloperEditTriggerVarLibCtrl:GroupItemCopyValue()
  self.view:HideGroupItemMenu()
  local typeID = self.model.newVarData.type
  local definfo = self.model.data.varsType[typeID]
  local tabType = self.model:GetCurrTabType()
  local value = self.model.newVarData.value[self.define.GIEditIx]
  self.model:AddGroupItemValue(value, nil)
  local varInfo3 = self.model:GetDataList(tabType, self.CtrlVarType, self.CtrlVarSeatID)
  self.model.newVarData.value = varInfo3.def
  local newinfo = self.view:GetEditValue()
  if newinfo and newinfo.name ~= "" then
    self.model.newVarData.name = newinfo.name
    varInfo3.name = newinfo.name
  end
  local typename = DefMgr:getTriggerParamDef(definfo.NameID).Desc
  local newinfo = {
    curtab = tabType,
    name = varInfo3.name,
    type = typename,
    value = varInfo3.def,
    fun = definfo.fun,
    vartype = self.CtrlVarType,
    iscloud = self.model.newVarData.iscloud,
    showcloud = self.ShowCloub
  }
  self.define.CanAdditem = definfo.group and (definfo.fun or definfo.Def ~= nil and true) or false
  self.view:OpenVarEditFrameInputSlide(newinfo, nil, self.define.GIEditIx)
  self.define.GIEditIx = 0
end

function DeveloperEditTriggerVarLibCtrl:OnScrollPosition()
end

function DeveloperEditTriggerVarLibCtrl:OptionNameEditBoxFocusLost()
  local farme = this:GetParentFrame()
  local editbox = self.view:GetChild("NameEdit", farme)
  if editbox then
    local str = editbox:GetText()
    editbox:SetText(str)
    local btn = self.view:GetChild("MenuBtn", farme)
    if btn and btn:IsShown() then
      local index = btn:GetClientID()
      local typeID = self.model.newVarData.type
      local varinfo = self.model.data.varsType[typeID]
      if varinfo.group then
        if type(varinfo.Def) == "number" then
          local num = tonumber(str) or 0
          self.model.newVarData.value[index] = num
          editbox:SetText(tostring(num))
        else
          self.model.newVarData.value[index] = str
        end
      end
    else
      local typeID = self.model.newVarData.type
      local varinfo = self.model.data.varsType[typeID]
      if type(varinfo.Def) == "number" then
        local num = tonumber(str) or 0
        self.model.newVarData.value = num
        editbox:SetText(tostring(num))
      else
        if typeID == 25 or typeID == 26 then
          local var = self.model:CheckDatalistName(typeID, str, 0)
          if var ~= 0 or str == "" then
            ShowGameTips(GetS(15025), 3)
            editbox:SetText(self.model.newVarData.value)
            return
          end
        end
        self.model.newVarData.value = str
        editbox:SetText(str)
      end
    end
  end
end

function DeveloperEditTriggerVarLibCtrl:OptionNameEditBoxTextSet()
  local farme = this:GetParentFrame()
  local editbox = self.view:GetChild("NameEdit", farme)
  if editbox then
    local str = editbox:GetText()
    editbox:SetText(str)
    local btn = self.view:GetChild("MenuBtn", farme)
    if btn and btn:IsShown() then
      local index = btn:GetClientID()
      local typeID = self.model.newVarData.type
      local varinfo = self.model.data.varsType[typeID]
      if varinfo.group then
        if type(varinfo.Def) == "number" then
          local num = tonumber(str) or 0
          self.model.newVarData.value[index] = num
        else
          self.model.newVarData.value[index] = str
        end
      end
    else
      local typeID = self.model.newVarData.type
      local varinfo = self.model.data.varsType[typeID]
      if type(varinfo.Def) == "number" then
        local num = tonumber(str) or 0
        self.model.newVarData.value = num
        editbox:SetText(tostring(num))
      else
        if typeID == 25 or typeID == 26 then
          local var = self.model:CheckDatalistName(typeID, str, 0)
          if var ~= 0 or str == "" then
            ShowGameTips(GetS(15025), 3)
            editbox:SetText(self.model.newVarData.value)
            return
          end
        end
        self.model.newVarData.value = str
        editbox:SetText(str)
      end
    end
  end
end

function DeveloperEditTriggerVarLibCtrl:OptionNameEditBoxEnterPressed()
  self:OptionNameEditBoxFocusLost()
end

function DeveloperEditTriggerVarLibCtrl:UpdateSwitchCloub()
  self.ShowCloub = self.model:GetCurrTabType() ~= 1 and IsPlayerArchiveEditable() and GetCurWorldRuleOptionVal(48) == 1 and true or false
  local modpacketid = self.model:GetModUUID()
  if modpacketid and modpacketid ~= "" then
    self.ShowCloub = false
  end
end

function DeveloperEditTriggerVarLibCtrl:InputSlideListUpdateCellInfo(tableview, idx)
  local clientId = idx + 1
  local cell, uiIndex
  local shwoClub = self.ShowCloub
  local cellname = ""
  local icount = not self.model.newVarData.value and 0 or #self.model.newVarData.value
  icount = (shwoClub and 4 or 3) + icount
  if clientId == 1 then
    cell, uiIndex = tableview:dequeueCell(0, "EditItemSelectTemplate")
    if not cell then
      cell = UIFrameMgr:CreateFrameByTemplate("Frame", "DeveloperTriggerVarEditInputSlideListCell" .. uiIndex, "EditItemSelectTemplate", "DeveloperTriggerVarEditInputSlideList")
    end
  elseif clientId == 2 then
    cell, uiIndex = tableview:dequeueCell(0, "EditItemInputNameTemplate")
    if not cell then
      cell = UIFrameMgr:CreateFrameByTemplate("Frame", "DeveloperTriggerVarEditInputSlideListCell" .. uiIndex, "EditItemInputNameTemplate", "DeveloperTriggerVarEditInputSlideList")
    end
  elseif clientId == 3 and shwoClub then
    cell, uiIndex = tableview:dequeueCell(0, "CloudSwitchTemplate")
    if not cell then
      cell = UIFrameMgr:CreateFrameByTemplate("Frame", "DeveloperTriggerVarEditInputSlideListCell" .. uiIndex, "CloudSwitchTemplate", "DeveloperTriggerVarEditInputSlideList")
    end
  elseif clientId == icount and not self.define.CanAdditem then
    cell, uiIndex = tableview:dequeueCell(0, "EditItemInputResetTemplate")
    cell = cell or UIFrameMgr:CreateFrameByTemplate("Frame", "DeveloperTriggerVarEditInputSlideListCell" .. uiIndex, "EditItemInputResetTemplate", "DeveloperTriggerVarEditInputSlideList")
    self.view:GetChild("Key", cell):SetText(GetS(15006))
    self.view:GetChild("MenuBtn", cell):Hide()
    self.view:GetChild("ValueReset", cell):Hide()
    self.view:EditItemInputItemFrameReset(cell, nil)
    cell:Show()
    return cell
  end
  if not cell then
    local typeID = self.model.newVarData.type
    local varinfo = self.model.data.varsType[typeID]
    if varinfo.fun then
      cellname = "EditItemGroupCellTemplate"
      cell, uiIndex = tableview:dequeueCell(0, "EditItemGroupCellTemplate")
      if not cell then
        cell = UIFrameMgr:CreateFrameByTemplate("Frame", "DeveloperTriggerVarEditInputSlideListCell" .. uiIndex, "EditItemGroupCellTemplate", "DeveloperTriggerVarEditInputSlideList")
      end
    elseif varinfo.Def ~= nil then
      if type(varinfo.Def) == "boolean" then
        cellname = "EditItemGroupBoolCellTemplate"
        cell, uiIndex = tableview:dequeueCell(0, "EditItemGroupBoolCellTemplate")
        if not cell then
          cell = UIFrameMgr:CreateFrameByTemplate("Frame", "DeveloperTriggerVarEditInputSlideListCell" .. uiIndex, "EditItemGroupBoolCellTemplate", "DeveloperTriggerVarEditInputSlideList")
        end
      else
        cellname = "EditItemInputResetTemplate"
        cell, uiIndex = tableview:dequeueCell(0, "EditItemInputResetTemplate")
        if not cell then
          cell = UIFrameMgr:CreateFrameByTemplate("Frame", "DeveloperTriggerVarEditInputSlideListCell" .. uiIndex, "EditItemInputResetTemplate", "DeveloperTriggerVarEditInputSlideList")
        end
      end
    else
      cellname = "EditItemInputResetTemplate"
      cell, uiIndex = tableview:dequeueCell(0, "EditItemInputResetTemplate")
      cell = cell or UIFrameMgr:CreateFrameByTemplate("Frame", "DeveloperTriggerVarEditInputSlideListCell" .. uiIndex, "EditItemInputResetTemplate", "DeveloperTriggerVarEditInputSlideList")
    end
  end
  cell:Show()
  self.view:updateInputSlideListCell(cell, clientId, shwoClub, cellname)
  return cell
end

function DeveloperEditTriggerVarLibCtrl:InputSlideListGetCellCount(tableview)
  local shwoClub = self.ShowCloub
  local icount = not self.model.newVarData.value and 0 or #self.model.newVarData.value
  if not self.define.CanAdditem then
    return (shwoClub and 4 or 3) + icount
  end
  return (shwoClub and 3 or 2) + icount
end

function DeveloperEditTriggerVarLibCtrl:InputSlideListGetCellSize(tableview, idx)
  return 0, 19, 524, 42
end

function DeveloperEditTriggerVarLibCtrl:InputSlideListRecycleCell(tableview, cell)
  if not cell then
    return
  end
  cell:Hide()
end

function DeveloperTriggerVarEditInputSlideList_tableCellAtIndex(tableview, idx)
  return GetInst("UIManager"):GetCtrl("DeveloperEditTriggerVarLib"):InputSlideListUpdateCellInfo(tableview, idx)
end

function DeveloperTriggerVarEditInputSlideList_numberOfCellsInTableView(tableview)
  return GetInst("UIManager"):GetCtrl("DeveloperEditTriggerVarLib"):InputSlideListGetCellCount(tableview)
end

function DeveloperTriggerVarEditInputSlideList_tableCellSizeForIndex(tableview, idx)
  return GetInst("UIManager"):GetCtrl("DeveloperEditTriggerVarLib"):InputSlideListGetCellSize(tableview, idx)
end

function DeveloperTriggerVarEditInputSlideList_tableCellWillRecycle(tableview, cell)
  return GetInst("UIManager"):GetCtrl("DeveloperEditTriggerVarLib"):InputSlideListRecycleCell(tableview, cell)
end
