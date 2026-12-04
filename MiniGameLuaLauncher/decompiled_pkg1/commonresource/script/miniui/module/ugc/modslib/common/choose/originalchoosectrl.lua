local OriginalChooseCtrl = ClassEx("OriginalChooseCtrl", ClassList.UIBaseCtrl)

function OriginalChooseCtrl:Create(param)
  return ClassList.OriginalChooseCtrl.new(param)
end

function OriginalChooseCtrl:Init(param)
  self.super:Init(param)
end

function OriginalChooseCtrl:Start()
  self.super:Start()
  local param = self.model:GetIncomingParam()
  self.view:UpdateTitle(param.type)
  self:SetChooseOriginalFrameTab(true)
end

function OriginalChooseCtrl:RegisterUIEvents()
  local miniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  if miniUIEventDispatcher then
    miniUIEventDispatcher:addEventListener(self.view.closeBtn, UIEventType_Click, function(obj, context)
      self:CloseBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.okBtn, UIEventType_Click, function(obj, context)
      self:OKBtnOnClick()
    end)
    miniUIEventDispatcher:addEventListener(self.view.deleteBtn, UIEventType_Click, function(obj, context)
      self:DeleteBtnClick(obj)
    end)
    miniUIEventDispatcher:addEventListener(self.view.confirmDelBtn, UIEventType_Click, function(obj, context)
      self:ConfirmDeleteBtnClick()
    end)
    miniUIEventDispatcher:addEventListener(self.view.frameBackBtn, UIEventType_Click, function(obj, context)
      local listControl = self.view.mainFrame:getController("list")
      self:ClearSelection()
      if listControl then
        listControl:setSelectedIndex(1)
      end
    end)
    GetInst("MiniUIComponents"):setCallback(self.view.tableList, "GList.itemRenderer", function(comp, idx, obj)
      self:UpdateTableItem(idx, obj)
    end)
    miniUIEventDispatcher:addEventListener(self.view.tableList, UIEventType_ClickItem, function(obj, context)
      local index = self.view.tableList:getSelectedIndex()
      self.model:SetCurTabIndex(index)
      self:UpdateEditorOriginalBox(index)
    end)
    GetInst("MiniUIComponents"):setCallback(self.view.originList, "GList.itemRenderer", function(comp, idx, obj)
      self:UpdateOriginalItem(idx, obj)
    end)
    miniUIEventDispatcher:addEventListener(self.view.originList, UIEventType_ClickItem, function(obj, context)
      local index = self.view.originList:getSelectedIndex()
      self:OriginalItemClicked(index)
    end)
    GetInst("MiniUIComponents"):setCallback(self.view.classList, "GList.itemRenderer", function(comp, idx, obj)
      self:UpdateClassItem(idx, obj)
    end)
    miniUIEventDispatcher:addEventListener(self.view.classList, UIEventType_ClickItem, function(obj, context)
      local index = self.view.classList:getSelectedIndex()
      self.model:SetCurClassIndex(index)
      self:UpdateFrameList(index)
    end)
    GetInst("MiniUIComponents"):setCallback(self.view.frameList, "GList.itemRenderer", function(comp, idx, obj)
      self:UpdateFrameItem(idx, obj)
    end)
    miniUIEventDispatcher:addEventListener(self.view.frameList, UIEventType_ClickItem, function(obj, context)
      local index = self.view.frameList:getSelectedIndex()
      self:FrameItemClicked(index, context)
    end)
  end
end

function OriginalChooseCtrl:Refresh()
  self.super:Refresh()
end

function OriginalChooseCtrl:Reset()
  self.super:Reset()
end

function OriginalChooseCtrl:OnRemove()
end

function OriginalChooseCtrl:FGUIHandleEvent(eventName)
end

function OriginalChooseCtrl:CloseBtnClicked()
  GetInst("MiniUIManager"):CloseUI("OriginalChooseAutoGen")
end

function OriginalChooseCtrl:OnCurEditorUICallBack(...)
  local param = self.model:GetIncomingParam()
  if param and param.callback then
    param.callback(...)
  end
end

function OriginalChooseCtrl:OnCurEditorUICallBack_Feature_Add(...)
  local param = self.model:GetIncomingParam()
  if param and param.callback then
    param.callback(...)
  else
    OnCurEditorUICallBack_Feature_Add(...)
  end
end

function OriginalChooseCtrl:OKBtnOnClick()
  local param = self.model:GetIncomingParam()
  local ChooseOriginalType = param.type
  if ChooseOriginalType == "blockmodel" then
    local filename = self.model:GetOkStr()
    if filename ~= "" then
      local modelType = self.model:GetOkId()
      if modelType >= FULLY_BLOCK_MODEL then
        modelType = "fullycustommodel"
      elseif modelType >= IMPORT_BLOCK_MODEL and modelType <= IMPORT_MODEL_MAX then
        modelType = "importcustommodel"
      else
        modelType = "custommodel"
      end
      self:OnCurEditorUICallBack("blockmodel", filename, modelType)
    else
      local id = self.model:GetOkId()
      if id == 0 then
        ShowGameTips(GetS(4880))
        return
      end
      local def = BlockDefCsv:get(id, false)
      if not def then
        return
      end
      self:OnCurEditorUICallBack("blockmodel", def.ID)
    end
  elseif ChooseOriginalType == "itemmodel" or ChooseOriginalType == "actormodel" then
    local filename = self.model:GetOkStr()
    if filename and filename ~= "" then
      local modelType = self.model:GetOkId()
      if modelType >= FULLY_BLOCK_MODEL then
        modelType = "fullycustommodel"
      elseif modelType >= IMPORT_BLOCK_MODEL and modelType <= IMPORT_MODEL_MAX then
        modelType = "importcustommodel"
      else
        modelType = "custommodel"
      end
      if ChooseOriginalType == "itemmodel" then
        local resClass = RES_MODEL_CLASS
        if CurEditorType == 4 then
          resClass = EQUIP_MODEL_CLASS
          local index = self.model:GetOkId()
          local OfficialEquipInfo = GetInst("ModsLibEditorItemPartMgr"):GetOfficialEquipInfoByIndex(index)
          if OfficialEquipInfo then
            modelType = OfficialEquipInfo.model
          end
        end
        if GetInst("MiniUIManager"):IsShown("EditorItemPartAutoGen") then
          GetInst("MiniUIManager"):GetCtrl("EditorItemPart"):SelectModeOnCallback(0, filename, modelType, resClass)
        else
          self:OnCurEditorUICallBack("itemmodel", filename, modelType)
        end
      elseif ChooseOriginalType == "actormodel" then
        self:OnCurEditorUICallBack("actormodel", filename, modelType)
      end
    else
      local id = self.model:GetOkId()
      if id == 0 then
        ShowGameTips(GetS(4880))
        return
      end
      if GetInst("MiniUIManager"):IsShown("EditorItemPartAutoGen") then
        GetInst("MiniUIManager"):GetCtrl("EditorItemPart"):SelectModeOnCallback(id)
        GetInst("MiniUIManager"):CloseUI("OriginalChooseAutoGen")
        return
      end
      local def
      if ChooseOriginalType == "itemmodel" then
        def = ModEditorMgr:getModModelDef(id)
        if not def then
          return
        end
        self:OnCurEditorUICallBack("itemmodel", def)
      elseif CurEditorType == MONSTER_HORSE_MODEL then
        local val = 700000 + id
        self:OnCurEditorUICallBack("actormodel", val)
      elseif CurEditorType == 4 then
        local val = 30000 + id
        self:OnCurEditorUICallBack("actormodel", val)
      else
        local val = 0
        if CurEditorType == 3 then
          local roleId = Genius_Helper:GetOldRoleID(id)
          if 0 < roleId then
            local def = DefMgr:getRoleDef(roleId)
            if not def then
              return
            end
            val = 10000 + def.Model
          else
            def = RoleSkinCsv:get(id)
            if not def then
              return
            end
            val = 20000 + def.ID
          end
        else
          def = ModEditorMgr:getModModelDef(id)
          val = def.RelevantID
          if CurEditorType == 2 then
            val = 10000 + def.RelevantID
          end
        end
        self:OnCurEditorUICallBack("actormodel", val)
      end
    end
  elseif ChooseOriginalType == "dropitem" or ChooseOriginalType == "craftresult" or ChooseOriginalType == "craftmaterial" or ChooseOriginalType == "craft_tool" or ChooseOriginalType == "furnaceresult" or ChooseOriginalType == "furnacematerial" or ChooseOriginalType == "StoreItem" or ChooseOriginalType == "StoreAddItem" or ChooseOriginalType == "PackAddItem" then
    local id = self.model:GetOkId()
    if id == 0 then
      ShowGameTips(GetS(4880))
      return
    end
    local def = ModEditorMgr:getItemDefById(id) or ModEditorMgr:getBlockItemDefById(id) or ItemDefCsv:get(id)
    if not def then
      return
    end
    self:OnCurEditorUICallBack(ChooseOriginalType, id)
  elseif ChooseOriginalType == "projectilemodel" then
    local id = self.model:GetOkId()
    if id == 0 then
      ShowGameTips(GetS(4880))
      return
    end
    local def = ModEditorMgr:getModModelDef(id)
    if not def then
      return
    end
    self:OnCurEditorUICallBack("projectilemodel", def.RelevantID)
  elseif ChooseOriginalType == "projectile" or ChooseOriginalType == "bullet" then
    local id = self.model:GetOkId()
    if id == 0 then
      ShowGameTips(GetS(4880))
      return
    end
    local def = ModEditorMgr:getItemDefById(id)
    if def == nil then
      def = ItemDefCsv:get(id)
    end
    if not def then
      return
    end
    self:OnCurEditorUICallBack(ChooseOriginalType, def.ID)
  elseif ChooseOriginalType == "atkbuff" then
    local id = self.model:GetOkId()
    if id == 0 then
      ShowGameTips(GetS(4880))
      return
    end
    self:OnCurEditorUICallBack(ChooseOriginalType, id)
  elseif ChooseOriginalType == "featureai" then
    self:OnCurEditorUICallBack_Feature_Add(Current_Edit_AiItem, "actor")
  elseif ChooseOriginalType == "featureitemskill" then
    self:OnCurEditorUICallBack_Feature_Add(Current_Edit_ItemSkill, "item")
  elseif ChooseOriginalType == "ai_block" or ChooseOriginalType == "ai_actor" or ChooseOriginalType == "ai_food" or ChooseOriginalType == "ai_buff" or ChooseOriginalType == "ai_projectile" or ChooseOriginalType == "ai_container" or ChooseOriginalType == "ai_craft" or ChooseOriginalType == "ai_targetblock" or ChooseOriginalType == "ai_useitem" or ChooseOriginalType == "ai_dropitem" then
    if MyModsEditorType == "status" and MyModsEditorCallback then
      MyModsEditorCallback(Current_Edit_AiItem)
    else
      OnCurEditorUICallBack_Feature_SelectIcon(Current_Edit_AiItem)
    end
  elseif ChooseOriginalType == "PlotIcon" then
    Log("LLTODO:CeilOKClick: PlotIcon: CurEditorType = " .. CurEditorType)
    local id = self.model:GetOkId()
    Log("id = " .. id)
    if id == 0 then
      ShowGameTips(GetS(4880))
      return
    end
    local val = id
    if CurEditorType == 1 then
      val = 100000 + id
    elseif CurEditorType == 2 then
      val = 200000 + id
    end
    self:OnCurEditorUICallBack("PlotIcon", val)
  elseif ChooseOriginalType == "PlotInteractID" then
    Log("LLTODO:CeilOKClick: PlotInteractID: CurEditorType = " .. CurEditorType)
    local id = self.model:GetOkId()
    if id == 0 then
      ShowGameTips(GetS(4880))
      return
    end
    Log("id = " .. id)
    self:OnCurEditorUICallBack("PlotInteractID", id)
  elseif ChooseOriginalType == "PlotItemID" then
    Log("LLTODO:CeilOKClick: PlotItemID: CurEditorType = " .. CurEditorType)
    local id = self.model:GetOkId()
    if id == 0 then
      ShowGameTips(GetS(4880))
      return
    end
    Log("id = " .. id)
    self:OnCurEditorUICallBack("PlotItemID", id)
  elseif ChooseOriginalType == "TaskContents_Item" or ChooseOriginalType == "TaskContents_Monster" then
    local id = self.model:GetOkId()
    if id == 0 then
      ShowGameTips(GetS(4880))
      return
    end
    self:OnCurEditorUICallBack(ChooseOriginalType, id)
  elseif ChooseOriginalType == "transferban" or ChooseOriginalType == "transferticket" then
    local id = self.model:GetOkId()
    if id == 0 then
      ShowGameTips(GetS(4880))
      return
    end
    local def = ModMgr:tryGetItemDef(id) or ItemDefCsv:get(id)
    if not def then
      return
    end
    TransferItemSelectCallBack(ChooseOriginalType, id)
  else
    local def, text
    if MyModsEditorType == "block" then
      if not Current_Edit_BlockDef then
        return
      end
      def = ModEditorMgr:getBlockDefById(Current_Edit_BlockDef.ID)
      if def then
        text = GetS(3931)
      end
    elseif MyModsEditorType == "actor" then
      if not Current_Edit_ActorDef then
        return
      end
      def = ModEditorMgr:getMonsterDefById(Current_Edit_ActorDef.ID)
      if def then
        text = GetS(3932)
      end
    elseif MyModsEditorType == "item" then
      if not Current_Edit_ItemDef then
        return
      end
      def = ModEditorMgr:getItemDefById(Current_Edit_ItemDef.ID)
      if def then
        text = GetS(3933)
      end
    elseif MyModsEditorType == "craft" then
      if not Current_Edit_CraftDef then
        return
      end
    elseif MyModsEditorType == "furnace" and not Current_Edit_FurnaceDef then
      return
    end
    if MyModsEditorType == "block" then
      SetSingleEditorFrame("block", Current_Edit_BlockDef)
    elseif MyModsEditorType == "actor" then
      SetSingleEditorFrame("actor", Current_Edit_ActorDef, false)
    elseif MyModsEditorType == "item" then
      SetSingleEditorFrame("item", Current_Edit_ItemDef, false)
    elseif MyModsEditorType == "craft" then
      SetSingleEditorFrame("craft", Current_Edit_CraftDef, false)
    elseif MyModsEditorType == "furnace" then
      SetSingleEditorFrame("furnace", Current_Edit_FurnaceDef, false)
    elseif MyModsEditorType == "plot" then
      if not Current_Edit_NpcPlot then
        return
      end
      SetSingleEditorFrame("plot", Current_Edit_NpcPlot, false)
    end
  end
  GetInst("MiniUIManager"):CloseUI("OriginalChooseAutoGen")
end

function OriginalChooseCtrl:SetChooseOriginalFrameTab(isStart)
  local num = #t_OriginalInfo
  self.view.tableList:setNumItems(num)
  local i = 0
  if not isStart then
    for index, value in ipairs(t_OriginalInfo) do
      if value and value.EditType == CurEditorType then
        i = index - 1
        break
      end
    end
  end
  self:ClearSelection()
  self.view.tableList:setSelectedIndex(i)
  self:UpdateEditorOriginalBox(i)
end

function OriginalChooseCtrl:UpdateTableItem(index, obj)
  index = index + 1
  local param = self.model:GetIncomingParam()
  local ChooseOriginalType = param.type
  local editType = t_OriginalInfo[index].EditType
  if ChooseOriginalType == "itemmodel" or ChooseOriginalType == "actormodel" or ChooseOriginalType == "projectilemodel" then
    if IsAvatarTab(editType) then
      obj:setTitle(GetS(9246))
    elseif ChooseOriginalType == "itemmodel" and 4 <= editType then
      obj:setTitle(GetS(t_EditorTypesId.item[editType]))
    elseif ChooseOriginalType == "actormodel" and (editType == 5 or editType == 6) then
      obj:setTitle(GetS(t_EditorTypesId.actor[editType]))
    else
      obj:setTitle(GetS(t_OriginalInfo[index].t[1].ClassNameID))
    end
  elseif ChooseOriginalType == "dropitem" or ChooseOriginalType == "ai_dropitem" or ChooseOriginalType == "PlotItemID" or ChooseOriginalType == "TaskContents_Item" or ChooseOriginalType == "StoreItem" or ChooseOriginalType == "StoreAddItem" or ChooseOriginalType == "PackAddItem" then
    obj:setTitle(GetS(t_EditorTypesId.dropitem[editType]))
  elseif ChooseOriginalType == "transferticket" or ChooseOriginalType == "transferban" then
    obj:setTitle(GetS(t_EditorTypesId.transfer[editType]))
  elseif ChooseOriginalType == "craftresult" then
    obj:setTitle(GetS(t_EditorTypesId.craftresult[editType]))
  elseif ChooseOriginalType == "craftmaterial" then
    obj:setTitle(GetS(t_EditorTypesId.craftmaterial[editType]))
  elseif ChooseOriginalType == "furnaceresult" then
    obj:setTitle(GetS(t_EditorTypesId.furnaceresult[editType]))
  elseif ChooseOriginalType == "furnacematerial" then
    obj:setTitle(GetS(t_EditorTypesId.furnacematerial[editType]))
  elseif ChooseOriginalType == "projectile" then
    obj:setTitle(GetS(t_EditorTypesId.projectile[editType]))
  elseif ChooseOriginalType == "bullet" then
    obj:setTitle(GetS(t_EditorTypesId.bullet[editType]))
  elseif ChooseOriginalType == "atkbuff" then
    obj:setTitle(GetS(t_OriginalInfo[index].t[1].AtkEffectTypeSID))
  elseif ChooseOriginalType == "featureai" then
    obj:setTitle(GetS(6301))
  elseif ChooseOriginalType == "featureitemskill" then
    if editType == 1 then
      obj:setTitle(GetS(8507))
    elseif editType == 2 then
      obj:setTitle(GetS(8508))
    end
  elseif ChooseOriginalType == "ai_block" then
    obj:setTitle(GetS(t_EditorTypesId.ai_block[editType]))
  elseif ChooseOriginalType == "ai_actor" or ChooseOriginalType == "PlotInteractID" or ChooseOriginalType == "TaskContents_Monster" then
    obj:setTitle(GetS(t_EditorTypesId.ai_actor[editType]))
  elseif ChooseOriginalType == "ai_food" then
    obj:setTitle(GetS(t_EditorTypesId.ai_food[editType]))
  elseif ChooseOriginalType == "ai_buff" then
    obj:setTitle(GetS(t_OriginalInfo[index].t[1].AtkEffectTypeSID))
  elseif ChooseOriginalType == "ai_projectile" then
    obj:setTitle(GetS(t_EditorTypesId.projectile[editType]))
  elseif ChooseOriginalType == "ai_container" then
    obj:setTitle(GetS(t_EditorTypesId.ai_container[editType]))
  elseif ChooseOriginalType == "ai_craft" then
    obj:setTitle(GetS(t_EditorTypesId.ai_craft[editType]))
  elseif ChooseOriginalType == "ai_targetblock" then
    obj:setTitle(GetS(t_EditorTypesId.ai_targetblock[editType]))
  elseif ChooseOriginalType == "ai_useitem" then
    obj:setTitle(GetS(t_EditorTypesId.ai_useitem[editType]))
  elseif ChooseOriginalType == "PlotIcon" then
    Log("plot: 222: PlotIcon:")
    obj:setTitle(GetS(t_EditorTypesId.PlotIcon[editType]))
  elseif ChooseOriginalType == "craft_tool" then
    obj:setTitle(GetS(t_EditorTypesId.craft_tool[editType]))
  elseif MyModsEditorType == "block" then
    obj:setTitle(GetS(t_EditorTypesId.block[editType]))
  elseif MyModsEditorType == "actor" then
    obj:setTitle(GetS(t_EditorTypesId.actor[editType]))
  elseif MyModsEditorType == "item" then
    obj:setTitle(GetS(t_EditorTypesId.item[editType]))
  elseif MyModsEditorType == "craft" then
    obj:setTitle(GetS(t_EditorTypesId.craft[editType]))
  elseif MyModsEditorType == "furnace" then
    obj:setTitle(GetS(t_EditorTypesId.furnace[editType]))
  elseif MyModsEditorType == "plot" then
    obj:setTitle(GetS(11021))
  end
end

function OriginalChooseCtrl:UpdateEditorOriginalBox(index)
  index = index + 1
  CurEditorType = t_OriginalInfo[index].EditType
  local t = GetTable2EditType(CurEditorType)
  if t == nil then
    ShowGameTips(GetS(3758), 3)
    self:CloseBtnClicked()
    return false
  end
  self.model:SetType(t)
  self:ClearSelection()
  local listControl = self.view.mainFrame:getController("list")
  self.view.deleteBtn:setVisible(false)
  self.view.confirmDelBtn:setVisible(false)
  if t == "customblockmodel" or t == "customitemmodel" or t == "customactormodel" or t == "currentmapblockmodel" or t == "currentmapitemmodel" or t == "currentmapactormodel" then
    if (t == "customblockmodel" or t == "currentmapblockmodel") and CurrentEditDef and CurrentEditDef.ID <= 200 and not CurEditorIsCopied then
      ShowGameTips(GetS(4846), 3)
      return false
    end
    listControl:setSelectedIndex(1)
    local model_class = PUBLIC_LIB
    if t == "currentmapblockmodel" or t == "currentmapitemmodel" or t == "currentmapactormodel" then
      model_class = MAP_LIB
    end
    self.model:ClearClassData(model_class)
    local num = ResourceCenter:getResClassNum(model_class)
    local realNum = 0
    for i = 1, num do
      local classInfo = ResourceCenter:getClassInfo(model_class, i - 1)
      if classInfo then
        self.model:AddClassData(classInfo)
        realNum = realNum + 1
      end
    end
    self.model:ClearIndex2Tab()
    self.view.classList:setNumItems(realNum)
  elseif t == "custommodel_equip" then
    listControl:setSelectedIndex(0)
    local OfficialEquipModels = GetInst("ModsLibEditorItemPartMgr"):LoadOfficialEquipModelList()
    local num = #OfficialEquipModels
    self.model:SetOriginalData(OfficialEquipModels)
    self.model:ClearIndex2Tab()
    self.view.originList:setNumItems(num)
  else
    listControl:setSelectedIndex(0)
    local num = #t
    if IsAvatarTab() then
      self.model:ClearSelTab()
      self.view.deleteBtn:setVisible(true)
      num = num + 1
      local sel = self.view.deleteBtn:getController("sel")
      self.view.confirmDelBtn:setVisible(sel:getSelectedIndex() == 1)
    end
    self.model:SetOriginalData(t)
    self.model:ClearIndex2Tab()
    self.view.originList:setNumItems(num)
  end
  self.view.originList:scrollToView(0, false)
  self.view.originList:getScrollPane():setPosY(0)
  return true
end

function OriginalChooseCtrl:UpdateClassItem(i, obj)
  i = i + 1
  local t = self.model:GetType()
  local model_class = self.model:GetModelClass()
  local t_ResModelClass = self.model:GetResModelClass()
  local classInfo = self.model:GetClassData(i)
  if classInfo then
    local t_modelType = {}
    if t == "customblockmodel" or t == "currentmapblockmodel" then
      t_modelType = {
        [BLOCK_MODEL] = true,
        fcm = true,
        icm = true
      }
    elseif t == "customitemmodel" or t == "currentmapitemmodel" then
      t_modelType = {
        [BLOCK_MODEL] = true,
        [WEAPON_MODEL] = true,
        [GUN_MODEL] = true,
        [PROJECTILE_MODEL] = true,
        [BOW_MODEL] = true,
        fcm = true,
        icm = true
      }
    elseif t == "customactormodel" or t == "currentmapactormodel" then
      t_modelType = {
        [ACTOR_MODEL] = true,
        fcm = true,
        icm = true
      }
    end
    local info = GetOneClassAllModel(model_class, classInfo, t_modelType)
    table.insert(t_ResModelClass, {
      classname = classInfo.classname,
      info = info
    })
    obj:setTitle(GetRealClassName(t_ResModelClass[i].classname))
    local empty = obj:getController("empty")
    local _t = t_ResModelClass[i].info
    local num = #_t
    if 0 < num then
      num = 9 < num and 9 or num
      empty:setSelectedIndex(0)
      local modelType = BLOCK_MODEL
      if t == "customitemmodel" then
        modelType = WEAPON_MODEL
      elseif t == "customactormodel" then
        modelType = ACTOR_MODEL
      end
      local list = obj:getChild("list")
      GetInst("MiniUIComponents"):setCallback(list, "GList.itemRenderer", function(comp, idx, obj)
        if tolua.isnull(obj) then
          return
        end
        idx = idx + 1
        local data = _t[idx]
        local icon = obj:getChild("icon")
        local _modeType = data.modeltype
        local isMapRes = data.isMapRes
        _modeType = _modeType or modelType
        MiniuiSetModelIcon(icon, data.filename, _modeType)
        if data.canchoose then
          icon:setGrayed(false)
        else
          icon:setGrayed(true)
        end
      end)
      list:setNumItems(num)
    else
      empty:setSelectedIndex(1)
    end
  end
end

function OriginalChooseCtrl:UpdateOriginalItem(i, obj)
  i = i + 1
  local data = self.model:GetOriginalData(i)
  local add = obj:getController("add")
  local sel = obj:getController("sel")
  sel:setSelectedIndex(0)
  if data == "addicon" then
    add:setSelectedIndex(1)
    return
  end
  add:setSelectedIndex(0)
  local icon = obj:getChild("icon")
  if self.model:GetType() == "custommodel_equip" then
    local mode_filename = data.filename
    local modeltype = data.modeltype
    MiniuiSetModelIcon(icon, mode_filename, modeltype)
    self.model:SetIndex2Data(i, mode_filename)
    return
  end
  local param = self.model:GetIncomingParam()
  local ChooseOriginalType = param.type
  if ChooseOriginalType == "itemmodel" then
    MiniuiSetItemIcon(data.RelevantID, icon)
  elseif ChooseOriginalType == "actormodel" then
    local index = data.RelevantID
    if CurEditorType == 3 then
      local skinDef = RoleSkinCsv:get(data.RelevantID)
      if skinDef then
        local gloader = tolua.cast(icon, "miniui.GLoader")
        if not tolua.isnull(gloader) then
          gloader:setURL("ui/roleicons/" .. skinDef.Head .. ".png")
        end
      end
    elseif CurEditorType == MONSTER_HORSE_MODEL then
      local storeHorseDef = DefMgr:getStoreHorseByID(data.RelevantID)
      if storeHorseDef then
        local gloader = tolua.cast(icon, "miniui.GLoader")
        if not tolua.isnull(gloader) then
          gloader:setURL("ui/rideicons/" .. storeHorseDef.HeadID .. ".png")
        end
      end
    elseif IsAvatarTab() then
      local avatarPlugins = AvatarGetPlugins()
      MiniuiAvatarSetIconByIDEx(avatarPlugins[i].id, icon)
      local delete = self.view.deleteBtn:getController("sel")
      if delete:getSelectedIndex() == 1 then
        sel:setSelectedIndex(1)
        local selbtn = obj:getChild("sel")
        selbtn:getController("sel"):setSelectedIndex(0)
        selbtn:addClickListener(function(context)
          self:SelBtnClicked(i, selbtn)
          context:stopPropagation()
        end, 101)
      end
    else
      local gloader = tolua.cast(icon, "miniui.GLoader")
      if not tolua.isnull(gloader) then
        gloader:setURL("ui/roleicons/" .. data.RelevantID .. ".png")
      end
    end
  elseif ChooseOriginalType == "dropitem" or ChooseOriginalType == "ai_dropitem" or ChooseOriginalType == "craftresult" or ChooseOriginalType == "craftmaterial" or ChooseOriginalType == "craft_tool" or ChooseOriginalType == "furnaceresult" or ChooseOriginalType == "furnacematerial" or ChooseOriginalType == "StoreItem" or ChooseOriginalType == "StoreAddItem" or ChooseOriginalType == "PackAddItem" then
    MiniuiSetItemIcon(data.ID, icon)
  elseif ChooseOriginalType == "transferban" or ChooseOriginalType == "transferticket" then
    MiniuiSetItemIcon(data.ID, icon)
  elseif ChooseOriginalType == "projectilemodel" then
    MiniuiSetItemIcon(data.RelevantID, icon)
  elseif ChooseOriginalType == "projectile" or ChooseOriginalType == "bullet" then
    MiniuiSetItemIcon(data.ID, icon)
  elseif ChooseOriginalType == "atkbuff" then
    local gloader = tolua.cast(icon, "miniui.GLoader")
    if not tolua.isnull(gloader) then
      gloader:setURL("ui/bufficons/" .. data.IconName .. ".png")
    end
  elseif ChooseOriginalType == "featureai" then
    local gloader = tolua.cast(icon, "miniui.GLoader")
    if not tolua.isnull(gloader) then
      gloader:setURL("ui/aiicons/" .. data.Icon .. ".png")
    end
  elseif ChooseOriginalType == "featureitemskill" then
    local gloader = tolua.cast(icon, "miniui.GLoader")
    if not tolua.isnull(gloader) then
      gloader:setURL("ui/itemskillicons/" .. data.Icon .. ".png")
    end
  elseif ChooseOriginalType == "ai_block" then
    MiniuiSetItemIcon(data.ID, icon)
  elseif ChooseOriginalType == "ai_food" then
    MiniuiSetItemIcon(data.ID, icon)
  elseif ChooseOriginalType == "ai_actor" then
    if data and data.Icon and data.Icon ~= "" and string.sub(data.Icon, 1, 1) == "a" then
      local id = string.sub(data.Icon, 2, #data.Icon)
      if id then
        local avatarDef = ModMgr:tryGetMonsterDef(tonumber(id))
        local args = FrameStack.cur()
        if args.isMapMod then
          MiniuiAvatarSetIconByID(avatarDef, icon)
        else
          MiniuiAvatarSetIconByIDEx(data.Icon, icon)
        end
      end
    else
      local gloader = tolua.cast(icon, "miniui.GLoader")
      if not tolua.isnull(gloader) then
        gloader:setURL("ui/roleicons/" .. data.Icon .. ".png")
      end
      local def = ModEditorMgr:getMonsterDefById(data.ID)
      def = def or MonsterCsv:get(data.ID)
      if def then
        if def.ModelType == MONSTER_CUSTOM_MODEL then
          MiniuiSetModelIcon(icon, def.Model, ACTOR_MODEL)
        elseif def.ModelType == MONSTER_FULLY_CUSTOM_MODEL then
          MiniuiSetModelIcon(icon, def.Model, FULLY_ACTOR_MODEL)
        elseif def.ModelType == MONSTER_IMPORT_MODEL then
          MiniuiSetModelIcon(icon, def.Model, IMPORT_ACTOR_MODEL)
        end
      end
    end
  elseif ChooseOriginalType == "ai_buff" then
    local gloader = tolua.cast(icon, "miniui.GLoader")
    if not tolua.isnull(gloader) then
      gloader:setURL("ui/bufficons/" .. data.IconName .. ".png")
    end
  elseif ChooseOriginalType == "ai_container" or ChooseOriginalType == "ai_targetblock" or ChooseOriginalType == "ai_useitem" then
    MiniuiSetItemIcon(data.ID, icon)
  elseif ChooseOriginalType == "ai_craft" then
    MiniuiSetItemIcon(data.ResultID, icon)
  elseif ChooseOriginalType == "PlotIcon" then
    if CurEditorType == 1 then
      local gloader = tolua.cast(icon, "miniui.GLoader")
      if not tolua.isnull(gloader) then
        gloader:setURL("ui/roleicons/" .. data.RelevantID .. ".png")
      end
    else
      MiniuiSetItemIcon(data.ID, icon)
    end
  elseif ChooseOriginalType == "PlotInteractID" or ChooseOriginalType == "TaskContents_Monster" then
    local gloader = tolua.cast(icon, "miniui.GLoader")
    if not tolua.isnull(gloader) then
      gloader:setURL("ui/roleicons/" .. data.Icon .. ".png")
    end
    if type(data.Icon) == "string" and string.sub(data.Icon, 1, 1) == "a" then
      local pluginId = string.sub(data.Icon, 2, string.len(data.Icon))
      local avatarPlugins = AvatarGetPlugins()
      local args = FrameStack.cur()
      if args.isMapMod then
        MiniuiAvatarSetIconByID(data, icon)
      else
        MiniuiAvatarSetIconByIDEx(pluginId, icon)
      end
    end
    local def = ModEditorMgr:getMonsterDefById(data.ID)
    def = def or MonsterCsv:get(data.ID)
    if def then
      if def.ModelType == MONSTER_CUSTOM_MODEL then
        MiniuiSetModelIcon(icon, def.Model, ACTOR_MODEL)
      elseif def.ModelType == MONSTER_FULLY_CUSTOM_MODEL then
        MiniuiSetModelIcon(icon, def.Model, FULLY_ACTOR_MODEL)
      elseif def.ModelType == MONSTER_IMPORT_MODEL then
        MiniuiSetModelIcon(icon, def.Model, IMPORT_ACTOR_MODEL)
      end
    end
  elseif ChooseOriginalType == "PlotItemID" or ChooseOriginalType == "TaskContents_Item" then
    MiniuiSetItemIcon(data.ID, icon)
  elseif MyModsEditorType == "block" then
    MiniuiSetItemIcon(data.ID, icon)
  elseif MyModsEditorType == "actor" then
    local gloader = tolua.cast(icon, "miniui.GLoader")
    if not tolua.isnull(gloader) then
      gloader:setURL("ui/roleicons/" .. data.ID .. ".png")
    end
  elseif MyModsEditorType == "item" then
    MiniuiSetItemIcon(data.ID, icon)
  elseif MyModsEditorType == "craft" then
    MiniuiSetItemIcon(data.ResultID, icon)
  elseif MyModsEditorType == "furnace" then
    MiniuiSetItemIcon(data.MaterialID, icon)
  elseif MyModsEditorType == "plot" then
    MiniuiNpcPlotSetPlotIcon(icon, data.Icon)
  end
  if ChooseOriginalType == "featureai" or ChooseOriginalType == "featureitemskill" then
    self.model:SetIndex2Data(i, i)
  elseif IsAvatarTab() then
    local avatarPlugins = AvatarGetPlugins()
    self.model:SetIndex2Data(i, avatarPlugins[i].id)
  else
    self.model:SetIndex2Data(i, data.ID)
  end
end

function OriginalChooseCtrl:DeleteBtnClick(btn)
  local sel = btn:getController("sel")
  if sel:getSelectedIndex() == 0 then
    sel:setSelectedIndex(1)
  else
    sel:setSelectedIndex(0)
  end
  self.model:ClearSelTab()
  self:SetChooseOriginalFrameTab()
end

function OriginalChooseCtrl:ClearDeleteStatus()
  self.model:ClearSelTab()
  self.view.deleteBtn:setVisible(true)
  local sel = self.view.deleteBtn:getController("sel")
  if sel then
    sel:setSelectedIndex(0)
  end
end

function OriginalChooseCtrl:SelBtnClicked(idx, btn)
  local sel = btn:getController("sel")
  if sel:getSelectedIndex() == 0 then
    sel:setSelectedIndex(1)
    self.model:Select(idx)
  else
    sel:setSelectedIndex(0)
    self.model:UnSelect(idx)
  end
end

function OriginalChooseCtrl:ConfirmDeleteBtnClick()
  if not self.model:IsSelected() then
    self.model:ClearSelTab()
    self:SetChooseOriginalFrameTab()
  else
    local callbacks = {
      [1] = function()
        local avatarPlugins = AvatarGetPlugins()
        local newAvatarPlugins = {}
        if avatarPlugins and 0 < #avatarPlugins then
          for k, v in pairs(self.model.selTab) do
            if not v then
              table.insert(newAvatarPlugins, avatarPlugins[k])
            else
              local saveId = "a" .. 30000 + avatarPlugins[k].id
              UIActorBodyManager:releaseAvatarIconBySaveId(saveId)
            end
          end
        end
        AvatarSetPlugins(newAvatarPlugins)
        local avatarInfoTable = GetTable2EditType(CurEditorType)
        local newAvatarInfoTable = {}
        for k, v in pairs(self.model.selTab) do
          if not v then
            table.insert(newAvatarInfoTable, avatarInfoTable[k])
          end
        end
        SetTable2EditType(4, newAvatarInfoTable)
        self:ClearDeleteStatus()
        self:SetChooseOriginalFrameTab()
        ShowGameTips(GetS(3992), 3)
        GetInst("MINIUIMessageBox"):ReleaseMessageBox()
      end,
      [2] = function()
        GetInst("MINIUIMessageBox"):ReleaseMessageBox()
      end
    }
    GetInst("MINIUIMessageBox"):ShowMessageBox(5, "", GetS(21229), nil, nil, callbacks)
  end
end

function OriginalChooseCtrl:OnAvatarSave()
  local avatarInfoTable = {}
  local avatarPlugins = AvatarGetPlugins()
  if avatarPlugins and 0 < #avatarPlugins then
    for k, v in pairs(avatarPlugins) do
      table.insert(avatarInfoTable, v)
    end
  end
  SetTable2EditType(CurEditorType, avatarInfoTable)
  local ix = 0
  for k, v in pairs(t_OriginalInfo) do
    if v.EditType == CurEditorType then
      ix = k - 1
      break
    end
  end
  self:ClearSelection()
  self:UpdateEditorOriginalBox(ix)
end

function OriginalChooseCtrl:OriginalItemClicked(index)
  index = index + 1
  local data = self.model:GetOriginalData(index)
  if data == "addicon" then
    local flag = false
    GetInst("UIManager"):Open("ShopCustomSkinEdit", {
      editType = 4,
      saveCallback = function()
        if not flag then
          flag = true
          self:OnAvatarSave()
        end
      end
    })
    return
  end
  local id = self.model:GetDataById(index)
  local param = self.model:GetIncomingParam()
  local ChooseOriginalType = param.type
  if ChooseOriginalType == "blockmodel" then
    self.model:SetOkId(id)
    local itemDef = ItemDefCsv:get(id, false)
    if itemDef then
      UpdateTipsFrame(itemDef.Name, 0)
    end
  elseif ChooseOriginalType == "itemmodel" and CurEditorType == 4 then
    local pModelName = id
    self.model:SetOkId(index)
    self.model:SetOkStr(pModelName)
    if GetInst("ModsLibEditorItemPartMgr") then
      local OfficialEquipInfo = GetInst("ModsLibEditorItemPartMgr"):GetOfficialEquipInfoByIndex(index)
      if OfficialEquipInfo and OfficialEquipInfo.name then
        UpdateTipsFrame(OfficialEquipInfo.name, 0)
      end
    end
  elseif ChooseOriginalType == "itemmodel" then
    self.model:SetOkId(id)
    local def = ModEditorMgr:getModModelDef(id)
    if def then
      local itemDef = ItemDefCsv:get(def.RelevantID)
      if itemDef then
        if itemDef.gamemod and itemDef.gamemod:isExportMod() then
          UpdateTipsFrame(itemDef.Name .. "-#cFFFFFF" .. itemDef.gamemod:getName(), 0)
        else
          UpdateTipsFrame(itemDef.Name, 0)
        end
      end
    end
  elseif ChooseOriginalType == "actormodel" then
    self.model:SetOkId(id)
    local def = ModEditorMgr:getModModelDef(id)
    if def then
      local chooseDef
      if CurEditorType == 2 then
        chooseDef = DefMgr:getRoleDef(def.RelevantID, 0)
      elseif CurEditorType == 3 then
        chooseDef = RoleSkinCsv:get(id)
      elseif CurEditorType == 4 then
        local avatarInfoTable = GetTable2EditType(CurEditorType)
        for i = 1, #avatarInfoTable do
          if avatarInfoTable[i].id == id then
            local avatarInfo = avatarInfoTable[i]
            chooseDef = {}
            chooseDef.Name = avatarInfo.name
            break
          end
        end
      elseif CurEditorType == 7 then
      else
        chooseDef = MonsterCsv:get(def.RelevantID)
      end
      if chooseDef then
        if chooseDef.gamemod and chooseDef.gamemod:isExportMod() then
          UpdateTipsFrame(chooseDef.Name .. "-#cFFFFFF" .. chooseDef.gamemod:getName(), 0)
        else
          UpdateTipsFrame(chooseDef.Name, 0)
        end
      end
    end
  elseif ChooseOriginalType == "dropitem" or ChooseOriginalType == "craftresult" or ChooseOriginalType == "craftmaterial" or ChooseOriginalType == "craft_tool" or ChooseOriginalType == "furnaceresult" or ChooseOriginalType == "furnacematerial" or ChooseOriginalType == "PlotItemID" or ChooseOriginalType == "TaskContents_Item" or ChooseOriginalType == "StoreItem" or ChooseOriginalType == "StoreAddItem" or ChooseOriginalType == "PackAddItem" then
    self.model:SetOkId(id)
    local itemDef = ModEditorMgr:getItemDefById(id) or ModEditorMgr:getBlockItemDefById(id) or ItemDefCsv:get(id)
    if itemDef then
      if itemDef.gamemod and itemDef.gamemod:isExportMod() then
        UpdateTipsFrame(itemDef.Name .. "-#cFFFFFF" .. itemDef.gamemod:getName(), 0)
      else
        UpdateTipsFrame(itemDef.Name, 0)
      end
    end
  elseif ChooseOriginalType == "transferticket" or ChooseOriginalType == "transferban" then
    self.model:SetOkId(id)
    local itemDef = ModMgr:tryGetItemDef(id) or ItemDefCsv:get(id)
    if itemDef then
      if itemDef.gamemod and itemDef.gamemod:isExportMod() then
        UpdateTipsFrame(itemDef.Name .. "-#cFFFFFF" .. itemDef.gamemod:getName(), 0)
      else
        UpdateTipsFrame(itemDef.Name, 0)
      end
    end
  elseif ChooseOriginalType == "projectilemodel" then
    self.model:SetOkId(id)
    local def = ModEditorMgr:getModModelDef(id)
    if def then
      local itemDef = ItemDefCsv:get(def.RelevantID)
      if itemDef then
        if itemDef.gamemod and itemDef.gamemod:isExportMod() then
          UpdateTipsFrame(itemDef.Name .. "-#cFFFFFF" .. itemDef.gamemod:getName(), 0)
        else
          UpdateTipsFrame(itemDef.Name, 0)
        end
      end
    end
  elseif ChooseOriginalType == "projectile" or ChooseOriginalType == "bullet" then
    self.model:SetOkId(id)
    local itemDef = ModEditorMgr:getItemDefById(id)
    if itemDef == nil then
      itemDef = ItemDefCsv:get(id)
    end
    if itemDef then
      if itemDef.gamemod and itemDef.gamemod:isExportMod() then
        UpdateTipsFrame(itemDef.Name .. "-#cFFFFFF" .. itemDef.gamemod:getName(), 0)
      else
        UpdateTipsFrame(itemDef.Name, 0)
      end
    end
  elseif ChooseOriginalType == "atkbuff" then
    self.model:SetOkId(id)
    local buffDef = DefMgr:getStatusDef(id)
    if buffDef then
      UpdateTipsFrame(buffDef.Name, 0)
    end
  elseif ChooseOriginalType == "featureai" then
    Current_Edit_AiItem = t_OriginalInfo[1].t[id]
    UpdateTipsFrame(GetS(Current_Edit_AiItem.NameStringId), 0)
  elseif ChooseOriginalType == "featureitemskill" then
    Current_Edit_ItemSkill = t_OriginalInfo[1].t[id]
    UpdateTipsFrame(GetS(Current_Edit_ItemSkill.NameStringId), 0)
  elseif ChooseOriginalType == "ai_projectile" then
    Current_Edit_AiItem = id
    local itemDef = ModEditorMgr:getItemDefById(id)
    if itemDef == nil then
      itemDef = ItemDefCsv:get(id)
    end
    if itemDef then
      if itemDef.gamemod and itemDef.gamemod:isExportMod() then
        UpdateTipsFrame(itemDef.Name .. "-#cFFFFFF" .. itemDef.gamemod:getName(), 0)
      else
        UpdateTipsFrame(itemDef.Name, 0)
      end
    end
  elseif ChooseOriginalType == "ai_block" then
    Current_Edit_AiItem = id
    local def = ModEditorMgr:getBlockItemDefById(id)
    if def == nil then
      def = ItemDefCsv:get(id)
    end
    if def then
      if def.gamemod and def.gamemod:isExportMod() then
        UpdateTipsFrame(def.Name .. "-#cFFFFFF" .. def.gamemod:getName(), 0)
      else
        UpdateTipsFrame(def.Name, 0)
      end
    end
  elseif ChooseOriginalType == "ai_buff" then
    Current_Edit_AiItem = id
    local buffDef = DefMgr:getStatusDef(id)
    if buffDef then
      UpdateTipsFrame(buffDef.Name, 0)
    end
  elseif ChooseOriginalType == "ai_food" then
    Current_Edit_AiItem = id
    local def
    if CurEditorType ~= 2 then
      def = ItemDefCsv:get(id)
    else
      def = ModEditorMgr:getItemDefById(id)
      if not def then
        def = ModEditorMgr:getBlockItemDefById(id)
        if not def then
          def = ModEditorMgr:getBlockItemDefById(id)
          def = def or ItemDefCsv:get(id)
        end
      end
    end
    if def then
      UpdateTipsFrame(def.Name, 0)
    end
  elseif ChooseOriginalType == "ai_actor" then
    Current_Edit_AiItem = id
    local def = ModEditorMgr:getMonsterDefById(id)
    def = def or MonsterCsv:get(id)
    if def then
      UpdateTipsFrame(def.Name, 0)
    end
  elseif ChooseOriginalType == "ai_container" or ChooseOriginalType == "ai_targetblock" or ChooseOriginalType == "ai_useitem" or ChooseOriginalType == "ai_dropitem" then
    Current_Edit_AiItem = id
    local itemDef = ModEditorMgr:getItemDefById(id) or ModEditorMgr:getBlockItemDefById(id) or ItemDefCsv:get(id)
    if itemDef then
      UpdateTipsFrame(itemDef.Name, 0)
    end
  elseif ChooseOriginalType == "ai_craft" then
    Current_Edit_AiItem = id
    local craftDef = ModEditorMgr:getCraftingDefById(id)
    craftDef = craftDef or DefMgr:getCraftingDef(id)
    if craftDef then
      local itemDef = ModEditorMgr:getItemDefById(craftDef.ResultID)
      itemDef = itemDef or ItemDefCsv:get(craftDef.ResultID)
      if itemDef then
        UpdateTipsFrame(itemDef.Name, 0)
      end
    end
  elseif ChooseOriginalType == "PlotIcon" then
    Log("LLTODO:clickCeil: CurEditorType = " .. CurEditorType)
    if CurEditorType == 1 then
      local def = ModEditorMgr:getModModelDef(id)
      if def then
        local monsterDef
        monsterDef = MonsterCsv:get(def.RelevantID)
        if monsterDef then
          self.model:SetOkId(def.RelevantID)
          Current_Edit_ActorDef = monsterDef
          UpdateTipsFrame(monsterDef.Name, 0)
        end
      end
    elseif CurEditorType == 2 then
      Log("id = " .. id)
      Current_Edit_ItemDef = nil
      local itemDef = ModEditorMgr:getItemDefById(id)
      itemDef = itemDef or ItemDefCsv:get(id)
      if itemDef then
        self.model:SetOkId(itemDef.ID)
        UpdateTipsFrame(itemDef.Name, 0)
        Current_Edit_ItemDef = itemDef
      end
    end
  elseif ChooseOriginalType == "PlotInteractID" or ChooseOriginalType == "TaskContents_Monster" then
    Log("LLTODO:clickCeil: CurEditorType = " .. CurEditorType)
    self.model:SetOkId(id)
    Current_Edit_ActorDef = nil
    local monsterDef = ModEditorMgr:getMonsterDefById(id)
    monsterDef = monsterDef or MonsterCsv:get(id)
    if monsterDef then
      UpdateTipsFrame(monsterDef.Name, 0)
      Current_Edit_ActorDef = monsterDef
    end
  elseif MyModsEditorType == "block" then
    Current_Edit_BlockDef = nil
    local itemDef = ModEditorMgr:getBlockItemDefById(id)
    local blockDef = ModEditorMgr:getBlockDefById(id)
    itemDef = itemDef or ModEditorMgr:getItemDefById(id)
    itemDef = itemDef or ItemDefCsv:get(id)
    blockDef = blockDef or BlockDefCsv:get(id, false)
    if blockDef and itemDef then
      UpdateTipsFrame(itemDef.Name, 0)
      Current_Edit_BlockDef = blockDef
    end
  elseif MyModsEditorType == "actor" then
    Current_Edit_ActorDef = nil
    local monsterDef = ModEditorMgr:getMonsterDefById(id)
    monsterDef = monsterDef or MonsterCsv:get(id)
    if monsterDef then
      UpdateTipsFrame(monsterDef.Name, 0)
      Current_Edit_ActorDef = monsterDef
    end
  elseif MyModsEditorType == "item" then
    Current_Edit_ItemDef = nil
    local itemDef = ModEditorMgr:getItemDefById(id)
    itemDef = itemDef or ItemDefCsv:get(id)
    if itemDef then
      UpdateTipsFrame(itemDef.Name, 0)
      Current_Edit_ItemDef = itemDef
    end
  elseif MyModsEditorType == "craft" then
    Current_Edit_CraftDef = nil
    local craftDef = ModEditorMgr:getCraftingDefById(id)
    craftDef = craftDef or DefMgr:getCraftingDef(id)
    if craftDef then
      local itemDef = ModEditorMgr:getItemDefById(craftDef.ResultID)
      itemDef = itemDef or ItemDefCsv:get(craftDef.ResultID)
      if itemDef then
        UpdateTipsFrame(itemDef.Name, 0)
      end
      Current_Edit_CraftDef = craftDef
    end
  elseif MyModsEditorType == "furnace" then
    Current_Edit_FurnaceDef = nil
    local furnaceDef = ModEditorMgr:getFurnaceDefById(id)
    furnaceDef = furnaceDef or DefMgr:getFurnaceDef(id)
    if furnaceDef then
      local itemDef = ModEditorMgr:getItemDefById(furnaceDef.MaterialID)
      itemDef = itemDef or ItemDefCsv:get(furnaceDef.MaterialID)
      if itemDef then
        UpdateTipsFrame(itemDef.Name, 0)
      end
      Current_Edit_FurnaceDef = furnaceDef
    end
  elseif MyModsEditorType == "plot" then
    Current_Edit_FurnaceDef = nil
    local plotDef = ModEditorMgr:getNpcPlotDefById(id)
    plotDef = plotDef or DefMgr:getNpcPlotDef(id)
    if plotDef then
      UpdateTipsFrame(ConvertDialogueStr(plotDef.Name), 0)
      Current_Edit_NpcPlot = plotDef
    end
  end
end

function OriginalChooseCtrl:ClearSelection()
  self.model:ClearOk()
  self.view.originList:clearSelection()
  self.view.classList:clearSelection()
  self.view.frameList:clearSelection()
end

function OriginalChooseCtrl:UpdateFrameList(index)
  local listControl = self.view.mainFrame:getController("list")
  self:ClearSelection()
  listControl:setSelectedIndex(2)
  index = index + 1
  local t_ResModelClass = self.model:GetResModelClass()
  if t_ResModelClass[index] then
    CurModelClassIndex = index
    local data = t_ResModelClass[index]
    local className = data.classname
    self.view.frameName:setText(GetRealClassName(className))
    self.model:SetFrameData(data)
    self.model:ClearIndex2Tab()
    self.view.frameList:setNumItems(#data.info)
  end
end

function OriginalChooseCtrl:UpdateFrameItem(index, obj)
  index = index + 1
  local data = self.model:GetFrameData(index)
  local modelType = data.modeltype and data.modeltype or -1
  local icon = obj:getChild("icon")
  local modelname = data.modelname
  local isMapRes = data.isMapRes
  MiniuiSetModelIcon(icon, data.filename, modelType)
  self.model:SetIndex2Data(index, {
    filename = data.filename,
    modelType = modelType,
    modelname = modelname
  })
  if data.canchoose then
    icon:setGrayed(false)
  else
    icon:setGrayed(true)
  end
  local bkg = obj:getController("bg")
  if bkg then
    if data.status == DOWNLOAD_STATUS then
      bkg:setSelectedIndex(1)
    else
      bkg:setSelectedIndex(0)
    end
  end
  local state = obj:getController("state")
  if state then
    local isInBanResList = IsResourceInBanResList(data.resId)
    if isInBanResList then
      state:setSelectedIndex(2)
    elseif data.status == DOWNLOAD_STATUS then
      state:setSelectedIndex(1)
    else
      state:setSelectedIndex(0)
    end
  end
end

function OriginalChooseCtrl:FrameItemClicked(index, context)
  local obj = tolua.cast(context:getData(), "miniui.GButton")
  local state = obj:getController("state")
  if state and state:getSelectedIndex() == 2 then
    ShowGameTips(GetS(16359))
    return
  end
  local icon = obj:getChild("icon")
  if icon and icon:isGrayed() then
    ShowGameTips(GetS(12538))
    return
  end
  index = index + 1
  local tab = self.model:GetDataById(index)
  if tab then
    local modeltype = tab.modelType
    local filename = tab.filename
    local isMapRes = tab.isMapRes
    local modelname = tab.modelname or ""
    self.model:SetOkId(modeltype)
    self.model:SetOkStr(filename)
    UpdateTipsFrame(modelname, 0)
  end
end
