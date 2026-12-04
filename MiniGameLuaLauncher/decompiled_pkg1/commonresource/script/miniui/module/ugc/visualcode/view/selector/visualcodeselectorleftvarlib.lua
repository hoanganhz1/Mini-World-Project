local VisualCodeSelectorLeftVarlib = ClassEx("VisualCodeSelectorLeftVarlib")

function VisualCodeSelectorLeftVarlib:Init(param)
  if not param.root then
    return
  end
  self.model = GetInst("VisualCodeSelectorVarlibData")
  self.mainPanel = param.root
  self:LinkUI()
end

function VisualCodeSelectorLeftVarlib:OnShow(param, isInit)
  if self.mainPanel then
    self.mainPanel:setVisible(true)
  end
  self:RegisterEvent()
  if isInit then
    self.m_comdata = param
    self:SetCurSelectType(param.checktype or 0)
  end
  self:SetMenuVisible(false)
end

function VisualCodeSelectorLeftVarlib:OnHide()
  if self.mainPanel then
    self.mainPanel:setVisible(false)
  end
  self:UnRegisterEvent()
  self:SetMenuVisible(false)
end

function VisualCodeSelectorLeftVarlib:OnRemove()
end

function VisualCodeSelectorLeftVarlib:LinkUI()
  self.widgets = {}
  if not self.mainPanel then
    return
  end
  self.widgets.mainlist = self.mainPanel:getChild("varlist")
  self.widgets.titlelist = self.mainPanel:getChild("titlelist")
end

function VisualCodeSelectorLeftVarlib:GetResult()
  return self.result
end

function VisualCodeSelectorLeftVarlib:RegisterEvent()
  self.m_renders = {}
  self.m_renders.titlelist = FuiRegCallBack(self.widgets.titlelist, "GList.itemRenderer", function(comp, idx, obj)
    if self.OnTypeRenderer then
      self:OnTypeRenderer(comp, idx, obj)
    end
  end)
  self.m_renders.mainlist = FuiRegCallBack(self.widgets.mainlist, "GList.itemRenderer", function(comp, idx, obj)
    if self.OnItemRenderer then
      self:OnItemRenderer(comp, idx, obj)
    end
  end)
  self.m_eventkeys = {}
  self.m_eventkeys.titlelist = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.titlelist, UIEventType_ClickItem, function(obj, context)
    if self.OnTypeClick then
      self:OnTypeClick(obj, context)
    end
  end)
  self.m_eventkeys.mainlist = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.mainlist, UIEventType_ClickItem, function(obj, context)
    if self.OnItemClick_PC then
      self:OnItemClick_PC(obj, context)
    end
  end)
  if GetClientInfo():isPC() then
    self.m_spckeys = nil
    self.m_spckeys = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.mainlist, UIEventType_RightClickItem, function(obj, context)
      if self.OnRightClickItem_PC then
        self:OnRightClickItem_PC(obj, context)
      end
    end)
    FuiRegEventAutoRecycle(self.widgets.mainlist, UIEventType_TouchEnd, cc.handler(self, function(this, context)
      if GetInst("VisualCodeInterface"):GetMouseIsRightButton(context) then
        context:stopPropagation()
      end
    end))
  end
end

function VisualCodeSelectorLeftVarlib:UnRegisterEvent()
  for k, v in pairs(self.m_renders) do
    FuiUnRegCallBack(self.widgets[k], v)
  end
  for k, v in pairs(self.m_eventkeys) do
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets[k], v)
  end
  if self.m_spckeys then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.mainlist, self.m_spckeys)
  end
  self.m_renders = {}
  self.m_eventkeys = {}
end

function VisualCodeSelectorLeftVarlib:OnItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if item then
    local child = item:getChild("blockitem")
    if child then
      item:removeChild(child)
    end
    idx = idx + 1
    item:setCustomData(idx)
    if self.m_Data[idx] then
      local itype = self.m_Data[idx].itype
      if itype == 2 then
        itype = 0
      end
      item:getController("type"):setSelectedIndex(itype or 0)
      if self.m_Data[idx].name then
        local title = item:getChild("title")
        if title then
          title:setText(self.m_Data[idx].name)
        end
        local title2 = item:getChild("title2")
        if title2 then
          title2:setText(self.m_Data[idx].name)
        end
      end
      item:setTouchable(itype ~= 1)
      if self.m_Data[idx].itype == 2 then
        item:getController("iscloud"):setSelectedIndex(self.m_Data[idx].iscloud and 1 or 0)
        local blockCfg
        local isspc = self.model:CheckType(self.m_comdata.checktype)
        if isspc then
          blockCfg = GetInst("VisualCodeCreater"):GetCustomVarBlockCfg(self.m_Data[idx].id, self.m_Data[idx].checktype, math.floor(self.m_Data[idx].id / 100000000) == 2)
        else
          blockCfg = GetInst("VisualCodeCreater"):GetCustomVarBlockCfg(self.m_Data[idx].id, self.m_Data[idx].checktype, math.floor(self.m_Data[idx].id / 100000000) == 2, self.m_Data[idx].name)
        end
        local luaNode = GetInst("VisualCodeCreater"):CreateTemplateBlock(item, blockCfg)
        luaNode:SetIscloud(self.m_Data[idx].iscloud)
        luaNode:SetKeyVal(VisualCodeDef.blockFlgKey.ingoreRightClick, true)
        local node = luaNode:GetUiNode()
        node:setName("blockitem")
        item:setWidth(node:getWidth())
        item:setHeight(node:getHeight())
        if not GetClientInfo():isPC() then
          luaNode:SetKeyVal(VisualCodeDef.blockFlgKey.varid, self.m_Data[idx].id)
        end
      else
        item:setWidth(156)
        item:setHeight(48)
      end
    end
  end
end

function VisualCodeSelectorLeftVarlib:OnItemClick_PC(obj, context)
  local ctrl = GetInst("MiniUIManager"):GetCtrl("VarlibPreview")
  if ctrl and ctrl:isVisible() then
    return
  end
  local item = tolua.cast(context:getData(), "miniui.GObject")
  if item then
    local ix = item:getCustomData()
    if ix and self.m_Data[ix] then
      local data = self.m_Data[ix]
      if data.itype == 1 then
      elseif data.itype == 3 then
        if not self.model:IsCanNewVar(self.m_scope, data.vartype) then
        else
          local param = {
            type = VisualCodeDef.customType.VAR,
            allowChangeType = false,
            isEdit = false,
            varType = data.vartype,
            scope = self.m_scope
          }
          GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SHOW_CUSTOM_VIEW, param)
        end
      elseif data.itype == 2 then
        local blockCfg
        local isspc = self.model:CheckType(self.m_comdata.checktype)
        if isspc then
          blockCfg = GetInst("VisualCodeCreater"):GetCustomVarBlockCfg(data.id, data.checktype, math.floor(data.id / 100000000) == 2)
        else
          blockCfg = GetInst("VisualCodeCreater"):GetCustomVarBlockCfg(data.id, data.checktype, math.floor(data.id / 100000000) == 2, data.name)
        end
        local paramList = {
          paramid = self.m_comdata.paramId,
          valuetype = self.m_comdata.valueType,
          value = nil,
          blockCfg = blockCfg
        }
        GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SET_BLOCK_PARAMS, paramList)
      end
    end
  end
  self:SetMenuVisible(false)
end

function VisualCodeSelectorLeftVarlib:OnRightClickItem_PC(obj, context)
  context:stopPropagation()
  local item = tolua.cast(context:getData(), "miniui.GObject")
  if item then
    local ix = item:getCustomData()
    if ix and self.m_Data[ix] then
      local data = self.m_Data[ix]
      if data.itype == 2 then
        local pos = context:getInput():getPosition()
        self:SetMenuVisible(true, pos.x, pos.y, data)
      end
    end
  end
end

function VisualCodeSelectorLeftVarlib:OnItemTouchBegin_Mobile(context)
  context:stopPropagation()
  self.touchTime = os.time()
  self:SetMenuVisible(false)
end

function VisualCodeSelectorLeftVarlib:OnItemTouchEnd_Mobile(context, item)
  context:stopPropagation()
  local curtime = os.time() - self.touchTime
  local isclick = true
  if 1 <= curtime then
    isclick = false
  end
  if item then
    local ix = item:getCustomData()
    if ix and self.m_Data[ix] then
      local data = self.m_Data[ix]
      if not isclick then
        if data.itype == 2 then
          local pos = context:getInput():getPosition()
          self:SetMenuVisible(true, pos.x, pos.y, data)
        end
      elseif data.itype == 1 then
      elseif data.itype == 3 then
        if not self.model:IsCanNewVar(self.m_scope, data.vartype) then
        else
          local param = {
            type = VisualCodeDef.customType.VAR,
            allowChangeType = false,
            isEdit = false,
            varType = data.vartype,
            scope = self.m_scope
          }
          GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SHOW_CUSTOM_VIEW, param)
        end
      elseif data.itype == 2 then
        local blockCfg
        local isspc = self.model:CheckType(self.m_comdata.checktype)
        if isspc then
          blockCfg = GetInst("VisualCodeCreater"):GetCustomVarBlockCfg(data.id, data.checktype, math.floor(data.id / 100000000) == 2)
        else
          blockCfg = GetInst("VisualCodeCreater"):GetCustomVarBlockCfg(data.id, data.checktype, math.floor(data.id / 100000000) == 2, data.name)
        end
        local paramList = {
          paramid = self.m_comdata.paramId,
          valuetype = self.m_comdata.valueType,
          value = nil,
          blockCfg = blockCfg
        }
        GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SET_BLOCK_PARAMS, paramList)
      end
    end
  end
end

function VisualCodeSelectorLeftVarlib:OnTypeRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if item then
    idx = idx + 1
    if self.m_typecfg[idx] then
      item:setCustomData(self.m_typecfg[idx].scope)
      local title = item:getChild("title")
      if title and self.m_typecfg[idx].name then
        title:setText(self.m_typecfg[idx].name)
      end
    end
  end
end

function VisualCodeSelectorLeftVarlib:OnTypeClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GObject")
  if item then
    local ix = item:getCustomData()
    if self.m_scope ~= ix then
      self.m_scope = ix
      self.m_Data = self.model:GetDataByType(self.m_scope, self.m_selectlib)
      self:UpdatePageView(#self.m_Data)
    end
  end
  self:SetMenuVisible(false)
end

function VisualCodeSelectorLeftVarlib:UpdatePageView(itemcount, typecount)
  if itemcount then
    if 0 < itemcount then
      self.widgets.mainlist:setVirtual()
      self.widgets.mainlist:setSelectedIndex(0)
    end
    self.widgets.mainlist:setNumItems(itemcount)
  end
  if typecount then
    if 0 < typecount then
      self.widgets.titlelist:setSelectedIndex(0)
    end
    self.widgets.titlelist:setNumItems(typecount)
  end
end

function VisualCodeSelectorLeftVarlib:SetCurSelectType(itype)
  if not itype then
    return
  end
  local isspc = self.model:CheckType(itype)
  if isspc then
    if self.m_comdata.parentblock then
      itype = self.model:GetPrivateCheckType(self.m_comdata.parentblock)
    end
    self.m_scope = 2
    self.m_typecfg = {
      [1] = {
        name = GetS(15001),
        scope = 2
      }
    }
  elseif itype == 83 or itype == 84 then
    self.m_scope = 1
    self.m_typecfg = {
      [1] = {
        name = GetS(15000),
        scope = 1
      }
    }
  else
    self.m_scope = 1
    self.m_typecfg = {
      [1] = {
        name = GetS(15000),
        scope = 1
      },
      [2] = {
        name = GetS(15001),
        scope = 2
      }
    }
  end
  self.m_selectlib = itype
  self.m_Data = self.model:GetDataByType(self.m_scope, itype)
  self:UpdatePageView(#self.m_Data, #self.m_typecfg)
end

function VisualCodeSelectorLeftVarlib:IsVisible()
  return self.mainPanel:isVisible()
end

function VisualCodeSelectorLeftVarlib:OnCustomVarChange(bcreate, vardata)
  self.m_Data = self.model:GetDataByType(self.m_scope, self.m_selectlib)
  self:UpdatePageView(#self.m_Data)
end

function VisualCodeSelectorLeftVarlib:OnCustomVarDel(param)
  for k, v in pairs(self.m_Data) do
    if v.id == param.varID then
      table.remove(self.m_Data, k)
      self:UpdatePageView(#self.m_Data)
      return
    end
  end
end

function VisualCodeSelectorLeftVarlib:SetMenuVisible(visible, x, y, data)
  local ctrl = GetInst("MiniUIManager"):GetCtrl("VarlibPreview")
  if not ctrl then
    if not visible then
      return
    end
    GetInst("MiniUIManager"):OpenUI("varlibpreviewFrame", "miniui/miniworld/ugc_visualcode", "VarlibPreviewAutoGen", {})
  end
  local param = {
    visible = visible,
    pos = {x = x, y = y},
    varID = data and data.id
  }
  GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.OPEN_VARLIST_MENU, param)
end
