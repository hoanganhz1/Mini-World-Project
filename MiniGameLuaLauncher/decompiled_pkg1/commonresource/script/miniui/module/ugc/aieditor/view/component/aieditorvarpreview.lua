local AIEditorVarPreview = ClassEx("AIEditorVarPreview")

function AIEditorVarPreview:Create(param)
  return ClassList.AIEditorVarPreview.new(param)
end

function AIEditorVarPreview:Init(param)
  self.root = param.root
  self:InitView()
  self:RegisterEvent()
end

function AIEditorVarPreview:InitView()
  self.widgets = {}
  self.widgets.previewicon = self.root:getChild("typeicon")
  self.widgets.previewtitle = self.root:getChild("title")
  self.widgets.previewclose = self.root:getChild("close")
  self.widgets.previewlist = self.root:getChild("itemlist")
end

function AIEditorVarPreview:RegisterEvent()
  self.evKeyPreviewclose = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.previewclose, UIEventType_Click, function(obj, context)
    self:SetPreviewVisible(false)
  end)
  self.m_renders = {}
  self.m_renders.previewlist = GetInst("AIEditorFunction"):SetCallBack(self.widgets.previewlist, "GList.itemRenderer", function(comp, idx, obj)
    if self.OnPreviewItemRenderer then
      self:OnPreviewItemRenderer(comp, idx, obj)
    end
  end)
end

function AIEditorVarPreview:UnRegisterEvent()
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.previewclose, self.evKeyPreviewclose)
  for k, v in pairs(self.m_renders) do
    GetInst("AIEditorFunction"):FuiUnRegCallBack(self.widgets[k], v)
  end
end

function AIEditorVarPreview:SetPreviewVisible(param)
  if type(param) == "boolean" then
    self.root:setVisible(param)
    return
  end
  self.root:setVisible(param.visible)
  self.m_selectData = GetInst("AIEditorFactory"):GetVarlibDef(param.varID)
  if param.visible and self.m_selectData then
    self.widgets.previewtitle:setText(self.m_selectData.name)
    if self.m_selectData.checktype then
      local itype = self.m_selectData.checktype
      if itype == 32 then
        itype = 68
      end
      self.widgets.previewicon:setURL("ui://ugc_visualcode/icon_var_" .. itype .. "1")
    end
    local height = 120
    if type(self.m_selectData.def) == "table" then
      local num = #self.m_selectData.def
      if 5 < num then
        height = (27 < num and 27 or num) * 24
      end
      self.widgets.previewlist:setHeight(height)
      self.widgets.previewlist:setNumItems(num)
    else
      self.widgets.previewlist:setHeight(height)
      self.widgets.previewlist:setNumItems(1)
    end
  end
end

function AIEditorVarPreview:OnPreviewItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if item then
    idx = idx + 1
    local itype = 0
    local num = item:getChild("number")
    if self.m_selectData.checktype >= 61 and self.m_selectData.checktype <= 70 or self.m_selectData.checktype == 18 or self.m_selectData.checktype == 32 then
      num:setText(tostring(idx))
      if 1 > self.m_selectData.showicon then
        itype = 0
      else
        itype = 1
      end
    else
      num:setText(GetS(15006))
      if 1 > self.m_selectData.showicon then
        itype = 2
      else
        itype = 3
      end
    end
    local ctrl = item:getController("type")
    ctrl:setSelectedIndex(itype)
    local name = item:getChild("name")
    local typename = type(self.m_selectData.def)
    if typename == "table" then
      local def = self.m_selectData.def[idx]
      if def ~= nil then
        if self.m_selectData.showicon == 0 then
          if type(def) == "boolean" then
            name:setText(def and GetS(13072) or GetS(13073))
          else
            name:setText(tostring(def))
          end
        elseif 1 <= self.m_selectData.showicon then
          local icon = item:getChild("icon")
          GetInst("UGCCommon"):RefItemIcon(icon, self.m_selectData.showicon, def)
          local str, _ = GetInst("VisualCodeDataManager"):GetResoureName(self.m_selectData.showicon, def)
          if str then
            name:setText(str)
          else
            name:setText("")
          end
        end
      else
        name:setText(GetS(15014))
      end
    elseif typename == "nil" then
      name:setText(GetS(15014))
    elseif self.m_selectData.showicon == 0 then
      if type(self.m_selectData.def) == "boolean" then
        name:setText(self.m_selectData.def and GetS(13072) or GetS(13073))
      else
        name:setText(tostring(self.m_selectData.def))
      end
    elseif 1 <= self.m_selectData.showicon then
      local icon = item:getChild("icon")
      GetInst("UGCCommon"):RefItemIcon(icon, self.m_selectData.showicon, self.m_selectData.def)
      local str, _ = GetInst("VisualCodeDataManager"):GetResoureName(self.m_selectData.showicon, self.m_selectData.def)
      if str then
        name:setText(str)
      else
        name:setText("")
      end
    end
  end
end
