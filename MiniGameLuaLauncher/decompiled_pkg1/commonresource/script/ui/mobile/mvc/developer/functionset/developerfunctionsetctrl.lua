local DeveloperFunctionSetCtrl = Class("DeveloperFunctionSetCtrl", ClassList.UIBaseCtrl)

function DeveloperFunctionSetCtrl:Create(param)
  return ClassList.DeveloperFunctionSetCtrl.new(param)
end

function DeveloperFunctionSetCtrl:Init(param)
  self.define.btnMaxCount = 5
  self.define.btnStartY = 0
  self.define.btnSpacingY = 60
  self.define.groupDefine = {
    {
      name = GetS(13039),
      isShow = true,
      fucName = "Rename"
    },
    {
      name = GetS(13040),
      isShow = true,
      fucName = "Sort"
    },
    {
      name = GetS(13041),
      isShow = true,
      fucName = "Copy"
    },
    {
      name = GetS(13046),
      isShow = true,
      fucName = "Delete"
    }
  }
  self.define.itemDefine = {
    {
      name = GetS(13039),
      isShow = true,
      fucName = "Rename"
    },
    {
      name = GetS(13040),
      isShow = true,
      fucName = "Sort"
    },
    {
      name = GetS(13041),
      isShow = true,
      fucName = "Copy"
    },
    {
      name = GetS(13042),
      isShow = true,
      fucName = "Move"
    },
    {
      name = GetS(13046),
      isShow = true,
      fucName = "Delete"
    }
  }
  self.define.optionDefine = {
    {
      {
        name = GetS(13040),
        isShow = true,
        fucName = "Sort"
      },
      {
        name = GetS(13041),
        isShow = true,
        fucName = "Copy"
      },
      {
        name = GetS(13042),
        isShow = true,
        fucName = "Move"
      },
      {
        name = GetS(13043),
        isShow = true,
        fucName = "Insert"
      },
      {
        name = GetS(13046),
        isShow = true,
        fucName = "Delete"
      }
    },
    {
      {
        name = GetS(13040),
        isShow = true,
        fucName = "Sort"
      },
      {
        name = GetS(13041),
        isShow = true,
        fucName = "Copy"
      },
      {
        name = GetS(13042),
        isShow = true,
        fucName = "Move"
      },
      {
        name = GetS(13044),
        isShow = true,
        fucName = "Insert"
      },
      {
        name = GetS(13046),
        isShow = true,
        fucName = "Delete"
      }
    },
    {
      {
        name = GetS(13040),
        isShow = true,
        fucName = "Sort"
      },
      {
        name = GetS(13041),
        isShow = true,
        fucName = "Copy"
      },
      {
        name = GetS(13042),
        isShow = true,
        fucName = "Move"
      },
      {
        name = GetS(13045),
        isShow = true,
        fucName = "Insert"
      },
      {
        name = GetS(13046),
        isShow = true,
        fucName = "Delete"
      }
    }
  }
  self.define.fucType = {
    none = 0,
    group = 1,
    item = 2,
    option = 3
  }
end

function DeveloperFunctionSetCtrl:Start()
end

function DeveloperFunctionSetCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  local btnDefine = self:GetBtnDefine()
  self.view:InitBtnPos(param, btnDefine)
  if param.editCtrl.GetOpenFrom then
    self.fromType = param.editCtrl:GetOpenFrom()
  else
    self.fromType = nil
  end
  self.itemId = param.itemId or 0
  local fucType = self:GetFucType()
  if self.fromType == UGCENUM.TRIGGER_FROM.TRIGGER then
    if fucType == self.define.fucType.group then
      standReportEvent("5001", "TRIGGER_GROUP_POPUP", "-", "view", {
        cid = tostring(G_GetFromMapid())
      })
    elseif fucType == self.define.fucType.item then
      standReportEvent("5001", "TRIGGER_POPUP", "-", "view", {
        cid = tostring(G_GetFromMapid())
      })
    elseif fucType == self.define.fucType.option then
      standReportEvent("5001", "POPUP", "-", "view", {
        cid = tostring(G_GetFromMapid())
      })
    end
  elseif self.fromType == UGCENUM.TRIGGER_FROM.UIEDITOR then
    if fucType == self.define.fucType.group then
      standReportEvent("3402", "TRIGGER_GROUP_POPUP", "-", "view", {
        cid = tostring(G_GetFromMapid())
      })
    elseif fucType == self.define.fucType.item then
      standReportEvent("3402", "TRIGGER_POPUP", "-", "view", {
        cid = tostring(G_GetFromMapid())
      })
    elseif fucType == self.define.fucType.option then
      standReportEvent("3402", "POPUP", "-", "view", {
        cid = tostring(G_GetFromMapid())
      })
    end
  end
end

function DeveloperFunctionSetCtrl:Reset()
end

function DeveloperFunctionSetCtrl:GetFucType()
  local param = self.model:GetIncomingParam()
  if param.groupIndex then
    if not param.itemIndex then
      return self.define.fucType.group
    elseif not param.itemInnerIndex then
      return self.define.fucType.item
    else
      return self.define.fucType.option
    end
  end
end

function DeveloperFunctionSetCtrl:GetBtnDefine()
  local fucType = self:GetFucType()
  local btnDefine
  if fucType == self.define.fucType.group then
    btnDefine = self.define.groupDefine
  elseif fucType == self.define.fucType.item then
    btnDefine = self.define.itemDefine
  elseif fucType == self.define.fucType.option then
    local param = self.model:GetIncomingParam()
    local opType = param.itemInnerIndex or 1
    btnDefine = self.define.optionDefine[opType]
  end
  return btnDefine
end

function DeveloperFunctionSetCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function DeveloperFunctionSetCtrl:OptionBtnClicked()
  local optionId = this:GetClientID()
  local btnDefine = self:GetBtnDefine()
  local bNeedClose = true
  if btnDefine and btnDefine[optionId] then
    local fucName = btnDefine[optionId].fucName
    if fucName == "Rename" then
      self:Rename()
    elseif fucName == "Sort" then
      self:Sort()
    elseif fucName == "Delete" then
      self:Delete()
      bNeedClose = false
    elseif fucName == "Copy" then
      self:Copy()
    elseif fucName == "Move" then
      self:Move()
    elseif fucName == "Insert" then
      self:Insert()
    end
  end
  if bNeedClose then
    self:CloseBtnClicked()
  end
end

function DeveloperFunctionSetCtrl:Rename()
  local editCtrl = self.model:GetIncomingParam().editCtrl
  local fucType = self:GetFucType()
  
  local function callback(name)
    if fucType == self.define.fucType.group then
      editCtrl:RenameGroup(name, self.model:GetIncomingParam())
    elseif fucType == self.define.fucType.item then
      editCtrl:RenameItem(name, self.model:GetIncomingParam())
    end
  end
  
  local param = {}
  param.callback = callback
  param.name = ""
  param.controllerIndex = 0
  param.title = GetS(13039)
  if fucType == self.define.fucType.group then
    param.name = editCtrl:GetGroupName(self.model:GetIncomingParam())
  elseif fucType == self.define.fucType.item then
    param.name = editCtrl:GetItemName(self.model:GetIncomingParam())
  end
  if self.fromType == UGCENUM.TRIGGER_FROM.TRIGGER then
    if fucType == self.define.fucType.group then
      standReportEvent("5001", "TRIGGER_GROUP_POPUP", "Rename", "click", {
        cid = tostring(G_GetFromMapid())
      })
    elseif fucType == self.define.fucType.item then
      standReportEvent("5001", "TRIGGER_POPUP", "Rename", "click", {
        cid = tostring(G_GetFromMapid())
      })
    end
  elseif self.fromType == UGCENUM.TRIGGER_FROM.UIEDITOR then
    if fucType == self.define.fucType.group then
      standReportEvent("3402", "TRIGGER_GROUP_POPUP", "Rename", "click", {
        cid = tostring(G_GetFromMapid())
      })
    elseif fucType == self.define.fucType.item then
      standReportEvent("3402", "TRIGGER_POPUP", "Rename", "click", {
        cid = tostring(G_GetFromMapid())
      })
    end
  end
  SceneEditorUIInterface:OpenUI("Rename", "miniui/miniworld/DeveloperRename", "RenameAutoGen", param)
end

function DeveloperFunctionSetCtrl:Delete()
  local function callback(flag, param)
    if flag == "left" then
      local fucType = self:GetFucType()
      
      local editCtrl = param.editCtrl
      if fucType == self.define.fucType.group then
        editCtrl:DeleteGroup(param)
      elseif fucType == self.define.fucType.item then
        editCtrl:DeleteItem(param)
      elseif fucType == self.define.fucType.option then
        editCtrl:DeleteOption(param)
      end
    end
    self:CloseBtnClicked()
  end
  
  local fucType = self:GetFucType()
  if self.fromType == UGCENUM.TRIGGER_FROM.TRIGGER then
    if fucType == self.define.fucType.group then
      standReportEvent("5001", "TRIGGER_GROUP_POPUP", "Delete", "click", {
        cid = tostring(G_GetFromMapid())
      })
    elseif fucType == self.define.fucType.item then
      standReportEvent("5001", "TRIGGER_POPUP", "Delete", "click", {
        cid = tostring(G_GetFromMapid())
      })
    elseif fucType == self.define.fucType.option then
      standReportEvent("5001", "POPUP", "DeleteItem", "click", {
        cid = tostring(G_GetFromMapid()),
        standby1 = tostring(self.itemId)
      })
    end
  elseif self.fromType == UGCENUM.TRIGGER_FROM.UIEDITOR then
    if fucType == self.define.fucType.group then
      standReportEvent("3402", "TRIGGER_GROUP_POPUP", "Delete", "click", {
        cid = tostring(G_GetFromMapid())
      })
    elseif fucType == self.define.fucType.item then
      standReportEvent("3402", "TRIGGER_POPUP", "Delete", "click", {
        cid = tostring(G_GetFromMapid())
      })
    elseif fucType == self.define.fucType.option then
      standReportEvent("3402", "POPUP", "DeleteItem", "click", {
        cid = tostring(G_GetFromMapid()),
        standby1 = tostring(self.itemId)
      })
    end
  end
  local param = self.model:GetIncomingParam()
  MessageBox(5, GetS(13048), callback, param)
end

function DeveloperFunctionSetCtrl:Sort()
  local fucType = self:GetFucType()
  local editCtrl = self.model:GetIncomingParam().editCtrl
  editCtrl:ItemChildShowUpDownBtn(self.define.fucType, fucType, self.model:GetIncomingParam())
  if self.fromType == UGCENUM.TRIGGER_FROM.TRIGGER then
    if fucType == self.define.fucType.group then
      standReportEvent("5001", "TRIGGER_GROUP_POPUP", "Rearrange", "click", {
        cid = tostring(G_GetFromMapid())
      })
    elseif fucType == self.define.fucType.item then
      standReportEvent("5001", "TRIGGER_POPUP", "Rearrange", "click", {
        cid = tostring(G_GetFromMapid())
      })
    elseif fucType == self.define.fucType.option then
      standReportEvent("5001", "POPUP", "Rearrange", "click", {
        cid = tostring(G_GetFromMapid())
      })
    end
  elseif self.fromType == UGCENUM.TRIGGER_FROM.UIEDITOR then
    if fucType == self.define.fucType.group then
      standReportEvent("3402", "TRIGGER_GROUP_POPUP", "Rearrange", "click", {
        cid = tostring(G_GetFromMapid())
      })
    elseif fucType == self.define.fucType.item then
      standReportEvent("3402", "TRIGGER_POPUP", "Rearrange", "click", {
        cid = tostring(G_GetFromMapid())
      })
    elseif fucType == self.define.fucType.option then
      standReportEvent("3402", "POPUP", "Rearrange", "click", {
        cid = tostring(G_GetFromMapid())
      })
    end
  end
end

function DeveloperFunctionSetCtrl:Copy()
  local param = self.model:GetIncomingParam()
  local fucType = self:GetFucType()
  local editCtrl = param.editCtrl
  if fucType == self.define.fucType.group then
    editCtrl:ClickGroupCopyBtn(param)
  elseif fucType == self.define.fucType.item then
    editCtrl:EnterItemCopyMode(param)
  elseif fucType == self.define.fucType.option then
    editCtrl:EnterOptionCopyMode(param)
  end
  if self.fromType == UGCENUM.TRIGGER_FROM.TRIGGER then
    if fucType == self.define.fucType.group then
      standReportEvent("5001", "TRIGGER_GROUP_POPUP", "Copy", "click", {
        cid = tostring(G_GetFromMapid())
      })
    elseif fucType == self.define.fucType.item then
      standReportEvent("5001", "TRIGGER_POPUP", "Copy", "click", {
        cid = tostring(G_GetFromMapid())
      })
    elseif fucType == self.define.fucType.option then
      standReportEvent("5001", "POPUP", "Copy", "click", {
        cid = tostring(G_GetFromMapid())
      })
    end
  elseif self.fromType == UGCENUM.TRIGGER_FROM.UIEDITOR then
    if fucType == self.define.fucType.group then
      standReportEvent("3402", "TRIGGER_GROUP_POPUP", "Copy", "click", {
        cid = tostring(G_GetFromMapid())
      })
    elseif fucType == self.define.fucType.item then
      standReportEvent("3402", "TRIGGER_POPUP", "Copy", "click", {
        cid = tostring(G_GetFromMapid())
      })
    elseif fucType == self.define.fucType.option then
      standReportEvent("3402", "POPUP", "Copy", "click", {
        cid = tostring(G_GetFromMapid())
      })
    end
  end
end

function DeveloperFunctionSetCtrl:Move()
  local param = self.model:GetIncomingParam()
  local fucType = self:GetFucType()
  local editCtrl = param.editCtrl
  if fucType == self.define.fucType.item then
    editCtrl:EnterItemMoveMode(param)
  elseif fucType == self.define.fucType.option then
    editCtrl:EnterOptionMoveMode(param)
  end
  if self.fromType == UGCENUM.TRIGGER_FROM.TRIGGER then
    if fucType == self.define.fucType.item then
      standReportEvent("5001", "TRIGGER_POPUP", "Move", "click", {
        cid = tostring(G_GetFromMapid())
      })
    elseif fucType == self.define.fucType.option then
      standReportEvent("5001", "POPUP", "Move", "click", {
        cid = tostring(G_GetFromMapid())
      })
    end
  elseif self.fromType == UGCENUM.TRIGGER_FROM.UIEDITOR then
    if fucType == self.define.fucType.item then
      standReportEvent("3402", "TRIGGER_POPUP", "Move", "click", {
        cid = tostring(G_GetFromMapid())
      })
    elseif fucType == self.define.fucType.option then
      standReportEvent("3402", "POPUP", "Move", "click", {
        cid = tostring(G_GetFromMapid())
      })
    end
  end
end

function DeveloperFunctionSetCtrl:Insert()
  local param = self.model:GetIncomingParam()
  local editCtrl = param.editCtrl
  editCtrl:EnterOptionInsertMode(param)
  if self.fromType == UGCENUM.TRIGGER_FROM.TRIGGER then
    standReportEvent("5001", "POPUP", "InsertNewItem", "click", {
      cid = tostring(G_GetFromMapid())
    })
  elseif self.fromType == UGCENUM.TRIGGER_FROM.UIEDITOR then
    standReportEvent("3402", "POPUP", "InsertNewItem", "click", {
      cid = tostring(G_GetFromMapid())
    })
  end
end
