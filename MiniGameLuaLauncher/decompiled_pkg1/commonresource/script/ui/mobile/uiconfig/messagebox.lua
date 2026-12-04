local m_MessageBoxMgr = {
  config = {
    {leftNameId = 3010, rightNameId = 3018},
    {leftNameId = 7303, rightNameId = 3018},
    {leftNameId = 25831, rightNameId = 12606},
    {leftNameId = 3018, rightNameId = 3010},
    {leftNameId = 33105, rightNameId = 33104},
    {leftNameId = 3018, rightNameId = 16610},
    {leftNameId = 970, rightNameId = 21682}
  },
  listviewItems = {},
  seq = nil,
  messagebox = function(self, nType, desc1, desc2, timeout)
    print("m_MessageBoxMgr:messagebox: nType = ", nType)
    self.seq = gen_gid()
    print("self.seq = ", self.seq)
    local config = self.config[nType]
    local leftName = getglobal("MessageBoxFrameExLeftBtnName")
    local rightName = getglobal("MessageBoxFrameExRightBtnName")
    local descobj1 = getglobal("MessageBoxFrameExDesc")
    local descobj2 = getglobal("MessageBoxFrameExDesc1")
    if desc1 then
      descobj1:SetText(desc1, 55, 54, 49)
    end
    if desc2 then
      descobj2:SetText(desc2, 55, 54, 49)
    end
    leftName:SetText(GetS(config.leftNameId))
    rightName:SetText(GetS(config.rightNameId))
    getglobal("MessageBoxFrameEx"):Show()
    local _timeout = timeout or 99999999
    local code, ret = threadpool:wait(self.seq, _timeout)
    print("m_MessageBoxMgr:messagebox:end:")
    print("code = ", code, "ret = ", ret)
    getglobal("MessageBoxFrameEx"):Hide()
    return ret
  end,
  messageboxDescs = function(self, nType, desctable)
    if type(desctable) ~= "table" then
      return
    end
    self.seq = gen_gid()
    local config = self.config[nType]
    local leftName = getglobal("MessageBoxFrameExLeftBtnName")
    local rightName = getglobal("MessageBoxFrameExRightBtnName")
    for i = 1, #desctable do
      if desctable[i].name and desctable[i].desc then
        local descobj1 = getglobal(desctable[i].name)
        if descobj1 and descobj1.SetText then
          descobj1:SetText(desctable[i].desc, 55, 54, 49)
        end
      end
    end
    leftName:SetText(GetS(config.leftNameId))
    rightName:SetText(GetS(config.rightNameId))
    getglobal("MessageBoxFrameEx"):Show()
    local _timeout = timeout or 99999999
    local code, ret = threadpool:wait(self.seq, _timeout)
    getglobal("MessageBoxFrameEx"):Hide()
    return ret
  end,
  newmsgbox = function(self, nType, desc, hideCloseBtn)
    self.seq = gen_gid()
    print("self.seq = ", self.seq)
    local closeBtn = getglobal("MessageBoxFrameExtCloseBtn")
    if closeBtn then
      closeBtn:Show()
    end
    if closeBtn and hideCloseBtn then
      closeBtn:Hide()
    end
    local descobj = getglobal("MessageBoxFrameExtDesc")
    if desc then
      descobj:SetText(desc, 55, 54, 49)
    end
    local config = self.config[nType]
    local leftName = getglobal("MessageBoxFrameExtLeftBtnName")
    local rightName = getglobal("MessageBoxFrameExtRightBtnName")
    leftName:SetText(GetS(config.leftNameId))
    rightName:SetText(GetS(config.rightNameId))
    getglobal("MessageBoxFrameExt"):Show()
    local _timeout = timeout or 99999999
    local code, ret = threadpool:wait(self.seq, _timeout)
    getglobal("MessageBoxFrameExt"):Hide()
    return ret
  end,
  click = function(self, strType)
    print("m_MessageBoxMgr:click: strType = ", strType)
    print(self.seq)
    if self.seq and strType then
      threadpool:notify(self.seq, ErrorCode.OK, strType)
    end
  end
}

function MessageBoxEx(nType, desc1, desc2, timeout)
  print("MessageBoxEx: nType = ", nType, ", desc1 = ", desc1, ", desc2 = ", desc2, ", timeout = ", timeout)
  nType = nType or 1
  return m_MessageBoxMgr:messagebox(nType, desc1, desc2)
end

function MessageBoxFrameExLeftBtn_OnClick()
  m_MessageBoxMgr:click("ok")
end

function MessageBoxFrameExRightBtn_OnClick()
  m_MessageBoxMgr:click("cancel")
end

function MessageBoxFrameExCenterBtn_OnClick()
  m_MessageBoxMgr:click("ok")
end

function MessageBoxFrameExCloseBtn_OnClick(userdata)
  print("MessageBoxFrameExCloseBtn_OnClick:", userdata)
  m_MessageBoxMgr:click("close")
end

function MessageBoxFrameEx_OnLoad()
  UITemplateBaseFuncMgr:registerFunc("MessageBoxFrameExCloseBtn", MessageBoxFrameExCloseBtn_OnClick, "\229\145\181\229\145\181\229\145\181")
end

function MessageBoxFrameEx_OnUpdate()
end

function MessageBoxFrameEx_OnHide()
  local descobj1 = getglobal("MessageBoxFrameExDesc")
  local descobj2 = getglobal("MessageBoxFrameExDesc1")
  local descobj3 = getglobal("MessageBoxFrameExDesc2")
  if descobj1 then
    descobj1:SetText("")
  end
  if descobj2 then
    descobj2:SetText("")
  end
  if descobj3 then
    descobj3:SetText("")
  end
end

function MessageBoxFrameEx_OnShow()
  print("MessageBoxFrameEx_OnShow:")
end

function MessageBoxDescs(nType, desctable)
  nType = nType or 1
  return m_MessageBoxMgr:messageboxDescs(nType, desctable)
end

function MessageBoxExt(nType, desc, hideCloseBtn)
  nType = nType or 1
  return m_MessageBoxMgr:newmsgbox(nType, desc, hideCloseBtn)
end

function MessageBoxFrameExtLeftBtn_OnClick()
  m_MessageBoxMgr:click("left")
end

function MessageBoxFrameExtRightBtn_OnClick()
  m_MessageBoxMgr:click("right")
end

function MessageBoxFrameList_tableCellAtIndex(tableview, idx)
  local cell, uiidx = tableview:dequeueCell(0)
  local listUI = tableview:GetName()
  cell = cell or UIFrameMgr:CreateFrameByTemplate("Item", listUI .. "Child" .. uiidx, "MessageBoxListItemTemplate", listUI)
  if cell then
    cell:Show()
    local txt = getglobal(listUI .. "Child" .. idx + 1 .. "Desc")
    if txt then
      txt:SetText(m_MessageBoxMgr.listviewItems[idx + 1], 55, 54, 49)
    end
  end
  return cell
end

function MessageBoxFrameList_numberOfCellsInTableView(tableview)
  return #m_MessageBoxMgr.listviewItems
end

function MessageBoxFrameList_tableCellSizeForIndex(tableview, idx)
  local x = math.fmod(idx, 2) == 0 and 0 or 240
  return x, 0, 240, 22
end

function MessageBoxFrameList_tableCellWillRecycle(tableview, cell)
  if cell then
    cell:Hide()
  end
end

function MessageBoxFrameList(title, items)
  m_MessageBoxMgr.listviewItems = items
  local descobj = getglobal("MessageBoxFrameListDesc")
  if descobj then
    descobj:SetText(title, 55, 54, 49)
  end
  local listview = getglobal("MessageBoxFrameListList")
  listview:initData(480, 120, 8, 2, false)
  getglobal("MessageBoxFrameList"):Show()
end

function MessageBoxFrameListClose_OnClick()
  getglobal("MessageBoxFrameList"):Hide()
end
