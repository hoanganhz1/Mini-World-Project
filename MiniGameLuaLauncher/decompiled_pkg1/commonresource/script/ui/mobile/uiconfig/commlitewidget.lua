local CommDropDownListCtrl = Class("CommDropDownListCtrl")
local instance

function CommDropDownListCtrl:GetInst()
  if instance == nil then
    instance = ClassList.CommDropDownListCtrl.instance()
  end
  return instance
end

function CommDropDownListCtrl:Init()
  self.define = {}
  self.registerList = {}
  self.curDropBtnUI = ""
  self.listFrameUI = "CommonCombBoxListFrame"
  self.listFrame = getglobal(self.listFrameUI)
  self.maxItemNum = 10
  self.itemList = {}
  for i = 1, self.maxItemNum do
    local itemName = self.listFrameUI .. "Item" .. i
    local item = UIFrameMgr:CreateFrameByTemplate("Button", itemName, "TemplateSearchDownListItem", self.listFrameUI)
    if item then
      item:SetClientID(i)
      local node = {}
      node.item = item
      node.itemName = getglobal(itemName .. "Name")
      node.checked = getglobal(itemName .. "Checked")
      table.insert(self.itemList, node)
    end
  end
end

function CommDropDownListCtrl:Register(param)
  if param and param.DropBtnUI and param.list then
    self.registerList[param.DropBtnUI] = param
    getglobal(param.DropBtnUI .. "Name"):SetText(param.list[1])
  else
    print("CommDropDownListCtrl:Register:param error:")
  end
end

function CommDropDownListCtrl:Open(DropBtnUI, curIndex, tSize)
  if self:IsShown() then
    self:Close()
    return
  end
  tSize = tSize or {w = 164, h = 50}
  curIndex = curIndex or 1
  self.listFrame:Show()
  self.curDropBtnUI = DropBtnUI
  local param = self.registerList[DropBtnUI]
  local txtList = param.list
  for i = 1, self.maxItemNum do
    local node = self.itemList[i]
    if i <= #txtList then
      node.item:Show()
      node.itemName:SetText(txtList[i])
      if i == curIndex then
        node.checked:Show()
      else
        node.checked:Hide()
      end
      if tSize then
        node.item:SetSize(tSize.w, tSize.h)
      end
    else
      node.item:Hide()
    end
  end
  self:SetItemPosition(DropBtnUI)
end

function CommDropDownListCtrl:Close()
  self.listFrame:Hide()
end

function CommDropDownListCtrl:IsShown()
  return self.listFrame:IsShown()
end

function CommDropDownListCtrl:ItemOnClick()
  local index = this:GetClientID()
  local param = self.registerList[self.curDropBtnUI]
  local DropBtnUI = param.DropBtnUI
  local callbackItemClick = param.callbackItemClick
  getglobal(param.DropBtnUI .. "Name"):SetText(param.list[index])
  if callbackItemClick then
    callbackItemClick(index, DropBtnUI)
  end
  self:Close()
end

function CommDropDownListCtrl:SetItemPosition(btnName)
  local x = 0
  local y = -5
  local offsetY = 45
  for i = 1, self.maxItemNum do
    if i <= #self.itemList then
      local item = self.itemList[i].item
      item:SetPoint("top", btnName, "bottom", 0, y)
      y = y + offsetY
    end
  end
end

local CommUIInterfaceCtrl = Class("CommUIInterfaceCtrl")
local instance_uiinterface

function CommUIInterfaceCtrl:GetInst()
  if instance_uiinterface == nil then
    instance_uiinterface = ClassList.CommUIInterfaceCtrl.instance()
  end
  return instance_uiinterface
end

function CommUIInterfaceCtrl:Init()
  self.data = {}
  self.data.ButtonClickRate = {}
  self.data.ButtonClickRate.paramList = {}
end

function CommUIInterfaceCtrl:CanButtonBeClicked(interval_sec, btnname)
  btnname = btnname or "commonbtn"
  interval_sec = interval_sec or 2
  local curTime = os.time()
  local lastTime = self.data.ButtonClickRate.paramList[btnname] or 0
  if interval_sec <= curTime - lastTime then
    self.data.ButtonClickRate.paramList[btnname] = curTime
    return true
  else
    return false
  end
end
