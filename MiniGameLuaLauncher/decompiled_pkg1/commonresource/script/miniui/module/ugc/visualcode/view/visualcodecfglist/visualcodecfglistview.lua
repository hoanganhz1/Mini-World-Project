local VisualCodeCfgListView = ClassEx("VisualCodeCfgListView")

function VisualCodeCfgListView:Create(param)
  return ClassList.VisualCodeCfgListView.new(param)
end

function VisualCodeCfgListView:Init(param)
  self.root = param.root
end

function VisualCodeCfgListView:InitView()
  self.widgets = {}
  self.widgets.typeList = self.root:getChild("typeList")
  self.widgets.list = self.root:getChild("list")
  self.widgets.listBg = self.root:getChild("bg")
  self.widgets.type2List = self.root:getChild("type2List")
  self.widgets.rightBg = self.root:getChild("bgRight")
  self.widgets.searchBtn = self.root:getChild("searchBtn")
  self.widgets.splitLine = self.root:getChild("splitLine")
  local scrollPane = self.widgets.list:getScrollPane()
  GetInst("UGCCommon"):SetScrollPaneAndroidParam(self.widgets.list)
  self.widgets.scrollPane = scrollPane
  self.widgets.titlelist = self.root:getChild("titlelist")
  self.widgets.globalbtn = self.widgets.titlelist:getChild("global")
  self.widgets.globalbtn:getChild("title"):setText(GetS(15000))
  self.widgets.privatebtn = self.widgets.titlelist:getChild("private")
  self.widgets.privatebtn:getChild("title"):setText(GetS(15001))
end

function VisualCodeCfgListView:ListVisible(visible)
  if nil == visible then
    visible = not self.widgets.list:isVisible()
  end
  self.widgets.list:setVisible(visible)
  self.widgets.listBg:setVisible(visible)
  self.widgets.type2List:setVisible(visible)
  self.widgets.rightBg:setVisible(visible)
  self.widgets.searchBtn:setVisible(visible)
  self.widgets.splitLine:setVisible(visible)
end

function VisualCodeCfgListView:IsListVisible()
  return self.widgets.list:isVisible()
end

function VisualCodeCfgListView:BlockListRender(data, idx, obj, oldHeight)
  obj = tolua.cast(obj, "miniui.GComponent")
  obj:setName("list_" .. idx)
  obj:setHeight(oldHeight)
  if data.isFunction then
    obj:removeChildren()
    local node = UIPackage:createObject("ugc_visualcode", "functionBtn")
    obj:addChild(node)
    obj.btn = node
    node:setPosition(5, 7)
  elseif data.isTitle then
    local title = obj:getChild("title")
    if title then
      title:setText(data.name)
    end
  elseif data.isAdd then
    obj:getController("type"):setSelectedIndex(3)
    obj:setSize(156, 48)
  else
    obj:removeChildren()
    local luaNode = self:CreateTemplateBlock(obj, data.cfg, data.uiCfg, data.id)
    if luaNode then
      local height = luaNode:GetLinkHeight()
      local size = obj:getSize()
      luaNode:SetPosition(5, size.height / 2 - height / 2)
      luaNode:RefreshLink(5, size.height / 2 - height / 2)
      if data.trigger then
        luaNode:SetBaseCfg(data.trigger)
      end
      if data.cfg.HeightPx and data.cfg.HeightPx > 0 then
        obj:setHeight(data.cfg.HeightPx)
      end
      luaNode:RegisterRollOverEvent(self.root:getParent())
    end
  end
end

function VisualCodeCfgListView:CreateTemplateBlock(parentNode, cfg, uiCfg, varID)
  local luaNode = GetInst("VisualCodeCreater"):CreateNodeByParam(parentNode, uiCfg, true)
  if luaNode then
    luaNode:SetBaseCfg(cfg)
    luaNode:SetKeyVal(VisualCodeDef.blockFlgKey.touchCopy, true)
    luaNode:SetKeyVal(VisualCodeDef.blockFlgKey.isTemplete, true)
    luaNode:SetKeyVal(VisualCodeDef.blockFlgKey.isBox, true)
    if varID then
      luaNode:SetKeyVal(VisualCodeDef.blockFlgKey.varid, varID)
    end
  end
  return luaNode
end

function VisualCodeCfgListView:Layer1ListRender(typeInfo, idx, obj)
  local icon = self:BlockTypeIcon(idx + 1)
  obj = tolua.cast(obj, "miniui.GButton")
  if obj then
    obj:setIcon(icon)
    obj:getChild("icon"):setColor(typeInfo.color)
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
  [28] = 84,
  [29] = 84
}

function VisualCodeCfgListView:Layer2ListRender(sortIdx, idx, obj, choosetype)
  local name = ""
  if choosetype ~= VisualCodeDef.ShowBlockType.VARLIB then
    name = GetInst("VisualCodeInterface"):GetLayer2Name(sortIdx)
  else
    name = GetInst("VisualCodeInterface"):GetVarlibName(sortIdx, false)
  end
  obj = tolua.cast(obj, "miniui.GButton")
  if obj then
    obj:setTitle(name)
    if choosetype == VisualCodeDef.ShowBlockType.VARLIB then
      obj:getChild("icon"):setIcon("ui://ugc_visualcode/icon_var_" .. VarSort2Checktype[sortIdx] .. "2")
    else
      obj:getChild("icon"):setIcon("ui://ugc_visualcode/sort_n_" .. sortIdx)
    end
    self.layer2Item[idx] = {
      bg = obj:getChild("bg"),
      icon = obj:getChild("icon"),
      name = obj:getChild("title"),
      sortIdx = sortIdx
    }
  end
end

function VisualCodeCfgListView:ChooseLayer1idx(idx)
  for index, bg in pairs(self.layer1Item) do
    bg:setVisible(index == idx)
  end
end

function VisualCodeCfgListView:ChooseLayer2Idx(idx, curChooseType)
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
    if curChooseType and curChooseType == VisualCodeDef.ShowBlockType.VARLIB then
      icon = "ui://ugc_visualcode/" .. (index == idx and "icon_var_" .. VarSort2Checktype[obj.sortIdx] .. "1" or "icon_var_" .. VarSort2Checktype[obj.sortIdx] .. "2")
    end
    obj.bg:setIcon(bg)
    obj.icon:setIcon(icon)
    obj.name:setColor(color)
  end
end

function VisualCodeCfgListView:RenderLayer1(num)
  self.layer1Item = {}
  self.widgets.typeList:setNumItems(num)
end

function VisualCodeCfgListView:RenderLayer2(num)
  self.layer2Item = {}
  self.widgets.type2List:setNumItems(num)
end

function VisualCodeCfgListView:BlockTypeIcon(blockTy)
  return "ui://ugc_visualcode/type" .. blockTy
end

function VisualCodeCfgListView:ChangeListView(idx)
  local ctrl = self.root:getController("c1")
  if ctrl then
    ctrl:setSelectedIndex(idx == VisualCodeDef.ShowBlockType.VARLIB and 1 or 0)
  end
end

function VisualCodeCfgListView:ReSetListWidth(idx)
  if idx == VisualCodeDef.ShowBlockType.VARLIB then
    local width = VisualCodeDef.blockUIDef.BLOCKLISTBASEWIDTH
    self.widgets.list:setWidth(width)
    self.widgets.list:setPosition(8, 86)
    self.widgets.listBg:setWidth(width + 122)
    self.widgets.listBg:setPosition(-10, 0)
  else
    local width = GetInst("VisualCodeDataManager"):GetToolListWidth(idx)
    width = width or VisualCodeDef.blockUIDef.BLOCKLISTBASEWIDTH
    self.widgets.list:setWidth(width)
    self.widgets.list:setPosition(288 - width + 8, 11)
    self.widgets.listBg:setWidth(width + 122)
    self.widgets.listBg:setPosition(288 - width - 10, 0)
  end
end
