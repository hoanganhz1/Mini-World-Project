local AIEditorCfgListView = ClassEx("AIEditorCfgListView")

function AIEditorCfgListView:Create(param)
  return ClassList.AIEditorCfgListView.new(param)
end

function AIEditorCfgListView:Init(param)
  self.root = param.root
end

function AIEditorCfgListView:InitView()
  self.widgets = {}
  self.widgets.typeList = self.root:getChild("typeList")
  self.widgets.panelSidebar = self.root:getChild("panelSidebar")
  self.widgets.panelDetail = self.root:getChild("panelDetail")
  self.widgets.list = self.widgets.panelSidebar:getChild("list")
  self.widgets.listBg = self.widgets.panelSidebar:getChild("bg")
  self.widgets.type2List = self.widgets.panelSidebar:getChild("type2List")
  self.widgets.rightBg = self.widgets.panelSidebar:getChild("bgRight")
  self.widgets.searchBtn = self.widgets.panelSidebar:getChild("searchBtn")
  self.widgets.splitLine = self.widgets.panelSidebar:getChild("splitLine")
  local scrollPane = self.widgets.list:getScrollPane()
  GetInst("UGCCommon"):SetScrollPaneAndroidParam(self.widgets.list)
  self.widgets.scrollPane = scrollPane
  self.widgets.titlelist = self.widgets.panelSidebar:getChild("titlelist")
  self.widgets.globalbtn = self.widgets.titlelist:getChild("global")
  self.widgets.globalbtn:getChild("title"):setText(GetS(9400110))
  self.widgets.privatebtn = self.widgets.titlelist:getChild("private")
  self.widgets.privatebtn:getChild("title"):setText(GetS(9400112))
end

function AIEditorCfgListView:ListVisible(visible)
  if nil == visible then
    visible = not self.widgets.panelSidebar:isVisible()
  end
  self.widgets.panelSidebar:setVisible(visible)
end

function AIEditorCfgListView:IsListVisible()
  return self.widgets.list:isVisible()
end

function AIEditorCfgListView:BlockListRender(data, idx, obj, oldHeight)
  obj = tolua.cast(obj, "miniui.GComponent")
  obj:setName("list_" .. idx)
  obj:setHeight(oldHeight)
  if data.isTitle then
    local title = obj:getChild("title")
    if title then
      title:setText(data.name)
    end
  elseif data.isAdd then
    obj:getController("type"):setSelectedIndex(3)
    obj:setSize(156, 48)
  else
    obj:removeChildren()
    local luaNode = self:CreateTemplateBlock(obj, data.cfg, data.uiCfg, data.uuid)
    if luaNode then
      local height = luaNode:GetHeight()
      local size = obj:getSize()
      luaNode:SetPosition(5, 0)
      if data.trigger then
        luaNode:SetDefCfg(data.trigger)
      end
      if data.cfg.HeightPx and 0 < data.cfg.HeightPx then
        obj:setHeight(data.cfg.HeightPx)
      else
        obj:setHeight(height)
      end
      luaNode:RegisterRollOverEvent(self.root:getParent())
    end
  end
end

function AIEditorCfgListView:CreateTemplateBlock(parentNode, cfg, uiCfg, varID)
  local data = {
    isCfgNode = true,
    uiCfg = uiCfg,
    touchCopy = true,
    parentNode = parentNode
  }
  local luaNode = GetInst("AIEditorFactory"):CreateNode(data)
  if luaNode then
    luaNode:SetDefCfg(cfg)
    luaNode:SetKeyVal(AIDefine.blockFlgKey.isBox, true)
    if varID then
      luaNode:SetKeyVal(AIDefine.blockFlgKey.varid, varID)
    end
  end
  return luaNode
end

function AIEditorCfgListView:Layer1ListRender(typeInfo, idx, obj)
  local icon = self:BlockTypeIcon(idx + 1)
  obj = tolua.cast(obj, "miniui.GButton")
  if obj then
    obj:setIcon(icon)
    obj:setTitleColor(typeInfo.color)
    obj:setTitle(typeInfo.name)
    self.layer1Item[idx] = obj:getChild("selectBg")
  end
end

local VarSort2Checktype = {
  [3] = 17,
  [4] = 30,
  [5] = 24,
  [6] = 27,
  [12] = 39,
  [14] = 44,
  [21] = 2,
  [22] = 3,
  [23] = 6,
  [24] = 11,
  [25] = 13,
  [26] = 31,
  [27] = 83,
  [30] = 84,
  [31] = 84,
  [32] = 84
}

function AIEditorCfgListView:Layer2ListRender(sortIdx, idx, obj, choosetype)
  local name = ""
  if choosetype ~= AIDefine.AIBlockType.Variable then
    name = GetInst("AIEditorFunction"):GetLayer2Name(sortIdx)
  else
    name = GetInst("AIEditorFunction"):GetVarlibName(sortIdx, false)
  end
  obj = tolua.cast(obj, "miniui.GButton")
  if obj then
    obj:setTitle(name)
    if choosetype == AIDefine.AIBlockType.Variable then
      obj:getChild("icon"):setIcon("ui://ugc_visualcode/icon_var_" .. VarSort2Checktype[sortIdx] .. "2")
    else
      obj:getChild("icon"):setIcon("ui://ugc_visualcode/sort_n_" .. sortIdx)
    end
    self.layer2Item[idx] = {
      sortIdx = sortIdx,
      bg = obj:getChild("bg"),
      icon = obj:getChild("icon"),
      name = obj:getChild("title")
    }
  end
end

function AIEditorCfgListView:ChooseLayer1idx(idx)
  for index, bg in pairs(self.layer1Item) do
    bg:setVisible(index == idx)
  end
end

function AIEditorCfgListView:ChooseLayer2Idx(idx, curChooseType)
  for index, obj in pairs(self.layer2Item) do
    local color = index == idx and {
      r = 255,
      g = 255,
      b = 255
    } or {
      r = 111,
      g = 137,
      b = 168
    }
    local bg = "ui://ugc_visualcode/" .. (index == idx and "bg_threetype" or "bg_threetype2")
    local icon = "ui://ugc_visualcode/" .. (index == idx and "sort_s_" .. obj.sortIdx or "sort_n_" .. obj.sortIdx)
    if curChooseType and curChooseType == AIDefine.AIBlockType.Variable then
      icon = "ui://ugc_visualcode/" .. (index == idx and "icon_var_" .. VarSort2Checktype[obj.sortIdx] .. "1" or "icon_var_" .. VarSort2Checktype[obj.sortIdx] .. "2")
    end
    obj.bg:setIcon(bg)
    obj.icon:setIcon(icon)
    obj.name:setColor(color)
  end
end

function AIEditorCfgListView:RenderLayer1(num)
  self.layer1Item = {}
  self.widgets.typeList:setNumItems(num)
end

function AIEditorCfgListView:RenderLayer2(num)
  self.layer2Item = {}
  self.widgets.type2List:setNumItems(num)
end

function AIEditorCfgListView:BlockTypeIcon(blockTy)
  return "ui://ugc_aieditor/style" .. blockTy
end

function AIEditorCfgListView:ChangeListView(idx)
  local ctrl = self.widgets.panelSidebar:getController("c1")
  if ctrl then
    ctrl:setSelectedIndex(idx == AIDefine.AIBlockType.Variable and 1 or 0)
  end
end

function AIEditorCfgListView:ReSetListWidth(idx)
end
