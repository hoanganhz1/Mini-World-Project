local AIEditorDeleteProjectTip = ClassEx("AIEditorDeleteProjectTip")

function AIEditorDeleteProjectTip:Create(param)
  return ClassList.AIEditorDeleteProjectTip.new(param)
end

function AIEditorDeleteProjectTip:Init(param)
  self.root = param.root
  self:InitView()
  self:RegisterEvent()
  self._msgHandler = GetInst("UgcMsgHandler"):GetAIEditor()
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
end

function AIEditorDeleteProjectTip:InitView()
  self.widgets = {}
  self.widgets.title = self.root:getChild("title")
  self.widgets.tips = self.root:getChild("tips")
  self.widgets.cancelBtn = self.root:getChild("cancelBtn")
  self.widgets.okBtn = self.root:getChild("okBtn")
  self.mainCtrl = self.root:getController("c1")
  self.widgets.vartiplist = self.root:getChild("vartiplist")
end

function AIEditorDeleteProjectTip:OnRemove()
  self._msgHandler:unregByEventTab(self._EventList)
end

function AIEditorDeleteProjectTip:ClearData()
  self.delvarinfo = nil
  self._uuid = nil
  self._bindNum = nil
  self._bindText = nil
end

function AIEditorDeleteProjectTip:OnRefresh()
  local uuid = self._uuid
  if uuid then
    local enterLib = GetInst("AIEditorUIHelper"):GetCurLib()
    local project = GetInst("AIProjectManager"):GetProjectByUUID(enterLib, uuid)
    if not project then
      return
    end
    local name = project.Name
    self.widgets.title:setText(GetS(9400035, name))
    local tips = ""
    if self._bindNum == 1 then
      tips = GetS(9400036, self._bindText)
    elseif self._bindNum > 1 then
      tips = GetS(9400036, GetS(9400037))
    end
    self.widgets.tips:setText(tips)
  elseif self.delvarinfo then
    self.widgets.title:setText(GetS(9400035, self.delvarinfo.name))
    if self.delvarinfo.itemref then
      self.widgets.vartiplist:setNumItems(#self.delvarinfo.itemref)
    else
      self.widgets.vartiplist:setNumItems(0)
    end
  end
end

function AIEditorDeleteProjectTip:RegisterEvent()
  self.widgets.cancelBtn:addEventListener(UIEventType_Click, function(context)
    self:CancelCallBack()
  end)
  self.widgets.okBtn:addEventListener(UIEventType_Click, function(context)
    self:OkCallBack()
  end)
  GetInst("MiniUIComponents"):setCallback(self.widgets.vartiplist, "GList.itemRenderer", function(comp, idx, obj)
    self:RenderVarTipsItem(idx, obj)
  end)
end

function AIEditorDeleteProjectTip:CancelCallBack()
  self.root:setVisible(false)
  self:ClearData()
end

function AIEditorDeleteProjectTip:OkCallBack()
  if self.delvarinfo and self.delvarinfo.callback then
    self.delvarinfo.callback()
  else
    self._msgHandler:dispatcher(AIDefine.msg.DELETE_TREE_PROJECT, {
      uuid = self._uuid
    })
  end
  self.root:setVisible(false)
  self:ClearData()
end

function AIEditorDeleteProjectTip:EventTab()
  local switch = {
    [AIDefine.msg.SHOW_PROJECT_DELETE_TIP] = function(eventName, param)
      self:ClearData()
      self.mainCtrl:setSelectedIndex(0)
      self._uuid = param.uuid
      self._bindNum = param.inputParam and param.inputParam.bindNum
      self._bindText = param.inputParam and param.inputParam.bindtext
      self.root:setVisible(true)
      self:OnRefresh()
    end,
    [AIDefine.msg.SHOW_VAR_DELETE_TIP] = function(eventName, param)
      self:ClearData()
      self.mainCtrl:setSelectedIndex(1)
      self.root:setVisible(true)
      local refids = {}
      for k, v in pairs(param.itemref) do
        table.insert(refids, {
          ID = k,
          icount = v.icount
        })
      end
      self.delvarinfo = {
        callback = param.callback,
        name = param.name,
        itemref = refids
      }
      self:OnRefresh()
    end
  }
  return switch
end

function AIEditorDeleteProjectTip:RenderVarTipsItem(idx, obj)
  print(idx)
  local titlenode = obj:getChild("title")
  local ix = idx + 1
  local info = self.delvarinfo.itemref[ix]
  local str = ""
  if info then
    local cfg = GetInst("AIBlockCfgMgr"):GetBlocDataByID(info.ID)
    if cfg then
      str = str .. ix .. "." .. cfg.defName .. " " .. info.icount .. " " .. GetS(9400115)
    end
  end
  titlenode:setText(str)
end
