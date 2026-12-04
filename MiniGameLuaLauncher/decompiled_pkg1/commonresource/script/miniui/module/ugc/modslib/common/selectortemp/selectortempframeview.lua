local SelectorTempFrameView = ClassEx("SelectorTempFrameView", ClassList.UIBaseView)

function SelectorTempFrameView:Create(param)
  return ClassList.SelectorTempFrameView.new(param)
end

function SelectorTempFrameView:Init()
  self.root:makeFullScreen()
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(3500)
end

function SelectorTempFrameView:RefreshUI(model)
  self.model = model
  local incomingParam = self.model:GetIncomingParam()
  self.incomingParam = incomingParam
  self:InitListView()
end

function SelectorTempFrameView:SetTitleName(titlename)
  self.widgets.titleTxt:setText(titlename)
end

function SelectorTempFrameView:InitListView()
  local count = 0
  local incomingParam = self.model:GetIncomingParam()
  local cellDataList = incomingParam.celldatalist
  if cellDataList then
    count = #cellDataList
  end
  count = count + 1
  local hasNewBtn = incomingParam and incomingParam.hasNewBtn or false
  if hasNewBtn then
    count = count + 1
  end
  self.define.countMax = count
  self.widgets.itemList:setNumItems(count)
end

function SelectorTempFrameView:ListItemRenderer(comp, idx, obj)
  local index = idx + 1
  local btn = tolua.cast(obj, "miniui.GButton")
  if btn then
    local incomingParam = self.model:GetIncomingParam()
    local icon = btn:getChild("icon")
    local addIcon = btn:getChild("addIcon")
    addIcon:setVisible(false)
    local titleStr = ""
    if index == 1 then
      titleStr = incomingParam and GenerateUBBStr(incomingParam.tempbtnName) or ""
      icon:setIcon("ui://ugc_common/image/img_icon_select")
    elseif incomingParam.hasNewBtn and index == self.define.countMax then
      addIcon:setVisible(true)
    else
      local cellDataList = incomingParam.celldatalist
      if cellDataList[index - 1] then
        incomingParam.SetIcon(icon, index - 1)
      end
    end
    btn:setTitle(titleStr)
  end
end
