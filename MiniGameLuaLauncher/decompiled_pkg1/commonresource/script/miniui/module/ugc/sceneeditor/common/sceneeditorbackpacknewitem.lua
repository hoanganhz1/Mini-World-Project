local SceneEditorBackpackNewItem = ClassEx("SceneEditorBackpackNewItem", ClassList.SceneEditorItem)
local NewEditType = {
  [1] = {
    ID = 1,
    DefaultID = 4094,
    key = "block",
    getdef = function(id)
      return BlockDefCsv:get(id, false)
    end
  },
  [2] = {
    ID = 2,
    DefaultID = 4000,
    key = "actor",
    getdef = function(id)
      return MonsterCsv:get(id)
    end
  },
  [3] = {
    ID = 3,
    DefaultID = nil,
    key = "item",
    getdef = function(id)
      return ItemDefCsv:get(id)
    end
  },
  [4] = "",
  [5] = "customui",
  [6] = {
    ID = 7,
    DefaultID = 1001000,
    key = "status",
    getdef = function(id)
      return DefMgr:getStatusDef(id)
    end
  },
  [7] = {
    ID = 6,
    DefaultID = 4000,
    key = "plot",
    getdef = function(id)
      return ModEditorMgr:getNpcPlotDefById(id) or DefMgr:getNpcPlotDef(id)
    end
  },
  [8] = {
    ID = 4,
    DefaultID = 1000,
    key = "craft",
    getdef = function(id)
      return DefMgr:getCraftingDef(id)
    end
  },
  [9] = {
    ID = 5,
    DefaultID = 100,
    key = "furnace",
    getdef = function(id)
      return DefMgr:getFurnaceDef(id)
    end
  },
  [10] = "modpkg"
}

function SceneEditorBackpackNewItem:Init(param)
end

function SceneEditorBackpackNewItem:SetCustomData(data)
  self.super.SetCustomData(self, data)
end

function SceneEditorBackpackNewItem:OnExit()
  self.super.OnExit(self)
end

function SceneEditorBackpackNewItem:OnTouchEnd_PC(obj, context)
  self:EditSelectItem()
end

function SceneEditorBackpackNewItem:OnTouchEnd_Mobile(obj, context)
end

function SceneEditorBackpackNewItem:OnClick_Mobile(obj, context)
  self:EditSelectItem()
end

function SceneEditorBackpackNewItem:CreatePlugin(id)
  local data = self._customData.itemData
  local cfg = NewEditType[data.firstClassify]
  if id and 0 < id and cfg then
    local def = cfg.getdef(id)
    if def then
      _G.NewInterfaceEditPlugin = true
      GetInst("PluginDataManager"):SetEditorFlag(2)
      SetSingleEditorFrame(cfg.key, def, 0 < id, true)
    end
  end
end

function SceneEditorBackpackNewItem:ResetMapEditMod()
  local uuid = ModMgr:getMapDefaultModUUID()
  local gamemod = ModMgr:getMapModByUUID(uuid)
  local moddesc = ModMgr:getMapModDescByUUID(uuid)
  if gamemod and moddesc then
    ModEditorMgr:requestEditMod(moddesc, gamemod)
  end
end

function SceneEditorBackpackNewItem:EditSelectItem()
  local itemData = self._customData.itemData
  if not itemData or not itemData.firstClassify then
    return
  end
  if self._customData.disable then
    return
  end
  local configtype = NewEditType[itemData.firstClassify]
  if not configtype then
    return
  end
  if AccountManager then
    local worldDesc = AccountManager:getCurWorldDesc()
    if AccountManager:getMultiPlayer() == 0 and worldDesc and worldDesc.realowneruin ~= AccountManager:getUin() then
      ShowGameTips(GetS(300138), 3)
      return
    end
  end
  if type(configtype) == "string" then
    if configtype == "modpkg" then
      self:ResetMapEditMod()
      local tmpPkgPluginIsAdded = GetInst("ModsLibPkgManager"):LoadTmpIsAddPluginFinished()
      local param = {}
      if not tmpPkgPluginIsAdded then
        param.enterType = 1
      else
        param.enterType = 2
      end
      SceneEditorUIInterface:OpenUI("ModsLibPkg", "miniui/miniworld/ugc_modsLib", "ModsLibPkgAutoGen", param)
      _G.NewInterfaceEditPlugin = true
    elseif configtype == "customui" then
      self:OnAddUIButtonDown()
    end
  else
    if configtype and configtype.ID < 10 then
      local uuid = ModMgr:getMapDefaultModUUID()
      local gamemod = ModMgr:getMapModByUUID(uuid)
      local moddesc = ModMgr:getMapModDescByUUID(uuid)
      if gamemod and moddesc then
        ModEditorMgr:requestEditMod(moddesc, gamemod)
      else
        return
      end
    end
    threadpool:work(function()
      local EditID
      local SelectorType = configtype.ID
      local strType, id = GetInst("ModsLibSelectorMgr"):OpenSelectorTemp(SelectorType)
      if strType then
        if strType == "selecttemplate" then
          local function filter(data)
            for i, value in ipairs(data) do
              if value.datalist ~= nil then
                local newList = {}
                
                for index, innerData in ipairs(value.datalist) do
                  if innerData.def and innerData.def.CopyID <= 0 then
                    table.insert(newList, innerData)
                  end
                end
                value.datalist = newList
              end
            end
            return data
          end
          
          local isTemp = SelectorType ~= 7
          local strType, id = GetInst("ModsLibSelectorMgr"):OpenSelector(SelectorType, isTemp, nil, filter)
          if "ok" == strType then
            EditID = id
          end
        elseif strType == "new" then
          if configtype.ID == 3 then
            local param = {}
            
            function param.OnClose(ItemId)
              if ItemId and 0 < ItemId then
                EditID = ItemId
                self:CreatePlugin(EditID)
              else
              end
            end
            
            ModsLibItemTypeSelect_Open(param)
          else
            EditID = configtype.DefaultID
          end
        elseif strType == "ok" then
          EditID = id
        end
      end
      if EditID then
        self:CreatePlugin(EditID)
      end
    end)
  end
end

function SceneEditorBackpackNewItem:OnAddUIButtonDown()
  if AccountManager:getMultiPlayer() > 0 then
    ShowGameTips(GetS(3738))
    return
  end
  if CurWorld and CurWorld:isCreativeMode() then
    ShowGameTips(GetS(101012))
    return
  end
  UIEditorDef:ui_editor_create_ui_project({
    callback = function()
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.reload_resource_data, {
        libraryId = MAP_MODEL_CLASS + 1,
        page = 2,
        firstClassify = 5,
        notfresh = true
      })
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.reload_resource_data, {
        libraryId = RES_MODEL_CLASS + 1,
        page = 2,
        firstClassify = 5
      })
    end
  })
end
